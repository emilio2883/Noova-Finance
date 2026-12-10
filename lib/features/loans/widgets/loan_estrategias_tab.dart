import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../data/models/condition_segment.dart';
import '../../../data/models/loan.dart';
import '../../../data/models/loan_payment.dart';
import '../../../data/models/strategy.dart';
import '../../../data/services/strategy_engine.dart';
import 'loan_widgets.dart';

/// "Estrategias" tab: comparator of payoff scenarios, a target-date solver and
/// apply/add actions. All math comes from [StrategyEngine] (T3).
class LoanEstrategiasTab extends StatefulWidget {
  final Loan loan;
  final List<ConditionSegment> conds;
  final List<LoanPayment> pagos;
  final List<Strategy> strategies;
  final Future<void> Function(Strategy strategy)? onAddStrategy;
  final Future<void> Function(Strategy strategy)? onApplyStrategy;
  final Future<void> Function(Strategy strategy)? onUpdateStrategy;
  final Future<void> Function(Strategy strategy)? onDeleteStrategy;

  const LoanEstrategiasTab({
    super.key,
    required this.loan,
    required this.conds,
    required this.pagos,
    required this.strategies,
    this.onAddStrategy,
    this.onApplyStrategy,
    this.onUpdateStrategy,
    this.onDeleteStrategy,
  });

  @override
  State<LoanEstrategiasTab> createState() => _LoanEstrategiasTabState();
}

class _LoanEstrategiasTabState extends State<LoanEstrategiasTab> {
  late DateTime _meta;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _meta = DateTime(now.year + 1, now.month, 1);
  }

  bool get _en =>
      Localizations.localeOf(context).languageCode == 'en';

  StrategyComparison get _comparison => StrategyEngine.compareStrategies(
        widget.loan,
        widget.conds,
        pagos: widget.pagos,
        strategies: widget.strategies,
        en: _en,
      );

  Decimal get _requiredExtra => StrategyEngine.requiredMonthlyExtra(
        widget.loan,
        widget.conds,
        _meta,
        pagos: widget.pagos,
      );

  Future<void> _refinance() async {
    final l10n = AppLocalizations.of(context);
    final last = widget.conds.isEmpty
        ? null
        : widget.conds.reduce((a, b) => b.fechaInicio.isAfter(a.fechaInicio) ? b : a);
    final rateCtrl = TextEditingController(
        text: last == null ? '' : (last.tasaBps / 100).toStringAsFixed(2));
    final yearsCtrl = TextEditingController(text: '30');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Simular refinanciamiento', 'Simulate refinancing')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('refiRateField'),
              controller: rateCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: tr(context, 'Nueva tasa anual (%)', 'New annual rate (%)')),
            ),
            TextField(
              key: const ValueKey('refiYearsField'),
              controller: yearsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: tr(context, 'Nuevo plazo (años)', 'New term (years)')),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              key: const ValueKey('refiRun'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr(context, 'Calcular', 'Calculate'))),
        ],
      ),
    );
    if (ok != true) return;
    final rate = DecimalUtils.tryParse(rateCtrl.text);
    final years = int.tryParse(yearsCtrl.text.trim()) ?? 0;
    if (rate == null || years <= 0) return;
    final preview = StrategyEngine.refinancePreview(
      widget.loan,
      widget.conds,
      pagos: widget.pagos,
      nuevaTasaBps: DecimalUtils.toBps(rate.shift(-2)),
      plazoMeses: years * 12,
    );
    if (preview == null || !mounted) return;
    final diff = preview.interesActualRestante - preview.interesNuevo;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Resultado del refinanciamiento', 'Refinancing result')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${tr(context, 'Saldo actual', 'Current balance')}: ${loanMoney(preview.saldoActual)}"),
            Text("${tr(context, 'Nueva cuota estimada', 'Estimated new payment')}: ${loanMoney(preview.cuotaNueva)}"),
            Text("${tr(context, 'Plazo nuevo', 'New term')}: ${preview.mesesNuevos} ${tr(context, 'meses', 'months')}"),
            Text("${tr(context, 'Interés restante actual', 'Current remaining interest')}: ${loanMoney(preview.interesActualRestante)}"),
            Text("${tr(context, 'Interés con refinanciamiento', 'Interest with refinancing')}: ${loanMoney(preview.interesNuevo)}"),
            const SizedBox(height: 6),
            Text(
              diff >= Decimal.zero
                  ? "${tr(context, 'Ahorro estimado de intereses', 'Estimated interest savings')}: ${loanMoney(diff)}"
                  : "${tr(context, 'Costo extra estimado de intereses', 'Estimated extra interest cost')}: ${loanMoney(-diff)}",
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: diff >= Decimal.zero
                      ? context.app.colors.success
                      : context.app.colors.danger),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonClose)),
        ],
      ),
    );
  }

  Future<void> _addStrategy() async {
    final l10n = AppLocalizations.of(context);
    final strategy = await showDialog<Strategy>(
      context: context,
      builder: (ctx) => _StrategyFormDialog(
        loanId: widget.loan.id,
        l10n: l10n,
      ),
    );
    if (strategy == null) return;
    await widget.onAddStrategy?.call(strategy);
    if (mounted) setState(() {});
  }

  Strategy? _strategyForName(String name) {
    for (final s in widget.strategies) {
      if (s.nombre == name) return s;
    }
    return null;
  }

  Future<void> _deleteStrategy(Strategy s) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Eliminar estrategia', 'Delete strategy')),
        content: Text("${tr(context, '¿Eliminar', 'Delete')} “${s.nombre}”?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: context.app.colors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(context, 'Eliminar', 'Delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.onDeleteStrategy?.call(s);
    if (mounted) setState(() {});
  }

  Future<void> _editStrategy(Strategy s) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showDialog<Strategy>(
      context: context,
      builder: (ctx) =>
          _StrategyFormDialog(loanId: widget.loan.id, l10n: l10n, initial: s),
    );
    if (updated == null) return;
    if (widget.onUpdateStrategy != null) {
      await widget.onUpdateStrategy!(updated);
    } else {
      await widget.onAddStrategy?.call(updated);
    }
    if (mounted) setState(() {});
  }

  Future<void> _applyMeta() async {
    final strategy = Strategy(
      loanId: widget.loan.id,
      nombre: AppLocalizations.of(context).loansMetaFechaTitle,
      tipo: TipoEstrategia.metaFecha,
      paramsJson: jsonEncode({'fecha': _isoDate(_meta)}),
    );
    await widget.onApplyStrategy?.call(strategy);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).loansStrategyApplied)),
      );
    }
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final cmp = _comparison;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.loansColEstrategia,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary),
              ),
            ),
            IconButton.filledTonal(
              key: const ValueKey('loansRefinanceOpen'),
              tooltip: tr(context, 'Refinanciar (simular)', 'Refinance (simulate)'),
              onPressed: _refinance,
              icon: const Icon(Icons.currency_exchange, size: 18),
            ),
            const SizedBox(width: 4),
            TextButton.icon(
              key: const ValueKey('loansAddStrategyButton'),
              onPressed: _addStrategy,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.loansAddStrategy),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (!cmp.hayResultados)
          LoanSectionCard(
            child: Text(
              l10n.loansEstrategiasEmpty,
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          )
        else
          for (final r in cmp.resultados)
            _resultCard(context, r, l10n, _strategyForName(r.nombre)),
        const SizedBox(height: 8),
        LoanSectionCard(
          title: l10n.loansMetaFechaTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.loansMetaFechaHelp,
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('loansMetaDateButton'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _meta,
                          firstDate: DateTime(
                              DateTime.now().year, DateTime.now().month, 1),
                          lastDate: DateTime(DateTime.now().year + 40, 12, 31),
                        );
                        if (picked != null) setState(() => _meta = picked);
                      },
                      icon: const Icon(Icons.event, size: 18),
                      label: Text(loanDate(_meta)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    key: const ValueKey('loansApplyStrategyButton'),
                    onPressed: _applyMeta,
                    child: Text(l10n.loansApplyStrategy),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _requiredExtra <= Decimal.zero
                  ? Text(
                      l10n.loansMetaUnreachable,
                      style: TextStyle(fontSize: 12, color: c.warning),
                    )
                  : Text(
                      l10n.loansRequiredExtra(loanMoney(_requiredExtra)),
                      key: const ValueKey('loansRequiredExtraText'),
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.primary),
                    ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _suggestionsSection(context, l10n),
      ],
    );
  }

  Future<void> _saveSuggestion(Strategy s) async {
    await widget.onAddStrategy?.call(s);
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context).loansStrategyApplied)));
    }
  }

  Widget _suggestionsSection(BuildContext context, AppLocalizations l10n) {
    final c = context.app.colors;
    final existing = widget.strategies.map((e) => e.nombre).toSet();
    final suggestions =
        StrategyEngine.suggestedStrategies(widget.loan, widget.conds, en: _en)
            .where((s) => !existing.contains(s.nombre))
            .toList();
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr(context, 'Sugerencias automáticas', 'Suggested strategies'),
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary)),
        Text(tr(context, 'Guarda y ajusta cualquiera.', 'Save and adjust any of them.'),
            style: TextStyle(fontSize: 11, color: c.textSecondary)),
        const SizedBox(height: 6),
        for (final s in suggestions) _suggestionCard(context, s, l10n),
      ],
    );
  }

  Widget _suggestionCard(
      BuildContext context, Strategy s, AppLocalizations l10n) {
    final c = context.app.colors;
    final cmp = StrategyEngine.compareStrategies(widget.loan, widget.conds,
        pagos: widget.pagos, strategies: [s], en: _en);
    if (cmp.resultados.isEmpty) return const SizedBox.shrink();
    final r = cmp.resultados.first;
    final hasImpact = r.interesFuturoAhorrado > Decimal.zero;
    return LoanSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.nombre,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary)),
              ),
              TextButton(
                key: ValueKey('saveSuggestion_${s.nombre}'),
                onPressed: () => _saveSuggestion(s),
                child: Text(l10n.loansApplyStrategy),
              ),
            ],
          ),
          Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              _metric(context, l10n.loansColLiquida,
                  r.fechaLiquidacion == null
                      ? l10n.loansSinLiquidacion
                      : loanDate(r.fechaLiquidacion!)),
              _metric(context, l10n.loansColTiempoGanado,
                  '${r.mesesAhorrados} ${l10n.loansMonthsUnit}'),
              _metric(
                  context,
                  l10n.loansColInteresAhorrado,
                  hasImpact
                      ? loanMoney(r.interesFuturoAhorrado)
                      : l10n.loansNoImpact,
                  color: hasImpact ? c.success : c.textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultCard(BuildContext context, StrategyResult r,
      AppLocalizations l10n, Strategy? strategy) {
    final c = context.app.colors;
    final ahorro = r.interesFuturoAhorrado;
    final hasImpact = ahorro > Decimal.zero;
    return LoanSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.nombre,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary),
                ),
              ),
              if (strategy != null)
                IconButton(
                  key: ValueKey('editStrategy_${r.nombre}'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  tooltip: tr(context, 'Editar estrategia', 'Edit strategy'),
                  onPressed: () => _editStrategy(strategy),
                ),
              if (strategy != null)
                IconButton(
                  key: ValueKey('deleteStrategy_${r.nombre}'),
                  icon: Icon(Icons.delete_outline,
                      size: 18, color: context.app.colors.danger),
                  tooltip: tr(context, 'Eliminar estrategia', 'Delete strategy'),
                  onPressed: () => _deleteStrategy(strategy),
                ),
              if (r.esMejor)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.success.withValues(alpha: 0.18),
                    borderRadius: context.app.radii.brXl,
                  ),
                  child: Text(
                    l10n.loansStrategyBest,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: c.success),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              _metric(
                  context,
                  l10n.loansColLiquida,
                  r.fechaLiquidacion == null
                      ? l10n.loansSinLiquidacion
                      : loanDate(r.fechaLiquidacion!)),
              _metric(context, l10n.loansColTiempoGanado,
                  '${r.mesesAhorrados} ${l10n.loansMonthsUnit}'),
              _metric(context, l10n.loansColInteresAhorrado,
                  hasImpact ? loanMoney(ahorro) : l10n.loansNoImpact,
                  color: hasImpact ? c.success : c.textSecondary),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            r.descripcion,
            key: ValueKey('loansStrategyDesc_${r.nombre}'),
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value,
      {Color? color}) {
    final c = context.app.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: c.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color ?? c.textPrimary),
        ),
      ],
    );
  }
}

/// Dialog to create a strategy. Supports abonoMensual, cuotaPct, abonoAnual and
/// pagoUnico (v1).
class _StrategyFormDialog extends StatefulWidget {
  final int loanId;
  final AppLocalizations l10n;
  final Strategy? initial;

  const _StrategyFormDialog(
      {required this.loanId, required this.l10n, this.initial});

  @override
  State<_StrategyFormDialog> createState() => _StrategyFormDialogState();
}

class _StrategyFormDialogState extends State<_StrategyFormDialog> {
  TipoEstrategia _tipo = TipoEstrategia.abonoMensual;
  final _nombre = TextEditingController();
  final _monto = TextEditingController();
  final _pct = TextEditingController();
  final _mes = TextEditingController(text: '12');
  DateTime _fecha = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    final s = widget.initial;
    if (s == null) return;
    _nombre.text = s.nombre;
    _tipo = s.tipo;
    try {
      final p = jsonDecode(s.paramsJson);
      if (p is Map) {
        if (p['montoBps'] != null) {
          _monto.text =
              DecimalUtils.fromBps(p['montoBps'] as int).toStringAsFixed(2);
        }
        if (p['pctBps'] != null) {
          _pct.text = (DecimalUtils.fromBps(p['pctBps'] as int) *
                  Decimal.fromInt(100))
              .toStringAsFixed(2);
        } else if (p['pct'] != null) {
          _pct.text = '${p['pct']}';
        }
        if (p['mes'] != null) _mes.text = '${p['mes']}';
        final f = DateTime.tryParse('${p['fecha']}');
        if (f != null) _fecha = f;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    _pct.dispose();
    super.dispose();
  }

  List<(TipoEstrategia, String)> _types(AppLocalizations l10n) => [
        (TipoEstrategia.abonoMensual, l10n.loansStrategyAbonoMensual),
        (TipoEstrategia.cuotaPct, l10n.loansStrategyCuotaPct),
        (TipoEstrategia.abonoAnual, l10n.loansStrategyAbonoAnual),
        (TipoEstrategia.pagoUnico, l10n.loansStrategyPagoUnico),
      ];

  void _submit() {
    final l10n = widget.l10n;
    final params = <String, dynamic>{};
    final name = _nombre.text.trim();
    switch (_tipo) {
      case TipoEstrategia.abonoMensual:
      case TipoEstrategia.abonoAnual:
        final m = DecimalUtils.tryParse(_monto.text);
        if (m == null || m <= Decimal.zero) return;
        params['montoBps'] = DecimalUtils.toBps(m);
        if (_tipo == TipoEstrategia.abonoAnual) {
          params['mes'] = int.tryParse(_mes.text.trim()) ?? 12;
        }
        break;
      case TipoEstrategia.cuotaPct:
        final p = DecimalUtils.tryParse(_pct.text);
        if (p == null || p <= Decimal.zero) return;
        params['pctBps'] = DecimalUtils.toBps(p);
        break;
      case TipoEstrategia.pagoUnico:
        final m = DecimalUtils.tryParse(_monto.text);
        if (m == null || m <= Decimal.zero) return;
        params['montoBps'] = DecimalUtils.toBps(m);
        params['fecha'] =
            '${_fecha.year.toString().padLeft(4, '0')}-${_fecha.month.toString().padLeft(2, '0')}-${_fecha.day.toString().padLeft(2, '0')}';
        break;
      default:
        return;
    }
    final tipoLabel = _types(l10n)
        .firstWhere((e) => e.$1 == _tipo, orElse: () => (_tipo, ''))
        .$2;
    final strategy = Strategy(
      loanId: widget.loanId,
      nombre: name.isEmpty ? tipoLabel : name,
      tipo: _tipo,
      paramsJson: jsonEncode(params),
    );
    if (widget.initial != null) strategy.id = widget.initial!.id;
    Navigator.pop(context, strategy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.loansNewStrategyTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('strategyNameField'),
              controller: _nombre,
              decoration:
                  InputDecoration(labelText: l10n.loansStrategyNameLabel),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<TipoEstrategia>(
              key: const ValueKey('strategyTypeField'),
              value: _tipo,
              isExpanded: true,
              decoration:
                  InputDecoration(labelText: l10n.loansStrategyTypeLabel),
              items: [
                for (final t in _types(l10n))
                  DropdownMenuItem(value: t.$1, child: Text(t.$2)),
              ],
              onChanged: (v) => setState(() => _tipo = v ?? _tipo),
            ),
            const SizedBox(height: 8),
            if (_tipo == TipoEstrategia.abonoMensual ||
                _tipo == TipoEstrategia.abonoAnual ||
                _tipo == TipoEstrategia.pagoUnico)
              TextField(
                key: const ValueKey('strategyMontoField'),
                controller: _monto,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    InputDecoration(labelText: l10n.loansStrategyMontoLabel),
              ),
            if (_tipo == TipoEstrategia.cuotaPct)
              TextField(
                key: const ValueKey('strategyPctField'),
                controller: _pct,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    InputDecoration(labelText: l10n.loansStrategyPctLabel),
              ),
            if (_tipo == TipoEstrategia.abonoAnual)
              TextField(
                key: const ValueKey('strategyMesField'),
                controller: _mes,
                keyboardType: TextInputType.number,
                decoration:
                    InputDecoration(labelText: l10n.loansStrategyMesLabel),
              ),
            if (_tipo == TipoEstrategia.pagoUnico) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _fecha,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(DateTime.now().year + 40, 12, 31),
                  );
                  if (picked != null) setState(() => _fecha = picked);
                },
                icon: const Icon(Icons.event, size: 18),
                label: Text(
                    '${l10n.loansStrategyFechaLabel}: ${loanDate(_fecha)}'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('strategySaveButton'),
          onPressed: _submit,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
