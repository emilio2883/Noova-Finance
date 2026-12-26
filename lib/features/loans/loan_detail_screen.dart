import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../shared/ui/error_state.dart';
import '../../shared/ui/loading_state.dart';
import 'loans_providers.dart';
import 'widgets/loan_condiciones_tab.dart';
import 'widgets/loan_estrategias_tab.dart';
import 'widgets/loan_plan_tab.dart';
import 'widgets/loan_resumen_tab.dart';
import 'widgets/loan_equity_tab.dart';
import '../../data/models/condition_segment.dart';
import '../../data/models/loan.dart';
import '../../data/models/loan_payment.dart';
import '../../data/models/strategy.dart';
import '../../data/services/loan_calculator.dart';
import '../../data/services/loan_payment_mirror.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../../data/providers.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/recurring_rule.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/i18n_lite.dart';

/// Detail view with the four tabs (Resumen · Plan · Condiciones · Estrategias).
/// Holds a local working copy of segments/payments/strategies so tab-local
/// edits are reflected immediately; persistence is delegated to callbacks.
class LoanDetailView extends StatefulWidget {
  final LoanDetail detail;
  final Future<void> Function(List<ConditionSegment> conds)? onSaveConditions;
  final Future<void> Function(LoanPayment payment)? onPersistPayment;
  final Future<void> Function(Strategy strategy)? onAddStrategy;
  final Future<void> Function(Strategy strategy)? onApplyStrategy;
  final Future<void> Function(Strategy strategy)? onUpdateStrategy;
  final Future<void> Function(Strategy strategy)? onDeleteStrategy;
  final Future<void> Function(LoanPlan plan)? onExport;
  final Future<void> Function()? onCreateRecurring;

  const LoanDetailView({
    super.key,
    required this.detail,
    this.onSaveConditions,
    this.onPersistPayment,
    this.onAddStrategy,
    this.onApplyStrategy,
    this.onUpdateStrategy,
    this.onDeleteStrategy,
    this.onExport,
    this.onCreateRecurring,
  });

  @override
  State<LoanDetailView> createState() => _LoanDetailViewState();
}

class _LoanDetailViewState extends State<LoanDetailView> {
  late List<ConditionSegment> _conds;
  late List<LoanPayment> _pagos;
  late List<Strategy> _strategies;

  @override
  void initState() {
    super.initState();
    _conds = widget.detail.conds;
    _pagos = widget.detail.pagos;
    _strategies = widget.detail.strategies;
  }

  LoanPlan get _plan =>
      LoanCalculator.build(widget.detail.loan, _conds, pagos: _pagos);

  Future<void> _saveConditions(List<ConditionSegment> conds) async {
    await widget.onSaveConditions?.call(conds);
    if (!mounted) return;
    setState(() => _conds = conds);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).loansCondicionApplied),
      ),
    );
  }

  Future<void> _persistPayment(LoanPayment payment) async {
    await widget.onPersistPayment?.call(payment);
    if (!mounted) return;
    setState(() => _pagos = [..._pagos]);
  }

  Future<void> _addStrategy(Strategy s) async {
    await widget.onAddStrategy?.call(s);
    if (!mounted) return;
    setState(() => _strategies = [..._strategies, s]);
  }

  Future<void> _applyStrategy(Strategy s) async {
    await widget.onApplyStrategy?.call(s);
    if (!mounted) return;
    setState(() => _strategies = [..._strategies, s]);
  }

  Future<void> _deleteStrategy(Strategy s) async {
    await widget.onDeleteStrategy?.call(s);
    if (!mounted) return;
    setState(
      () => _strategies = _strategies.where((e) => e.id != s.id).toList(),
    );
  }

  Future<void> _updateStrategy(Strategy s) async {
    await widget.onUpdateStrategy?.call(s);
    if (!mounted) return;
    setState(() {
      _strategies = [for (final e in _strategies) e.id == s.id ? s : e];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final loan = widget.detail.loan;
    final plan = _plan;
    final hasCollateral =
        loan.tipo == LoanType.hipotecarioVivienda ||
        loan.tipo == LoanType.hipotecarioInversion ||
        loan.tipo == LoanType.autoNuevo ||
        loan.tipo == LoanType.autoUsado;
    final tabs = <Widget>[
      Tab(text: l10n.loansTabResumen),
      Tab(text: l10n.loansTabPlan),
      Tab(text: l10n.loansTabCondiciones),
      Tab(text: l10n.loansTabEstrategias),
      if (hasCollateral) const Tab(text: 'Venta'),
      const Tab(text: 'Aprender'),
    ];
    final currentBalanceBps =
        loan.saldoActualBps ?? DecimalUtils.toBps(plan.saldoHoy);

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loan.nombre),
          actions: [
            if (widget.onCreateRecurring != null)
              IconButton(
                key: const ValueKey('loanCreateRecurring'),
                tooltip: tr(context, 'Pago recurrente', 'Recurring payment'),
                icon: const Icon(Icons.event_repeat),
                onPressed: () => widget.onCreateRecurring!(),
              ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: c.primary,
            unselectedLabelColor: c.textSecondary,
            indicatorColor: c.primary,
            tabs: tabs,
          ),
        ),
        body: TabBarView(
          children: [
            LoanResumenTab(loan: loan, plan: plan),
            LoanPlanTab(
              loan: loan,
              conds: _conds,
              pagos: _pagos,
              onPersistPayment: _persistPayment,
              onExport: widget.onExport,
            ),
            LoanCondicionesTab(
              loanId: loan.id,
              conds: _conds,
              onSave: _saveConditions,
            ),
            LoanEstrategiasTab(
              loan: loan,
              conds: _conds,
              pagos: _pagos,
              strategies: _strategies,
              onAddStrategy: _addStrategy,
              onApplyStrategy: _applyStrategy,
              onUpdateStrategy: _updateStrategy,
              onDeleteStrategy: _deleteStrategy,
            ),
            if (hasCollateral)
              LoanSaleTab(
                saldoActualBps: currentBalanceBps,
                valorCompraBps: widget.detail.collateral?.valorCompraBps ?? 0,
                valorMercadoBps:
                    widget.detail.collateral?.valorMercadoActualBps ?? 0,
              ),
            const LoanLearningTab(),
          ],
        ),
      ),
    );
  }
}

/// Provider-backed detail screen for `/loans/:id`.
class LoanDetailScreen extends ConsumerWidget {
  final int id;
  const LoanDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(loanDetailProvider(id));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingState()),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: l10n.loansLoadError,
          onRetry: () => ref.invalidate(loanDetailProvider(id)),
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.loansLoadError)),
          );
        }
        return LoanDetailView(
          detail: detail,
          onCreateRecurring: () => _createRecurring(context, ref, detail),
          onSaveConditions: (conds) async {
            final repo = await ref.read(conditionSegmentRepoProvider.future);
            final existing = await repo.byLoan(id);
            for (final c in existing) {
              await repo.delete(c.id);
            }
            for (final c in conds) {
              c.loanId = id;
              await repo.insert(c);
            }
            ref.invalidate(loansListProvider);
            ref.invalidate(loansDebtProvider);
          },
          onPersistPayment: (payment) async {
            final repo = await ref.read(loanPaymentRepoProvider.future);
            await repo.upsert(payment);
            final settingsRepo = await ref.read(settingsRepoProvider.future);
            final settings = await settingsRepo.get();
            if (settings.loanPaymentsToConsumo ?? false) {
              final isar = await ref.read(isarProvider.future);
              await LoanPaymentMirror.sync(isar, payment);
              ref.invalidate(dashboardProvider);
            }
            ref.invalidate(loansListProvider);
            ref.invalidate(loansDebtProvider);
          },
          onAddStrategy: (strategy) async {
            final repo = await ref.read(strategyRepoProvider.future);
            await repo.insert(strategy);
          },
          onApplyStrategy: (strategy) async {
            final repo = await ref.read(strategyRepoProvider.future);
            await repo.insert(strategy);
          },
          onUpdateStrategy: (strategy) async {
            final repo = await ref.read(strategyRepoProvider.future);
            await repo.update(strategy);
            ref.invalidate(loanDetailProvider(id));
            ref.invalidate(loansListProvider);
          },
          onDeleteStrategy: (strategy) async {
            final repo = await ref.read(strategyRepoProvider.future);
            await repo.delete(strategy.id);
            ref.invalidate(loanDetailProvider(id));
            ref.invalidate(loansListProvider);
          },
          onExport: (plan) => _export(context, ref, detail, plan),
        );
      },
    );
  }

  Future<void> _createRecurring(
    BuildContext context,
    WidgetRef ref,
    LoanDetail detail,
  ) async {
    final entries = await ref.read(loansListProvider.future);
    if (entries.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'Crea primero un préstamo.', 'Create a loan first.'),
            ),
          ),
        );
      }
      return;
    }
    final catRepo = await ref.read(categoryRepoProvider.future);
    final leaves = await catRepo.getLeaves(TransactionType.expense);
    if (leaves.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                context,
                'Crea primero una categoría de gasto.',
                'Create an expense category first.',
              ),
            ),
          ),
        );
      }
      return;
    }
    // Pick a "loan/debt" expense category automatically (users shouldn't have
    // to pick among all categories for a loan payment).
    Category loanCategory() {
      for (final c in leaves) {
        final n = c.name.toLowerCase();
        if (n.contains('préstamo') ||
            n.contains('prestamo') ||
            n.contains('deuda') ||
            n.contains('cuota') ||
            n.contains('loan')) {
          return c;
        }
      }
      return leaves.first;
    }

    LoanListEntry selected = entries.firstWhere(
      (e) => e.loan.id == detail.loan.id,
      orElse: () => entries.first,
    );
    final now = DateTime.now();
    DateTime next = DateTime(
      now.year,
      now.month + 1,
      detail.loan.diaPago.clamp(1, 28),
    );

    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setD) => AlertDialog(
          title: Text(
            tr(
              context,
              'Pago recurrente de préstamo',
              'Loan recurring payment',
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<LoanListEntry>(
                value: selected,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: tr(context, 'Préstamo', 'Loan'),
                  isDense: true,
                ),
                items: [
                  for (final e in entries)
                    DropdownMenuItem(value: e, child: Text(e.loan.nombre)),
                ],
                onChanged: (v) {
                  if (v != null) setD(() => selected = v);
                },
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  context,
                  'Cuota: ${MoneyFormat.format(selected.plan.cuotaVigente)}',
                  'Payment: ${MoneyFormat.format(selected.plan.cuotaVigente)}',
                ),
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              InkWell(
                key: const ValueKey('loanRecurringDate'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx2,
                    initialDate: next,
                    firstDate: DateTime(now.year, now.month, now.day),
                    lastDate: DateTime(now.year + 5),
                  );
                  if (picked != null) {
                    setD(
                      () => next = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                      ),
                    );
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: tr(context, 'Próximo pago', 'Next payment'),
                    isDense: true,
                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                  ),
                  child: Text(
                    MaterialLocalizations.of(ctx2).formatMediumDate(next),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr(context, 'Cancelar', 'Cancel')),
            ),
            FilledButton(
              key: const ValueKey('loanRecurringSave'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr(context, 'Crear', 'Create')),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final repo = await ref.read(recurringRepoProvider.future);
    await repo.insert(
      RecurringRule(
        categoryId: loanCategory().id,
        amountBps: DecimalUtils.toBps(selected.plan.cuotaVigente),
        frequency: RecurringFrequency.monthly,
        type: TransactionType.expense,
        activationDay: next.day,
        startDate: next,
        label: 'Cuota ${selected.loan.nombre}',
        loanId: selected.loan.id,
      ),
    );
    ref.invalidate(recurringRepoProvider);
    ref.invalidate(dashboardProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            context,
            'Pago recurrente creado. Se registrará como LoanPayment al confirmar.',
            'Recurring payment created. It will be recorded as LoanPayment upon confirmation.',
          ),
        ),
      ),
    );
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    LoanDetail detail,
    LoanPlan plan,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final headers = [
      l10n.loansColNum,
      l10n.loansColFecha,
      l10n.loansColDias,
      l10n.loansColTasa,
      l10n.loansColInteres,
      l10n.loansColSegCom,
      l10n.loansColFeci,
      l10n.loansColCapital,
      l10n.loansColTotalPagado,
      l10n.loansColSaldo,
      l10n.loansColAbonoCapital,
    ];
    try {
      final exporter = ref.read(loanExcelExporterProvider);
      await exporter.exportAndShare(
        detail.loan,
        plan,
        headers: headers,
        title: detail.loan.nombre,
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.loansExportDone)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.loansExportError)));
    }
  }
}
