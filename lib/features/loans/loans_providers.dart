import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/condition_segment.dart';
import '../../data/models/loan.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/models/loan_payment.dart';
import '../../data/models/strategy.dart';
import '../../data/models/loan_collateral.dart';
import '../../data/models/loan_valuation.dart';
import '../../data/repositories/loan_collateral_repo.dart';
import '../../data/repositories/loan_valuation_repo.dart';
import '../../data/providers.dart';
import '../../data/repositories/condition_segment_repo.dart';
import '../../data/repositories/loan_payment_repo.dart';
import '../../data/repositories/loan_repo.dart';
import '../../data/repositories/strategy_repo.dart';
import '../../data/services/loan_calculator.dart';
import '../../data/services/loan_excel_exporter.dart';

// ── Repositories ────────────────────────────────────────────────────────────
final loanRepoProvider = FutureProvider<LoanRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return LoanRepository(isar);
});

final conditionSegmentRepoProvider = FutureProvider<ConditionSegmentRepository>(
  (ref) async {
    final isar = await ref.watch(isarProvider.future);
    return ConditionSegmentRepository(isar);
  },
);

final loanPaymentRepoProvider = FutureProvider<LoanPaymentRepository>((
  ref,
) async {
  final isar = await ref.watch(isarProvider.future);
  return LoanPaymentRepository(isar);
});

final strategyRepoProvider = FutureProvider<StrategyRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return StrategyRepository(isar);
});

final loanCollateralRepoProvider = FutureProvider<LoanCollateralRepository>((
  ref,
) async {
  final isar = await ref.watch(isarProvider.future);
  return LoanCollateralRepository(isar);
});

final loanValuationRepoProvider = FutureProvider<LoanValuationRepository>((
  ref,
) async {
  final isar = await ref.watch(isarProvider.future);
  return LoanValuationRepository(isar);
});

final loanExcelExporterProvider = Provider<LoanExcelExporter>((ref) {
  return const LoanExcelExporter();
});

// ── Derived data ────────────────────────────────────────────────────────────

/// One row of the loans list: the loan plus its derived reconciliation figures.
class LoanListEntry {
  final Loan loan;
  final LoanPlan plan;

  /// Starting balance used by the calculator (saldoInicial ?? principal).
  final Decimal saldoInicial;

  /// Principal already repaid with REAL bank payments.
  final Decimal capitalPagado;

  /// Current outstanding balance: last REAL row's balance, else the start.
  final Decimal saldoActual;

  /// 0..1 fraction already repaid.
  final Decimal pctPagado;

  const LoanListEntry({
    required this.loan,
    required this.plan,
    required this.saldoInicial,
    required this.capitalPagado,
    required this.saldoActual,
    required this.pctPagado,
  });

  bool get isReal => loan.modo == ModoPrestamo.real;

  int get pctPagadoInt => (pctPagado * Decimal.fromInt(100))
      .round(scale: 0)
      .toBigInt()
      .toInt()
      .clamp(0, 100);

  factory LoanListEntry.from(
    Loan loan,
    List<ConditionSegment> conds,
    List<LoanPayment> pagos,
  ) {
    final plan = LoanCalculator.build(loan, conds, pagos: pagos);
    final saldoInicial = LoanCalculator.startingBalance(loan);
    // Use the as-of-today amortization (real + projected installments already
    // elapsed), so a loan started years ago shows its CURRENT balance, not the
    // initial principal.
    final capitalPagado = plan.capitalPagado;
    // Pure capital abonos already in effect as of today (dated on/before
    // today). These must reduce the displayed current balance and progress.
    final now = DateTime.now();
    final abonosHoy = pagos
        .where(
          (p) =>
              p.cuotaBps == 0 && p.abonoCapitalBps > 0 && !p.fecha.isAfter(now),
        )
        .fold(
          Decimal.zero,
          (a, p) => a + DecimalUtils.fromBps(p.abonoCapitalBps),
        );
    // "Saldo actual" loans store an authoritative balance snapshot; reduce it
    // by the abonos already made so the card reflects them. Originación loans
    // use the as-of-today plan balance (which already includes the abonos).
    final Decimal saldoActual;
    if (loan.modoInicio == LoanStartMode.saldoActual) {
      final raw =
          DecimalUtils.fromBps(loan.saldoActualBps ?? loan.principalBps) -
          abonosHoy;
      saldoActual = raw < Decimal.zero ? Decimal.zero : raw;
    } else {
      saldoActual = plan.saldoHoy;
    }
    var pct = Decimal.zero;
    if (saldoInicial > Decimal.zero) {
      final pagado = saldoInicial - saldoActual;
      if (pagado > Decimal.zero) {
        pct = (pagado.toRational() / saldoInicial.toRational()).toDecimal(
          scaleOnInfinitePrecision: 6,
        );
      }
      if (pct < Decimal.zero) pct = Decimal.zero;
      if (pct > Decimal.one) pct = Decimal.one;
    }
    return LoanListEntry(
      loan: loan,
      plan: plan,
      saldoInicial: saldoInicial,
      capitalPagado: capitalPagado,
      saldoActual: saldoActual,
      pctPagado: pct,
    );
  }
}

/// All loans with their computed plans/summaries (for the list screen).
final loansListProvider = FutureProvider<List<LoanListEntry>>((ref) async {
  final loanRepo = await ref.watch(loanRepoProvider.future);
  final condRepo = await ref.watch(conditionSegmentRepoProvider.future);
  final payRepo = await ref.watch(loanPaymentRepoProvider.future);

  final loans = await loanRepo.getAll();
  final conds = await condRepo.getAll();
  final pagos = await payRepo.getAll();

  final condsByLoan = <int, List<ConditionSegment>>{};
  for (final c in conds) {
    condsByLoan.putIfAbsent(c.loanId, () => []).add(c);
  }
  final pagosByLoan = <int, List<LoanPayment>>{};
  for (final p in pagos) {
    pagosByLoan.putIfAbsent(p.loanId, () => []).add(p);
  }

  return loans
      .map(
        (l) => LoanListEntry.from(
          l,
          condsByLoan[l.id] ?? const [],
          pagosByLoan[l.id] ?? const [],
        ),
      )
      .toList();
});

/// Consolidated outstanding debt across active loans (D9).
final loansDebtProvider = FutureProvider<Decimal>((ref) async {
  final entries = await ref.watch(loansListProvider.future);
  var total = Decimal.zero;
  for (final e in entries) {
    if (e.loan.estado == EstadoPrestamo.activo) {
      total += e.saldoActual;
    }
  }
  return total;
});

/// Equity of property/vehicle collateral across active loans (market - debt).
final loansEquityProvider = FutureProvider<Decimal>((ref) async {
  final entries = await ref.watch(loansListProvider.future);
  final colRepo = await ref.watch(loanCollateralRepoProvider.future);
  final cols = await colRepo.getAll();
  final byLoan = {for (final c in cols) c.loanId: c};
  var total = Decimal.zero;
  for (final e in entries) {
    if (e.loan.estado == EstadoPrestamo.activo) {
      final col = byLoan[e.loan.id];
      if (col != null) {
        total +=
            DecimalUtils.fromBps(col.valorMercadoActualBps) - e.saldoActual;
      }
    }
  }
  return total;
});

/// Full detail bundle for one loan's detail screen.
class LoanDetail {
  final Loan loan;
  final List<ConditionSegment> conds;
  final List<LoanPayment> pagos;
  final List<Strategy> strategies;
  final LoanPlan plan;
  final LoanCollateral? collateral;
  final List<LoanValuation> valuations;

  const LoanDetail({
    required this.loan,
    required this.conds,
    required this.pagos,
    required this.strategies,
    required this.plan,
    this.collateral,
    this.valuations = const [],
  });
}

final loanDetailProvider = FutureProvider.autoDispose.family<LoanDetail?, int>((
  ref,
  id,
) async {
  final loanRepo = await ref.watch(loanRepoProvider.future);
  final loan = await loanRepo.getById(id);
  if (loan == null) return null;

  final condRepo = await ref.watch(conditionSegmentRepoProvider.future);
  final payRepo = await ref.watch(loanPaymentRepoProvider.future);
  final stratRepo = await ref.watch(strategyRepoProvider.future);

  final conds = await condRepo.byLoan(id);
  final pagos = await payRepo.byLoan(id);
  final strategies = await stratRepo.byLoan(id);
  final collateralRepo = await ref.watch(loanCollateralRepoProvider.future);
  final valuationRepo = await ref.watch(loanValuationRepoProvider.future);
  final collateral = await collateralRepo.byLoan(id);
  final valuations = await valuationRepo.byLoan(id);
  final plan = LoanCalculator.build(loan, conds, pagos: pagos);

  return LoanDetail(
    loan: loan,
    conds: conds,
    pagos: pagos,
    strategies: strategies,
    plan: plan,
    collateral: collateral,
    valuations: valuations,
  );
});
