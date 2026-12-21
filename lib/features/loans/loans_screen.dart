import 'package:decimal/decimal.dart';
import 'package:isar_community/isar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/i18n_lite.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/providers.dart';
import '../../data/models/loan.dart';
import '../../data/models/condition_segment.dart';
import '../../data/models/loan_payment.dart';
import '../../data/models/strategy.dart';
import '../../data/services/loan_payment_mirror.dart';
import 'widgets/loans_settings_section.dart';
import '../../shared/ui/empty_state.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/ui/loading_state.dart';
import '../../shared/widgets/main_nav_bar.dart';
import 'loans_providers.dart';
import 'widgets/loan_widgets.dart';
import 'widgets/loan_capital_payments_sheet.dart';

/// Loans list. Pure view over precomputed [LoanListEntry] summaries.
class LoansListView extends StatelessWidget {
  final List<LoanListEntry> entries;
  final Decimal consolidated;
  final VoidCallback onNew;
  final ValueChanged<int> onOpen;
  final ValueChanged<int>? onDelete;
  final ValueChanged<Loan>? onCapitalPayment;

  const LoansListView({
    super.key,
    required this.entries,
    required this.consolidated,
    required this.onNew,
    required this.onOpen,
    this.onDelete,
    this.onCapitalPayment,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loansTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('loansNewFab'),
        onPressed: onNew,
        icon: const Icon(Icons.add),
        label: Text(l10n.loansNew),
      ),
      bottomNavigationBar: const MainNavBar(location: '/loans'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          const LoansSettingsSection(),
          const SizedBox(height: 4),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: EmptyState(
                icon: Icons.account_balance_outlined,
                title: l10n.loansEmptyTitle,
                message: l10n.loansEmptyMessage,
              ),
            )
          else ...[
            _LoanBreakdownCard(entries: entries),
            const SizedBox(height: 4),
            for (final e in entries)
              _LoanCard(
                entry: e,
                onTap: () => onOpen(e.loan.id),
                onDelete: onDelete == null ? null : () => onDelete!(e.loan.id),
                onCapitalPayment: onCapitalPayment == null
                    ? null
                    : () => onCapitalPayment!(e.loan),
              ),
          ],
        ],
      ),
    );
  }
}

Widget _kpiRow(BuildContext context, String label, String value) => Padding(
  padding: const EdgeInsets.only(top: 2),
  child: Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Text(
        value,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ],
  ),
);

class _LoanBreakdownCard extends StatelessWidget {
  final List<LoanListEntry> entries;
  const _LoanBreakdownCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final active = entries
        .where((e) => e.loan.estado == EstadoPrestamo.activo)
        .toList();
    final byType = <LoanType, Decimal>{};
    for (final e in active) {
      byType[e.loan.tipo] =
          (byType[e.loan.tipo] ?? Decimal.zero) + e.saldoActual;
    }
    final sorted = byType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = active.fold<Decimal>(
      Decimal.zero,
      (a, e) => a + e.saldoActual,
    );
    final cuotaTotal = active.fold<Decimal>(
      Decimal.zero,
      (a, e) => a + DecimalUtils.fromBps(e.loan.cuotaActualBps),
    );
    final saldoInicialTotal = active.fold<Decimal>(
      Decimal.zero,
      (a, e) => a + e.saldoInicial,
    );
    final capitalPagadoTotal = active.fold<Decimal>(
      Decimal.zero,
      (a, e) => a + e.capitalPagado,
    );
    final pctGlobal = saldoInicialTotal > Decimal.zero
        ? (capitalPagadoTotal.toRational() / saldoInicialTotal.toRational())
              .toDecimal(scaleOnInfinitePrecision: 6)
        : Decimal.zero;
    final pctTxt = '${(pctGlobal * Decimal.fromInt(100)).toStringAsFixed(1)}%';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  size: 18,
                  color: app.colors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr(context, 'Deuda por tipo', 'Debt by type'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  loanMoney(total),
                  style: TextStyle(fontSize: 12, color: app.colors.warning),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final row in sorted.take(3))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        loanTypeLabel(context, row.key),
                        style: TextStyle(
                          fontSize: 11,
                          color: app.colors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      loanMoney(row.value),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            const Divider(height: 14),
            _kpiRow(
              context,
              tr(context, 'Cuota mensual total', 'Total monthly payment'),
              loanMoney(cuotaTotal),
            ),
            _kpiRow(context, tr(context, 'Pagado', 'Paid'), pctTxt),
            _kpiRow(
              context,
              tr(context, 'Préstamos activos', 'Active loans'),
              '${active.length}',
            ),
          ],
        ),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final LoanListEntry entry;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onCapitalPayment;

  const _LoanCard({
    required this.entry,
    required this.onTap,
    this.onDelete,
    this.onCapitalPayment,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final loan = entry.loan;
    final pct = entry.pctPagado.toDouble();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: context.app.radii.brMd,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      loan.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  LoanModeBadge(
                    label: entry.isReal
                        ? l10n.loansBadgeReal
                        : l10n.loansBadgeCalc,
                    real: entry.isReal,
                  ),
                  PopupMenuButton<String>(
                    key: ValueKey('loanCardMenu_${loan.id}'),
                    icon: Icon(
                      Icons.more_vert,
                      size: 20,
                      color: c.textSecondary,
                    ),
                    onSelected: (v) {
                      if (v == 'edit') {
                        context.push('/loans/${loan.id}/edit');
                      } else if (v == 'capital') {
                        onCapitalPayment?.call();
                      } else if (v == 'delete') {
                        onDelete?.call();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text(
                            tr(context, 'Editar préstamo', 'Edit loan'),
                          ),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'capital',
                        child: ListTile(
                          leading: const Icon(Icons.savings_outlined),
                          title: Text(l10n.loansCapitalPayment),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline, color: c.danger),
                          title: Text(
                            tr(context, 'Eliminar préstamo', 'Delete loan'),
                          ),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${loanTypeLabel(context, loan.tipo)}${loan.banco == null || loan.banco!.isEmpty ? '' : ' · ${loan.banco}'}',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _metric(
                      context,
                      l10n.loansSaldoActual,
                      loanMoney(entry.saldoActual),
                      c.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: _metric(
                      context,
                      l10n.loansCuotaVigente,
                      loanMoney(entry.plan.cuotaVigente),
                      c.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: context.app.radii.brXs,
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 7,
                  backgroundColor: c.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    entry.isReal ? c.success : c.primary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.loansPctPagado(entry.pctPagadoInt),
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    final c = context.app.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Provider-backed list screen.
class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(loansListProvider);
    final debt = ref.watch(loansDebtProvider).valueOrNull ?? Decimal.zero;
    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.loansTitle)),
        bottomNavigationBar: const MainNavBar(location: '/loans'),
        body: const LoadingState(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.loansTitle)),
        bottomNavigationBar: const MainNavBar(location: '/loans'),
        body: ErrorState(
          message: l10n.loansLoadError,
          onRetry: () => ref.invalidate(loansListProvider),
        ),
      ),
      data: (entries) => LoansListView(
        entries: entries,
        consolidated: debt,
        onNew: () => context.push('/loans/new'),
        onOpen: (id) => context.push('/loans/$id'),
        onDelete: (id) => _deleteLoan(context, ref, id),
        onCapitalPayment: (loan) => _manageCapitalPayments(context, ref, loan),
      ),
    );
  }

  Future<void> _manageCapitalPayments(
    BuildContext context,
    WidgetRef ref,
    Loan loan,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LoanCapitalPaymentsSheet(loan: loan),
    );
    // The sheet persists changes itself; refresh the summary providers so the
    // card and debt totals reflect the abonos once it closes.
    ref.invalidate(loansListProvider);
    ref.invalidate(loansDebtProvider);
    ref.invalidate(loanDetailProvider(loan.id));
  }

  Future<void> _deleteLoan(BuildContext context, WidgetRef ref, int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Eliminar préstamo', 'Delete loan')),
        content: Text(
          tr(
            context,
            'Se eliminará el préstamo junto con sus condiciones, pagos y '
                'estrategias. Esta acción no se puede deshacer.',
            'The loan will be deleted with its terms, payments and strategies. '
                'This cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'Cancelar', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.app.colors.danger,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(context, 'Eliminar', 'Delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final isar = await ref.read(isarProvider.future);
      final pays = await isar.loanPayments.filter().loanIdEqualTo(id).findAll();
      // Remove mirrored Consumo expenses before deleting the payments.
      await LoanPaymentMirror.deleteForPayments(
        isar,
        pays.map((e) => e.id).toList(),
      );
      await isar.writeTxn(() async {
        final conds = await isar.conditionSegments
            .filter()
            .loanIdEqualTo(id)
            .findAll();
        final strats = await isar.strategys
            .filter()
            .loanIdEqualTo(id)
            .findAll();
        await isar.conditionSegments.deleteAll(conds.map((e) => e.id).toList());
        await isar.loanPayments.deleteAll(pays.map((e) => e.id).toList());
        await isar.strategys.deleteAll(strats.map((e) => e.id).toList());
        await isar.loans.delete(id);
      });
      ref.invalidate(loansListProvider);
      ref.invalidate(loansDebtProvider);
      ref.invalidate(loanDetailProvider(id));
      ref.invalidate(dashboardProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'Error al eliminar: $e', 'Error deleting: $e'),
            ),
          ),
        );
      }
    }
  }
}
