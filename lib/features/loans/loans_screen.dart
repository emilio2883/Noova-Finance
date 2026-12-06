import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../shared/ui/empty_state.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/ui/loading_state.dart';
import 'loans_providers.dart';
import 'widgets/loan_widgets.dart';

/// Loans list. Pure view over precomputed [LoanListEntry] summaries.
class LoansListView extends StatelessWidget {
  final List<LoanListEntry> entries;
  final Decimal consolidated;
  final VoidCallback onNew;
  final ValueChanged<int> onOpen;

  const LoansListView({
    super.key,
    required this.entries,
    required this.consolidated,
    required this.onNew,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loansTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('loansNewFab'),
        onPressed: onNew,
        icon: const Icon(Icons.add),
        label: Text(l10n.loansNew),
      ),
      body: entries.isEmpty
          ? EmptyState(
              icon: Icons.account_balance_outlined,
              title: l10n.loansEmptyTitle,
              message: l10n.loansEmptyMessage,
              actionLabel: l10n.loansNew,
              onAction: onNew,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                LoanSectionCard(
                  child: Row(
                    children: [
                      Icon(Icons.account_balance_wallet_outlined,
                          color: c.primary, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.loansDebtTotal,
                          style:
                              TextStyle(fontSize: 13, color: c.textSecondary),
                        ),
                      ),
                      Text(
                        loanMoney(consolidated),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: c.warning,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                for (final e in entries)
                  _LoanCard(entry: e, onTap: () => onOpen(e.loan.id)),
              ],
            ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final LoanListEntry entry;
  final VoidCallback onTap;

  const _LoanCard({required this.entry, required this.onTap});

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
                          fontSize: 16, fontWeight: FontWeight.w700),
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
                    icon: Icon(Icons.more_vert, size: 20, color: c.textSecondary),
                    onSelected: (v) {
                      if (v == 'edit') context.push('/loans/${loan.id}/edit');
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Editar préstamo'),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (loan.banco != null && loan.banco!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  loan.banco!,
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
              ],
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
                      entry.isReal ? c.success : c.primary),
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
      BuildContext context, String label, String value, Color color) {
    final c = context.app.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700, color: color),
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
        body: const LoadingState(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.loansTitle)),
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
      ),
    );
  }
}
