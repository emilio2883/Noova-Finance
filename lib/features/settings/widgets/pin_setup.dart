import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../data/providers.dart';
import '../settings_providers.dart';
import '../../../data/services/pin_hasher.dart';
import 'package:noova_finance/theme/app_theme.dart';

/// PIN setup / change / disable dialog (US8).
/// Stores the PIN in AppSettings.pinHash (local-only MVP).
class PinSetupDialog extends ConsumerStatefulWidget {
  const PinSetupDialog({super.key});

  @override
  ConsumerState<PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends ConsumerState<PinSetupDialog> {
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    if (mounted) {
      setState(() => _hasPin = settings.pinHash?.isNotEmpty ?? false);
    }
  }

  Future<void> _disablePin() async {
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    settings.pinHash = null;
    settings.biometricEnabled = false;
    settings.pinFailedAttempts = 0;
    settings.pinLockoutUntil = null;
    await repo.update(settings);
    ref.invalidate(appSettingsProvider);
    ref.invalidate(settingsRepoProvider);
    if (mounted) Navigator.pop(context, 'disabled');
  }

  Future<void> _promptPin({required bool isChange}) async {
    final l10n = AppLocalizations.of(context);
    final first = await _askPin(
      title: isChange ? l10n.pinCurrent : l10n.pinNew,
      confirmLabel: l10n.pinContinue,
    );
    if (first == null || first.length < 4) return;

    if (isChange) {
      // Verify current PIN first (v2 credential or legacy compatibility).
      final repo = await ref.read(settingsRepoProvider.future);
      final settings = await repo.get();
      final ok = await _verifyCurrent(first, settings.pinHash);
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.pinIncorrect)),
          );
        }
        return;
      }
      final newPin = await _askPin(
        title: l10n.pinNew,
        confirmLabel: l10n.commonSave,
      );
      if (newPin != null && newPin.length >= 4) {
        await _savePin(newPin);
      }
      return;
    }

    final confirm = await _askPin(
      title: l10n.pinConfirm,
      confirmLabel: l10n.commonSave,
    );
    if (confirm == first) {
      await _savePin(first);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pinMismatch)),
      );
    }
  }

  Future<void> _savePin(String pin) async {
    final l10n = AppLocalizations.of(context);
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    settings.pinHash = await PinHasher.hash(pin);
    settings.pinFailedAttempts = 0;
    settings.pinLockoutUntil = null;
    await repo.update(settings);
    ref.invalidate(appSettingsProvider);
    ref.invalidate(settingsRepoProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pinSaved)),
      );
      Navigator.pop(context, 'saved');
    }
  }

  /// Verifies the current PIN against the stored value (v2 or legacy).
  Future<bool> _verifyCurrent(String pin, String? stored) async {
    if (stored == null || stored.isEmpty) return false;
    if (PinHasher.isLegacyPin(stored)) {
      return PinHasher.constantTimeEquals(
        utf8.encode(pin),
        utf8.encode(stored),
      );
    }
    try {
      return await PinHasher.verify(pin, stored);
    } catch (_) {
      return false;
    }
  }

  Future<String?> _askPin({
    required String title,
    required String confirmLabel,
  }) {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          decoration: InputDecoration(
            labelText: l10n.pinLabel,
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.pinTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_hasPin ? l10n.pinHasPin : l10n.pinNoPin),
          const SizedBox(height: 16),
          if (_hasPin) ...[
            FilledButton.icon(
              onPressed: () => _promptPin(isChange: true),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.pinChange),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _disablePin,
              icon: Icon(Icons.lock_open, color: context.app.colors.expense),
              label: Text(l10n.pinRemove,
                  style: TextStyle(color: context.app.colors.expense)),
            ),
          ] else
            FilledButton.icon(
              onPressed: () => _promptPin(isChange: false),
              icon: const Icon(Icons.lock_outline),
              label: Text(l10n.pinConfigure),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
