import 'dart:convert';

import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';
import '../models/condition_segment.dart';
import '../models/loan.dart';
import '../models/loan_payment.dart';
import '../models/strategy.dart';

/// One row of an amortization schedule (Préstamos, feature 013).
///
/// All amounts are exact [Decimal]s. A row is either a real bank payment
/// ([real] = true) or a projected period computed with the formula.
class AmortRow {
  final DateTime fecha;
  final int dias;
  final Decimal tasa;
  final Decimal interes;
  final Decimal feci;
  final Decimal seguro;
  final Decimal comision;
  final Decimal capital;
  final Decimal totalPagado;
  final Decimal saldo;

  /// Extraordinary principal applied in this row.
  final Decimal abonoCapital;
  final bool real;

  const AmortRow({
    required this.fecha,
    required this.dias,
    required this.tasa,
    required this.interes,
    required this.feci,
    required this.seguro,
    required this.comision,
    required this.capital,
    required this.totalPagado,
    required this.saldo,
    required this.real,
    required this.abonoCapital,
  });

  @override
  String toString() =>
      'AmortRow(fecha=$fecha, interes=$interes, capital=$capital, '
      'saldo=$saldo, real=$real)';
}

/// Result of building a loan's amortization schedule.
class LoanPlan {
  final List<AmortRow> rows;
  final Decimal interesTotal;
  final Decimal capitalTotal;
  final Decimal feciTotal;
  final Decimal seguroTotal;
  final Decimal comisionTotal;
  final Decimal abonoCapitalTotal;

  /// KPI "Total Pagado" del Resumen = acumulado Σ filas (D1).
  final Decimal totalPagadoAcum;
  final Decimal saldoActual;

  /// Figures as of **today** (only rows dated on/before now):
  /// outstanding balance and how much interest/principal/total has been paid
  /// to date. For a loan started years ago this reflects the amortization that
  /// has already run, not the initial principal nor the final projection.
  final Decimal saldoHoy;
  final Decimal interesPagado;
  final Decimal capitalPagado;
  final Decimal totalPagadoHoy;

  /// Starting balance used by the calculator (saldoInicial ?? principal).
  final Decimal saldoInicial;

  /// If a culmination date is set and the loan does NOT amortize to zero by
  /// then, this is the remaining balance at the term. `null` otherwise.
  final Decimal? saldoAlPlazo;

  /// Cuota del tramo en curso (último tramo por `fechaInicio`).
  final Decimal cuotaVigente;
  final DateTime? fechaLiquidacion;
  final bool negAmort;
  final bool alcanzadoLimite1500;
  final bool liquidado;

  const LoanPlan({
    required this.rows,
    required this.interesTotal,
    required this.capitalTotal,
    required this.feciTotal,
    required this.seguroTotal,
    required this.comisionTotal,
    required this.abonoCapitalTotal,
    required this.totalPagadoAcum,
    required this.saldoActual,
    required this.saldoHoy,
    required this.interesPagado,
    required this.capitalPagado,
    required this.totalPagadoHoy,
    required this.saldoInicial,
    required this.saldoAlPlazo,
    required this.cuotaVigente,
    required this.fechaLiquidacion,
    required this.negAmort,
    required this.alcanzadoLimite1500,
    required this.liquidado,
  });
}

/// Pure amortization engine for loans (feature 013, Préstamos).
///
/// Two modes (ADR-013):
///  * [ModoPrestamo.real] — uses each [LoanPayment]'s bank interest; if the real
///    payments are incomplete, the remainder is projected with the formula (D5).
///  * [ModoPrestamo.calc] — interest is computed by formula (30/360 or actual
///    days). Starts from `saldoInicialBps` or `principalBps` (D3).
///
/// Everything is [Decimal]; never `double`. Each component and the running
/// balance are rounded to 2 decimals **per period** (this is what reconciles
/// the bank to the cent), and the final capital is forced to close at 0.00.
class LoanCalculator {
  static const int _maxPeriods = 1500;
  static final Decimal _half = Decimal.parse('0.005');
  static final Decimal _cent = Decimal.parse('0.01');

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Builds the amortization plan for [loan] with its [conds] (segments) and,
  /// in `real` mode, the bank [pagos]. An optional [strategy], [extraMensual]
  /// and one-time [pagoUnico] add capital to the **projected** portion only.
  /// Starting balance used by the calculator. In `saldoActual` mode it is the
  /// cut-off balance; otherwise `saldoInicialBps ?? principalBps`.
  static Decimal startingBalance(Loan loan) => _fromBps(
    loan.modoInicio == LoanStartMode.saldoActual
        ? (loan.saldoActualBps ?? loan.principalBps)
        : (loan.saldoInicialBps ?? loan.principalBps),
  );

  /// Anchor date: cut-off date for existing loans, issue date otherwise.
  static DateTime startingDate(Loan loan) =>
      loan.modoInicio == LoanStartMode.saldoActual
      ? (loan.fechaCorte ?? loan.fechaEmision)
      : loan.fechaEmision;

  static LoanPlan build(
    Loan loan,
    List<ConditionSegment> conds, {
    List<LoanPayment> pagos = const [],
    Strategy? strategy,
    Decimal? extraMensual,
    ({DateTime fecha, Decimal monto})? pagoUnico,
  }) {
    // --- Resolve extra-payment knobs (strategies act only on projection) ---
    var monthlyExtra = extraMensual ?? Decimal.zero;
    var cuotaPct = Decimal.zero;
    var annualExtra = Decimal.zero;
    var annualMonth = 0;
    DateTime? oneTimeDate;
    var oneTimeAmount = Decimal.zero;

    if (strategy != null) {
      final p = _params(strategy.paramsJson);
      switch (strategy.tipo) {
        case TipoEstrategia.abonoMensual:
          monthlyExtra += _fromBps(_asInt(p['montoBps']));
          break;
        case TipoEstrategia.cuotaPct:
          cuotaPct = _pctFraction(p);
          break;
        case TipoEstrategia.abonoAnual:
          annualExtra = _fromBps(_asInt(p['montoBps']));
          annualMonth = _asInt(p['mes']) ?? 0;
          break;
        case TipoEstrategia.pagoUnico:
          oneTimeDate = DateTime.tryParse('${p['fecha']}');
          oneTimeAmount = _fromBps(_asInt(p['montoBps']));
          break;
        case TipoEstrategia.metaFecha:
          final meta = DateTime.tryParse('${p['fecha']}');
          if (meta != null) {
            monthlyExtra += requiredMonthlyExtra(
              loan,
              conds,
              meta,
              pagos: pagos,
            );
          }
          break;
        case TipoEstrategia.refinanciar:
          break; // reserved, not implemented in v1
      }
    }
    if (pagoUnico != null) {
      oneTimeDate = pagoUnico.fecha;
      oneTimeAmount = pagoUnico.monto;
    }

    final conv = loan.convencion;
    final base = loan.baseAnual;
    final is30360 = conv == Convencion.conv30360;

    final rows = <AmortRow>[];
    var saldo = startingBalance(loan);
    var prevDate = startingDate(loan);
    var liquidado = false;
    var negAmort = false;
    var reached1500 = false;

    // --- Payments: separate pure capital abonos from real bank payments ---
    final sortedPagos = [...pagos]..sort((a, b) => a.fecha.compareTo(b.fecha));
    bool isPureAbono(LoanPayment p) => p.cuotaBps == 0 && p.abonoCapitalBps > 0;
    final realPayments = sortedPagos.where((p) => !isPureAbono(p)).toList();
    final capitalAbonos = sortedPagos.where(isPureAbono).toList();
    // When a loan has no real bank payments, a capital abono must NOT act as
    // the first "real" row: doing so would drop the projected installments
    // dated before it (e.g. an abono in March swallowed January/February).
    // Instead we project the normal schedule and apply each abono at its own
    // date, as an extra capital reduction that only affects later periods.
    final applyAbonosInProjection =
        realPayments.isEmpty && capitalAbonos.isNotEmpty;

    // --- Real payments (bank reconciliation) ---
    final realLoop = applyAbonosInProjection
        ? const <LoanPayment>[]
        : sortedPagos;
    for (var i = 0; i < realLoop.length; i++) {
      if (rows.length >= _maxPeriods) {
        reached1500 = true;
        break;
      }
      final pago = realLoop[i];
      final fecha = pago.fecha;
      final seg = _segmentAt(conds, fecha);
      final tasa = _fromBps(seg?.tasaBps ?? 0);
      final dias = is30360 ? 30 : fecha.difference(prevDate).inDays;
      final cuota = _fromBps(pago.cuotaBps);
      final abonoRaw = _fromBps(pago.abonoCapitalBps);
      final isCapitalOnly = pago.cuotaBps == 0 && abonoRaw > Decimal.zero;
      final interes = isCapitalOnly
          ? Decimal.zero
          : pago.interesRealBps > 0
          ? _fromBps(pago.interesRealBps)
          : _interest(saldo, tasa, dias, is30360, base);
      final feci = isCapitalOnly
          ? Decimal.zero
          : pago.feciBps != 0
          ? _fromBps(pago.feciBps)
          : _feci(saldo, seg?.feciBps ?? 0, dias, is30360, base);
      final seguro = isCapitalOnly ? Decimal.zero : _fromBps(pago.seguroBps);
      final comision = isCapitalOnly
          ? Decimal.zero
          : _fromBps(pago.comisionBps);
      final ajuste = (i == 0 && loan.ajusteInicialBps > 0)
          ? _fromBps(loan.ajusteInicialBps)
          : Decimal.zero;

      var capital = isCapitalOnly
          ? abonoRaw
          : _round2(
              cuota - interes - feci - seguro - comision - ajuste + abonoRaw,
            );
      var appliedAbono = abonoRaw;

      if (capital <= Decimal.zero && saldo > Decimal.zero) {
        negAmort = true;
        saldo = _round2(saldo - capital);
        rows.add(
          _row(
            fecha,
            dias,
            tasa,
            interes,
            feci,
            seguro,
            comision,
            capital,
            saldo,
            true,
            abonoCapital: appliedAbono,
          ),
        );
        prevDate = fecha;
        break;
      }

      if (saldo - capital < _half) {
        capital = saldo;
        saldo = Decimal.zero;
      } else {
        saldo = _round2(saldo - capital);
      }
      if (capital < appliedAbono) appliedAbono = capital;
      rows.add(
        _row(
          fecha,
          dias,
          tasa,
          interes,
          feci,
          seguro,
          comision,
          capital,
          saldo,
          true,
          abonoCapital: appliedAbono,
        ),
      );
      prevDate = fecha;
      if (saldo == Decimal.zero) {
        liquidado = true;
        break;
      }
    }

    // --- Projection with the formula (D5) ---
    if (!liquidado && !negAmort && saldo > Decimal.zero) {
      var oneTimeApplied = oneTimeDate == null;
      var firstProjected = true;
      var abonoIdx = 0;
      while (saldo > Decimal.zero) {
        if (rows.length >= _maxPeriods) {
          reached1500 = true;
          break;
        }
        var fecha = _nextDate(prevDate, loan.diaPago);
        if (firstProjected &&
            loan.modoInicio == LoanStartMode.saldoActual &&
            loan.fechaProximoPago != null &&
            !loan.fechaProximoPago!.isBefore(prevDate)) {
          fecha = loan.fechaProximoPago!;
        }
        firstProjected = false;
        final cul = loan.fechaCulminacion;
        if (cul != null && fecha.isAfter(cul)) break; // out of loan life
        final dias = is30360 ? 30 : fecha.difference(prevDate).inDays;
        final seg = _segmentAt(conds, fecha);
        final tasa = _fromBps(seg?.tasaBps ?? 0);
        final cuota = _fromBps(seg?.cuotaBps ?? 0);
        final interes = _interest(saldo, tasa, dias, is30360, base);
        final feci = _feci(saldo, seg?.feciBps ?? 0, dias, is30360, base);
        final seguro = _fromBps(seg?.seguroBps ?? 0);
        final comision = _fromBps(seg?.comisionBps ?? 0);

        var extra = monthlyExtra;
        if (cuotaPct > Decimal.zero) extra += _round2(cuota * cuotaPct);
        if (annualExtra > Decimal.zero && fecha.month == annualMonth) {
          extra += annualExtra;
        }
        if (!oneTimeApplied &&
            oneTimeDate != null &&
            !fecha.isBefore(oneTimeDate)) {
          extra += oneTimeAmount;
          oneTimeApplied = true;
        }

        // Apply any capital abonos whose date has been reached. The period's
        // interest above is computed on the pre-abono balance, so earlier
        // installments stay untouched and only interest from here on drops.
        var appliedAbono = Decimal.zero;
        if (applyAbonosInProjection) {
          while (abonoIdx < capitalAbonos.length &&
              !fecha.isBefore(capitalAbonos[abonoIdx].fecha)) {
            appliedAbono += _fromBps(capitalAbonos[abonoIdx].abonoCapitalBps);
            abonoIdx++;
          }
        }

        var capital =
            _round2(cuota - interes - feci - seguro - comision) +
            extra +
            appliedAbono;

        if (capital <= Decimal.zero && saldo > Decimal.zero) {
          negAmort = true;
          saldo = _round2(saldo - capital);
          rows.add(
            _row(
              fecha,
              dias,
              tasa,
              interes,
              feci,
              seguro,
              comision,
              capital,
              saldo,
              false,
              abonoCapital: appliedAbono,
            ),
          );
          prevDate = fecha;
          break;
        }

        if (saldo - capital < _half) {
          capital = saldo;
          saldo = Decimal.zero;
        } else {
          saldo = _round2(saldo - capital);
        }
        rows.add(
          _row(
            fecha,
            dias,
            tasa,
            interes,
            feci,
            seguro,
            comision,
            capital,
            saldo,
            false,
            abonoCapital: appliedAbono,
          ),
        );
        prevDate = fecha;
        if (saldo == Decimal.zero) {
          liquidado = true;
          break;
        }
      }
    }

    final abonosHoy = capitalAbonos
        .where((p) => !p.fecha.isAfter(DateTime.now()))
        .fold(Decimal.zero, (a, p) => a + _fromBps(p.abonoCapitalBps));
    return _toPlan(
      loan,
      conds,
      rows,
      liquidado,
      negAmort,
      reached1500,
      abonosHoy,
    );
  }

  /// Smallest monthly extra that makes the projected portion pay off on or
  /// before [meta]. Returns `Decimal.zero` if it is already met or unreachable.
  /// Resolved by **binary search** (D7).
  static Decimal requiredMonthlyExtra(
    Loan loan,
    List<ConditionSegment> conds,
    DateTime meta, {
    List<LoanPayment> pagos = const [],
  }) {
    final basePlan = build(loan, conds, pagos: pagos);
    if (basePlan.fechaLiquidacion != null &&
        !basePlan.fechaLiquidacion!.isAfter(meta)) {
      return Decimal.zero;
    }

    // Upper bound: paying the whole starting balance as extra pays it off in the
    // first projected period (monotonic worst case).
    final hiSeed = startingBalance(loan);
    final hiPlan = build(loan, conds, pagos: pagos, extraMensual: hiSeed);
    if (hiPlan.fechaLiquidacion == null ||
        hiPlan.fechaLiquidacion!.isAfter(meta)) {
      return Decimal.zero; // unreachable
    }

    var lo = Decimal.zero;
    var hi = hiSeed;
    for (var i = 0; i < 60; i++) {
      final mid = _div(lo + hi, Decimal.fromInt(2));
      final plan = build(loan, conds, pagos: pagos, extraMensual: mid);
      final ok =
          plan.fechaLiquidacion != null &&
          !plan.fechaLiquidacion!.isAfter(meta);
      if (ok) {
        hi = mid;
      } else {
        lo = mid;
      }
      if ((hi - lo) < _cent) break;
    }

    var result = _round2(hi);
    final check = build(loan, conds, pagos: pagos, extraMensual: result);
    if (check.fechaLiquidacion == null ||
        check.fechaLiquidacion!.isAfter(meta)) {
      result += _cent;
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  static AmortRow _row(
    DateTime fecha,
    int dias,
    Decimal tasa,
    Decimal interes,
    Decimal feci,
    Decimal seguro,
    Decimal comision,
    Decimal capital,
    Decimal saldo,
    bool real, {
    Decimal? abonoCapital,
  }) {
    final totalPagado = _round2(interes + feci + seguro + comision + capital);
    return AmortRow(
      fecha: fecha,
      dias: dias,
      tasa: tasa,
      interes: interes,
      feci: feci,
      seguro: seguro,
      comision: comision,
      capital: capital,
      totalPagado: totalPagado,
      saldo: saldo,
      real: real,
      abonoCapital: abonoCapital ?? Decimal.zero,
    );
  }

  static LoanPlan _toPlan(
    Loan loan,
    List<ConditionSegment> conds,
    List<AmortRow> rows,
    bool liquidado,
    bool negAmort,
    bool reached1500,
    Decimal abonosHoy,
  ) {
    var interesTotal = Decimal.zero;
    var capitalTotal = Decimal.zero;
    var feciTotal = Decimal.zero;
    var seguroTotal = Decimal.zero;
    var comisionTotal = Decimal.zero;
    var abonoCapitalTotal = Decimal.zero;
    var totalPagadoAcum = Decimal.zero;
    for (final r in rows) {
      interesTotal += r.interes;
      capitalTotal += r.capital;
      feciTotal += r.feci;
      seguroTotal += r.seguro;
      comisionTotal += r.comision;
      abonoCapitalTotal += r.abonoCapital;
      totalPagadoAcum += r.totalPagado;
    }
    final saldoInicial = startingBalance(loan);
    final saldoActual = rows.isNotEmpty ? rows.last.saldo : saldoInicial;

    // As-of-today snapshot (only rows already dated).
    final today = DateTime.now();
    var interesPagado = Decimal.zero;
    var capitalPagado = Decimal.zero;
    var totalPagadoHoy = Decimal.zero;
    var saldoHoy = saldoInicial;
    var abonoEnFilasHoy = Decimal.zero;
    for (final r in rows) {
      if (!r.fecha.isAfter(today)) {
        interesPagado += r.interes;
        capitalPagado += r.capital;
        totalPagadoHoy += r.totalPagado;
        abonoEnFilasHoy += r.abonoCapital;
        saldoHoy = r.saldo;
      }
    }
    // Abonos already made (dated on/before today) that the schedule folded
    // into a FUTURE cuota row must still reduce the current balance and
    // progress today (e.g. an abono made mid-month before the next cuota).
    final abonosPendientes = abonosHoy - abonoEnFilasHoy;
    if (abonosPendientes > Decimal.zero) {
      saldoHoy -= abonosPendientes;
      if (saldoHoy < Decimal.zero) saldoHoy = Decimal.zero;
      capitalPagado += abonosPendientes;
      totalPagadoHoy += abonosPendientes;
    }

    final fechaLiquidacion = liquidado && rows.isNotEmpty
        ? rows.last.fecha
        : null;
    final saldoAlPlazo =
        (!liquidado && loan.fechaCulminacion != null && rows.isNotEmpty)
        ? rows.last.saldo
        : null;
    return LoanPlan(
      rows: rows,
      interesTotal: interesTotal,
      capitalTotal: capitalTotal,
      feciTotal: feciTotal,
      seguroTotal: seguroTotal,
      comisionTotal: comisionTotal,
      abonoCapitalTotal: abonoCapitalTotal,
      totalPagadoAcum: totalPagadoAcum,
      saldoActual: saldoActual,
      saldoHoy: saldoHoy,
      interesPagado: interesPagado,
      capitalPagado: capitalPagado,
      totalPagadoHoy: totalPagadoHoy,
      saldoInicial: saldoInicial,
      saldoAlPlazo: saldoAlPlazo,
      cuotaVigente: _cuotaVigente(conds),
      fechaLiquidacion: fechaLiquidacion,
      negAmort: negAmort,
      alcanzadoLimite1500: reached1500,
      liquidado: liquidado,
    );
  }

  static Decimal _cuotaVigente(List<ConditionSegment> conds) {
    if (conds.isEmpty) return Decimal.zero;
    var best = conds.first;
    for (final c in conds) {
      if (c.fechaInicio.isAfter(best.fechaInicio)) best = c;
    }
    return _fromBps(best.cuotaBps);
  }

  /// The governing segment for a payment landing on [d]: greatest
  /// `fechaInicio <= d` (ties → most recent). If `d` precedes all segments,
  /// the earliest segment is used (robustness).
  static ConditionSegment? _segmentAt(
    List<ConditionSegment> conds,
    DateTime d,
  ) {
    if (conds.isEmpty) return null;
    ConditionSegment? best;
    for (final c in conds) {
      if (!c.fechaInicio.isAfter(d)) {
        if (best == null || c.fechaInicio.isAfter(best.fechaInicio)) {
          best = c;
        }
      }
    }
    if (best == null) {
      var earliest = conds.first;
      for (final c in conds) {
        if (c.fechaInicio.isBefore(earliest.fechaInicio)) earliest = c;
      }
      best = earliest;
    }
    return best;
  }

  /// Next payment date: one month after [prev], clamped to [diaPago] or the
  /// last day of the month.
  static DateTime _nextDate(DateTime prev, int diaPago) {
    final m = prev.month + 1;
    final ny = prev.year + (m - 1) ~/ 12;
    final nm = (m - 1) % 12 + 1;
    final lastDay = DateTime(ny, nm + 1, 0).day;
    final dd = diaPago > lastDay ? lastDay : diaPago;
    return DateTime(ny, nm, dd);
  }

  static Decimal _interest(
    Decimal saldo,
    Decimal tasa,
    int dias,
    bool is30360,
    int base,
  ) {
    if (is30360) {
      return _round2(_div(saldo * tasa, Decimal.fromInt(12)));
    }
    return _round2(
      _div(saldo * tasa * Decimal.fromInt(dias), Decimal.fromInt(base)),
    );
  }

  static Decimal _feci(
    Decimal saldo,
    int feciBps,
    int dias,
    bool is30360,
    int base,
  ) {
    if (feciBps == 0) return Decimal.zero;
    final days = is30360 ? 30 : dias;
    final rate = _fromBps(feciBps);
    return _round2(
      _div(saldo * rate * Decimal.fromInt(days), Decimal.fromInt(base)),
    );
  }

  static Decimal _fromBps(int? bps) => DecimalUtils.fromBps(bps ?? 0);

  static Decimal _round2(Decimal v) => DecimalUtils.round2(v);

  /// Exact division to a high precision [Decimal] (rounded later to 2dp).
  static Decimal _div(Decimal a, Decimal b) =>
      (a.toRational() / b.toRational()).toDecimal(scaleOnInfinitePrecision: 30);

  static Map<String, dynamic> _params(String json) {
    final s = json.trim();
    if (s.isEmpty) return const {};
    try {
      final decoded = jsonDecode(s);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return decoded.map((k, v) => MapEntry('$k', v));
    } catch (_) {
      // ignore malformed params
    }
    return const {};
  }

  static int? _asInt(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v');
  }

  static Decimal _pctFraction(Map<String, dynamic> p) {
    // `pctBps` (e.g. 1000 = 10%) preferred; fall back to `pct` as whole percent.
    final bps = _asInt(p['pctBps'] ?? p['pct']);
    if (bps == null) return Decimal.zero;
    final divisor = p.containsKey('pctBps') ? 10000 : 100;
    return _div(Decimal.fromInt(bps), Decimal.fromInt(divisor));
  }
}
