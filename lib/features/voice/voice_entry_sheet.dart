import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../transaction/quick_add_modal.dart';
import 'voice_parser.dart';
import 'voice_create.dart';

/// Opens the voice capture sheet; on a successful local parse, opens the
/// existing QuickAddModal pre-filled for explicit confirmation.
Future<void> startVoiceEntry(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<VoiceResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const VoiceEntrySheet(),
  );
  if (result == null || !context.mounted) return;
  final cmd = result.command;
  if (cmd.intent == VoiceIntent.transaction) {
    final d = result.draft;
    if (d == null || d.amountBps == null) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QuickAddModal(
        initialType: d.type ?? TransactionType.expense,
        initialCategoryId: d.categoryId,
        initialAmountBps: d.amountBps,
        initialDate: d.date,
        initialDescription: d.description,
        bannerText: d.raw,
      ),
    );
  } else {
    await showVoiceCreate(context, ref, cmd);
  }
}

class VoiceEntrySheet extends ConsumerStatefulWidget {
  const VoiceEntrySheet({super.key});

  @override
  ConsumerState<VoiceEntrySheet> createState() => _VoiceEntrySheetState();
}

class _VoiceEntrySheetState extends ConsumerState<VoiceEntrySheet> {
  final SpeechToText _speech = SpeechToText();
  bool _available = false;
  bool _listening = false;
  bool _finished = false;
  String _transcript = '';
  String? _error;
  String? _localeId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final l10n = AppLocalizations.of(context);
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        setState(() => _error = l10n.voiceMicDenied);
      }
      return;
    }
    final ok = await _speech.initialize(
      onError: (e) {
        if (mounted) setState(() => _error = l10n.voiceError(e.errorMsg));
      },
      onStatus: (s) {
        if (s == 'done' && _listening) _finish();
      },
    );
    if (!ok) {
      if (mounted) {
        setState(() => _error = l10n.voiceUnavailable);
      }
      return;
    }
    try {
      final locales = await _speech.locales();
      String? chosen;
      for (final id in ['es_PA', 'es_ES', 'es_MX']) {
        if (locales.any((l) => l.localeId == id)) {
          chosen = id;
          break;
        }
      }
      chosen ??= locales
          .where((l) => l.localeId.startsWith('es'))
          .map((l) => l.localeId)
          .firstOrNull;
      if (chosen != null && chosen.isEmpty) chosen = null;
      if (mounted) {
        setState(() {
          _available = true;
          _localeId = chosen;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _available = true);
    }
  }

  Future<void> _start() async {
    if (!_available) return;
    setState(() {
      _error = null;
      _transcript = '';
      _finished = false;
      _listening = true;
    });
    await _speech.listen(
      onResult: (r) {
        if (mounted) setState(() => _transcript = r.recognizedWords);
        if (r.finalResult) _finish();
      },
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        partialResults: true,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _stop() async {
    await _speech.stop();
    await _finish();
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    if (mounted) setState(() => _listening = false);
    final text = _transcript.trim();
    if (text.isEmpty) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).voiceNothingHeard);
        _finished = false;
      }
      return;
    }
    final repo = await ref.read(categoryRepoProvider.future);
    final cats = await repo.getAll();
    final draft = parseVoice(text, cats);
    final command = parseVoiceCommand(text, cats);
    final isTx = command?.intent == VoiceIntent.transaction;
    if (command == null ||
        (isTx && (draft == null || draft.amountBps == null))) {
      if (mounted) {
        setState(() {
          _error = AppLocalizations.of(context).voiceAmountNotUnderstood;
          _finished = false;
        });
      }
      return;
    }
    if (mounted) Navigator.pop(context, VoiceResult(command, draft));
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.all(app.spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.voiceTitle,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: app.spacing.sm),
          Text(l10n.voiceHint,
              style: TextStyle(fontSize: 12, color: app.colors.textSecondary)),
          SizedBox(height: app.spacing.lg),
          Center(
            child: GestureDetector(
              onTap: _listening ? _stop : (_available ? _start : null),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _listening ? app.colors.expense : app.colors.primary,
                ),
                child: Icon(_listening ? Icons.stop : Icons.mic,
                    color: app.colors.textOnPrimary, size: 44),
              ),
            ),
          ),
          SizedBox(height: app.spacing.md),
          if (_listening)
            Text(l10n.voiceListening,
                textAlign: TextAlign.center,
                style: TextStyle(color: app.colors.expense, fontSize: 13)),
          if (_transcript.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: app.spacing.sm),
              child: Text('“$_transcript”',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14)),
            ),
          if (_error != null)
            Padding(
              padding: EdgeInsets.only(top: app.spacing.sm),
              child: Text(_error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: app.colors.expense, fontSize: 12)),
            ),
          if (_listening)
            TextButton(onPressed: _stop, child: Text(l10n.voiceStop)),
          TextButton(
            onPressed: () async {
              await _speech.cancel();
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }
}
