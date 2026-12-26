import 'package:flutter/material.dart';

import 'package:noova_finance/data/services/capture_sources.dart';
import 'package:noova_finance/data/services/notification_capture_service.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../data/models/category.dart';
import '../../../data/models/pending_capture.dart';
import '../../../data/models/transaction.dart';
import '../../../shared/widgets/category_selector.dart';
import '../../../core/utils/i18n_lite.dart';

typedef ApproveCapture = Future<void> Function(
  PendingCapture item, {
  required int amountBps,
  required int categoryId,
  String? description,
});

class PendingCaptureTile extends StatefulWidget {
  final PendingCapture item;
  final List<Category> categories;
  final ApproveCapture onApprove;
  final Future<void> Function(PendingCapture) onDiscard;

  const PendingCaptureTile({
    super.key,
    required this.item,
    required this.categories,
    required this.onApprove,
    required this.onDiscard,
  });

  @override
  State<PendingCaptureTile> createState() => _PendingCaptureTileState();
}

class _PendingCaptureTileState extends State<PendingCaptureTile> {
  late final TextEditingController _amount;
  late final TextEditingController _desc;
  int? _categoryId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.item.amountBps == null
          ? ''
          : DecimalUtils.fromBps(widget.item.amountBps!).toStringAsFixed(2),
    );
    _desc = TextEditingController(text: widget.item.merchant ?? '');
    _categoryId = widget.item.suggestedCategoryId;
  }

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final srcLabel = widget.item.packageName.isEmpty
        ? tr(context, 'Notificación', 'Notification')
        : sourceLabelFor(widget.item.packageName);
    final type = NotificationCaptureService.parseType(
      widget.item.rawTitle,
      widget.item.rawText,
    );
    final isIncome = type == TransactionType.income;
    final lowConfidence =
        widget.item.confidence < 0.4 || widget.item.amountBps == null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: c.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.item.cardLast4 == null
                        ? srcLabel
                        : '$srcLabel · ••${widget.item.cardLast4}',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: (isIncome ? c.income : c.expense).withValues(
                      alpha: 0.18,
                    ),
                    borderRadius: context.app.radii.brXs,
                  ),
                  child: Text(
                    isIncome ? 'Ingreso' : 'Gasto',
                    style: TextStyle(
                      fontSize: 10,
                      color: isIncome ? c.income : c.expense,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (lowConfidence)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.warning.withValues(alpha: 0.2),
                      borderRadius: context.app.radii.brXs,
                    ),
                    child: const Text(
                      'Revisar',
                      style: TextStyle(fontSize: 10, color: Color(0xFF071C2C)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: ValueKey('captureDesc_${widget.item.id}'),
                    controller: _desc,
                    decoration: InputDecoration(
                      labelText: tr(
                        context,
                        'Comercio / descripción',
                        'Merchant / description',
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 110,
                  child: TextField(
                    key: ValueKey('captureAmount_${widget.item.id}'),
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: tr(context, 'Monto', 'Amount'),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CategorySelector(
              key: ValueKey('captureCategory_${widget.item.id}'),
              type: type,
              selectedId: _categoryId,
              autoSelectFirst: false,
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.item.capturedAt.day}/${widget.item.capturedAt.month}/${widget.item.capturedAt.year}'
              ' · confianza ${(widget.item.confidence * 100).round()}%',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => widget.onDiscard(widget.item),
                    child: const Text('Descartar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    key: ValueKey('captureApprove_${widget.item.id}'),
                    onPressed: _busy
                        ? null
                        : () async {
                            final amt = DecimalUtils.tryParse(
                              _amount.text.trim(),
                            );
                            if (amt == null || _categoryId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr(
                                      context,
                                      'Completa monto y categoría para aprobar',
                                      'Complete amount and category to approve',
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }
                            setState(() => _busy = true);
                            await widget.onApprove(
                              widget.item,
                              amountBps: DecimalUtils.toBps(amt),
                              categoryId: _categoryId!,
                              description: _desc.text,
                            );
                          },
                    child: const Text('Aprobar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
