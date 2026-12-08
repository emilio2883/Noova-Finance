import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../data/models/condition_segment.dart';
import '../../../shared/widgets/date_picker_field.dart';
import '../../../theme/app_colors.dart';
import 'loan_widgets.dart';

class _SegEdit {
  DateTime desde;
  final TextEditingController tasa;
  final TextEditingController cuota;
  final TextEditingController seguro;
  final TextEditingController comision;
  final TextEditingController feci;

  _SegEdit({
    required this.desde,
    required this.tasa,
    required this.cuota,
    required this.seguro,
    required this.comision,
    required this.feci,
  });

  factory _SegEdit.from(ConditionSegment s) => _SegEdit(
        desde: s.fechaInicio,
        tasa: TextEditingController(text: _pct(s.tasaBps)),
        cuota: TextEditingController(
            text: DecimalUtils.fromBps(s.cuotaBps).toStringAsFixed(2)),
        seguro: TextEditingController(
            text: DecimalUtils.fromBps(s.seguroBps).toStringAsFixed(2)),
        comision: TextEditingController(
            text: DecimalUtils.fromBps(s.comisionBps).toStringAsFixed(2)),
        feci: TextEditingController(text: _pct(s.feciBps)),
      );

  static String _pct(int bps) =>
      (DecimalUtils.fromBps(bps) * Decimal.fromInt(100)).toStringAsFixed(2);

  void dispose() {
    tasa.dispose();
    cuota.dispose();
    seguro.dispose();
    comision.dispose();
    feci.dispose();
  }
}

int _parsePctBps(String s) {
  final v = DecimalUtils.tryParse(s);
  if (v == null) return 0;
  return DecimalUtils.toBps(v.shift(-2));
}

int _parseMoneyBps(String s) {
  final v = DecimalUtils.tryParse(s);
  if (v == null) return 0;
  return DecimalUtils.toBps(v);
}

/// Reusable editor for a loan's condition segments. Emits the full, sorted,
/// auto-terminated (fechaFin) list on every change through [onChanged].
class LoanConditionsEditor extends StatefulWidget {
  final int loanId;
  final List<ConditionSegment> initial;
  final ValueChanged<List<ConditionSegment>> onChanged;

  const LoanConditionsEditor({
    super.key,
    required this.loanId,
    required this.initial,
    required this.onChanged,
  });

  @override
  State<LoanConditionsEditor> createState() => _LoanConditionsEditorState();
}

class _LoanConditionsEditorState extends State<LoanConditionsEditor> {
  late List<_SegEdit> _segs;

  @override
  void initState() {
    super.initState();
    _segs = widget.initial.isEmpty
        ? [
            _SegEdit.from(
                ConditionSegment(fechaInicio: _today(), feciBps: 100))
          ]
        : widget.initial.map(_SegEdit.from).toList();
    WidgetsBinding.instance.addPostFrameCallback((_) => _emit());
  }

  static DateTime _today() =>
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  void dispose() {
    for (final s in _segs) {
      s.dispose();
    }
    super.dispose();
  }

  List<ConditionSegment> _build() {
    // Sort by start date, then assign fechaFin = day before next start.
    final sorted = [..._segs]..sort((a, b) => a.desde.compareTo(b.desde));
    final out = <ConditionSegment>[];
    for (var i = 0; i < sorted.length; i++) {
      final s = sorted[i];
      final fin = i + 1 < sorted.length
          ? sorted[i + 1].desde.subtract(const Duration(days: 1))
          : null;
      out.add(ConditionSegment(
        loanId: widget.loanId,
        fechaInicio: s.desde,
        fechaFin: fin,
        tasaBps: _parsePctBps(s.tasa.text),
        cuotaBps: _parseMoneyBps(s.cuota.text),
        seguroBps: _parseMoneyBps(s.seguro.text),
        comisionBps: _parseMoneyBps(s.comision.text),
        feciBps: _parsePctBps(s.feci.text),
      ));
    }
    return out;
  }

  void _emit() => widget.onChanged(_build());

  DateTime? _hastaFor(_SegEdit seg) {
    final others = _segs.where((s) => s.desde.isAfter(seg.desde)).toList()
      ..sort((a, b) => a.desde.compareTo(b.desde));
    if (others.isEmpty) return null;
    return others.first.desde.subtract(const Duration(days: 1));
  }

  void _add() {
    final last = _segs.isEmpty
        ? _today()
        : _segs.map((s) => s.desde).reduce((a, b) => a.isAfter(b) ? a : b);
    setState(() {
      _segs.add(_SegEdit.from(ConditionSegment(
        fechaInicio: DateTime(last.year, last.month + 1, 1),
        feciBps: 100,
      )));
    });
    _emit();
  }

  void _remove(int i) {
    if (_segs.length <= 1) return;
    setState(() => _segs.removeAt(i).dispose());
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _segs.length; i++)
          _segmentCard(context, i, c, l10n),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('loansCondAddButton'),
            onPressed: _add,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.loansAddCondition),
          ),
        ),
      ],
    );
  }

  Widget _segmentCard(
      BuildContext context, int i, AppColors c, AppLocalizations l10n) {
    final seg = _segs[i];
    final hasta = _hastaFor(seg);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.app.radii.brMd,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DatePickerField(
                  value: seg.desde,
                  onChanged: (d) {
                    setState(() => seg.desde = d);
                    _emit();
                  },
                ),
              ),
              IconButton(
                key: ValueKey('loansCondRemove_$i'),
                tooltip: l10n.loansRemoveCondition,
                icon: Icon(Icons.delete_outline, color: c.danger, size: 20),
                onPressed: _segs.length <= 1 ? null : () => _remove(i),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _numField(
                  context,
                  key: ValueKey('loansCondTasa_$i'),
                  label: l10n.loansFieldTasa,
                  controller: seg.tasa,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numField(
                  context,
                  key: ValueKey('loansCondCuota_$i'),
                  label: l10n.loansFieldCuota,
                  controller: seg.cuota,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _numField(
                  context,
                  key: ValueKey('loansCondSeguro_$i'),
                  label: l10n.loansFieldSeguro,
                  controller: seg.seguro,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numField(
                  context,
                  key: ValueKey('loansCondComision_$i'),
                  label: l10n.loansFieldComision,
                  controller: seg.comision,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _numField(
                  context,
                  key: ValueKey('loansCondFeci_$i'),
                  label: l10n.loansFieldFeci,
                  controller: seg.feci,
                ),
              ),
              const Spacer(flex: 1),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${l10n.loansFieldHasta}: '
            '${hasta == null ? l10n.loansSinLiquidacion : loanDate(hasta)}',
            style: TextStyle(fontSize: 11, color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _numField(
    BuildContext context, {
    required Key key,
    required String label,
    required TextEditingController controller,
  }) {
    return TextField(
      key: key,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: (_) => _emit(),
    );
  }
}

/// Detail-screen "Condiciones" tab: edits segments and persists on Save.
class LoanCondicionesTab extends StatefulWidget {
  final int loanId;
  final List<ConditionSegment> conds;
  final Future<void> Function(List<ConditionSegment> conds) onSave;

  const LoanCondicionesTab({
    super.key,
    required this.loanId,
    required this.conds,
    required this.onSave,
  });

  @override
  State<LoanCondicionesTab> createState() => _LoanCondicionesTabState();
}

class _LoanCondicionesTabState extends State<LoanCondicionesTab> {
  List<ConditionSegment> _latest = const [];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.loansCondicionesIntro,
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
        const SizedBox(height: 12),
        LoanConditionsEditor(
          loanId: widget.loanId,
          initial: widget.conds,
          onChanged: (l) => setState(() => _latest = l),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('loansCondSaveButton'),
          onPressed: _latest.isEmpty ? null : () => widget.onSave(_latest),
          icon: const Icon(Icons.save_outlined, size: 18),
          label: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
