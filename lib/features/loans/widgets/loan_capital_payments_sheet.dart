import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../data/models/loan.dart';
import '../../../data/models/loan_payment.dart';
import '../../../data/providers.dart';
import '../../../data/services/loan_payment_mirror.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../loans_providers.dart';
import 'loan_capital_payment_sheet.dart';
import 'loan_widgets.dart';

/// Bottom sheet to manage a loan's extraordinary principal payments
/// ("abonos a capital"): list them, add a new one, edit one, or delete one.
///
/// It loads the loan's payments itself, persists changes through the
/// `LoanPaymentRepository`, keeps the optional Consumo mirror in sync, and
/// invalidates the loan/dashboard providers so every screen recalculates.
class LoanCapitalPaymentsSheet extends ConsumerStatefulWidget {
  final Loan loan;
  const LoanCapitalPaymentsSheet({super.key, required this.loan});

  @override
  ConsumerState<LoanCapitalPaymentsSheet> createState() =>
      _LoanCapitalPaymentsSheetState();
}

class _LoanCapitalPaymentsSheetState
    extends ConsumerState<LoanCapitalPaymentsSheet> {
  List<LoanPayment> _abonos = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = await ref.read(loanPaymentRepoProvider.future);
    final all = await repo.byLoan(widget.loan.id);
    final abonos = all.where((p) => p.abonoCapitalBps > 0).toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
    if (mounted) {
      setState(() {
        _abonos = abonos;
        _loading = false;
      });
    }
  }

  void _invalidate() {
    ref.invalidate(loansListProvider);
    ref.invalidate(loansDebtProvider);
    ref.invalidate(loanDetailProvider(widget.loan.id));
  }

  Future<void> _syncMirror(LoanPayment p) async {
    final settings = await (await ref.read(settingsRepoProvider.future)).get();
    if (settings.loanPaymentsToConsumo ?? false) {
      final isar = await ref.read(isarProvider.future);
      await LoanPaymentMirror.sync(isar, p);
      ref.invalidate(dashboardProvider);
    }
  }

  Future<void> _persist(LoanPayment p) async {
    final repo = await ref.read(loanPaymentRepoProvider.future);
    await repo.upsert(p);
    await _syncMirror(p);
    _invalidate();
    await _load();
  }

  Future<void> _delete(LoanPayment p) async {
    final repo = await ref.read(loanPaymentRepoProvider.future);
    await repo.delete(p.id);
    final settings = await (await ref.read(settingsRepoProvider.future)).get();
    if (settings.loanPaymentsToConsumo ?? false) {
      final isar = await ref.read(isarProvider.future);
      await LoanPaymentMirror.deleteForPayments(isar, [p.id]);
      ref.invalidate(dashboardProvider);
    }
    _invalidate();
    await _load();
  }

  Future<void> _add() async {
    final result = await showModalBottomSheet<LoanPayment>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LoanCapitalPaymentSheet(loan: widget.loan),
    );
    if (result == null) return;
    await _persist(result);
    if (!mounted) return;
    _snack(tr(context, 'Abono registrado', 'Capital payment recorded'));
  }

  Future<void> _edit(LoanPayment p) async {
    final result = await showModalBottomSheet<LoanPayment>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LoanCapitalPaymentSheet(loan: widget.loan, initial: p),
    );
    if (result == null) return;
    await _persist(result);
    if (!mounted) return;
    _snack(tr(context, 'Abono actualizado', 'Capital payment updated'));
  }

  Future<void> _confirmDelete(LoanPayment p) async {
    final c = context.app.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Eliminar abono', 'Delete payment')),
        content: Text(
          tr(
            context,
            '¿Eliminar este abono a capital? El plan del préstamo se '
                'recalculará.',
            'Delete this capital payment? The loan plan will be recalculated.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'Cancelar', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(context, 'Eliminar', 'Delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _delete(p);
    if (!mounted) return;
    _snack(tr(context, 'Abono eliminado', 'Capital payment deleted'));
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(context, 'Abonos a capital', 'Capital payments'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).commonClose,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_abonos.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  tr(
                    context,
                    'Aún no has registrado abonos a capital.',
                    'You have not recorded any capital payments yet.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _abonos.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: c.border),
                  itemBuilder: (_, i) {
                    final p = _abonos[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.savings_outlined, color: c.primary),
                      title: Text(loanDate(p.fecha)),
                      subtitle: Text(
                        loanMoney(DecimalUtils.fromBps(p.abonoCapitalBps)),
                        style: TextStyle(
                          color: c.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: ValueKey('capitalEdit_${p.id}'),
                            tooltip: tr(context, 'Editar', 'Edit'),
                            icon: Icon(Icons.edit_outlined, color: c.primary),
                            onPressed: () => _edit(p),
                          ),
                          IconButton(
                            key: ValueKey('capitalDelete_${p.id}'),
                            tooltip: tr(context, 'Eliminar', 'Delete'),
                            icon: Icon(Icons.delete_outline, color: c.danger),
                            onPressed: () => _confirmDelete(p),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('capitalAdd'),
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: Text(tr(context, 'Agregar abono', 'Add payment')),
            ),
          ],
        ),
      ),
    );
  }
}
