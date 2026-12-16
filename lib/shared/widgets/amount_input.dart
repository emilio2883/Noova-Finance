import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

/// Numeric amount input with decimal support.
/// Returns the raw string; caller parses with DecimalUtils.
class AmountInput extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final String? initialValue;

  const AmountInput({super.key, required this.onChanged, this.initialValue});

  @override
  State<AmountInput> createState() => _AmountInputState();
}

class _AmountInputState extends State<AmountInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      _controller.text = widget.initialValue!;
    } else {
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.commonAmount,
      textField: true,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^[\d]*[\.,]?[\d]{0,4}')),
        ],
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          prefixText: l10n.amountPrefix,
          hintText: l10n.amountHint,
          border: InputBorder.none,
        ),
        onChanged: widget.onChanged,
      ),
    );
  }
}
