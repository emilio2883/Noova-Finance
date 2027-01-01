import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../data/providers.dart';

/// Right-side header: "Hola, {name}!" + avatar (photo or initial).
/// Tap avatar to edit name and optional profile photo.
class ProfileGreeting extends ConsumerWidget {
  const ProfileGreeting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(settingsRepoProvider);
    return settingsAsync.maybeWhen(
      data: (repo) => FutureBuilder(
        future: repo.get(),
        builder: (context, snap) {
          final user = snap.data?.userName;
          final avatar = snap.data?.avatarPath;
          final trimmed = (user ?? '').trim();
          final hasName = trimmed.isNotEmpty;
          final display = hasName ? trimmed : l10n.profileYou;
          final initial = hasName ? trimmed.substring(0, 1).toUpperCase() : 'U';
          final hasPhoto =
              avatar != null && avatar.isNotEmpty && File(avatar).existsSync();
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  l10n.profileGreeting(display),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.onHero,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: l10n.profileTitle,
                child: GestureDetector(
                  onTap: () => _editProfile(context, ref),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: c.primary,
                    backgroundImage: hasPhoto ? FileImage(File(avatar)) : null,
                    child: hasPhoto
                        ? null
                        : Text(
                            initial,
                            style: TextStyle(
                              color: c.textOnPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final repo = await ref.read(settingsRepoProvider.future);
    final s = await repo.get();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: s.userName ?? '');
    String? pickedPath = s.avatarPath;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(l10n.profileTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: l10n.profileNamePrompt,
                textField: true,
                child: TextField(
                  controller: ctrl,
                  decoration: InputDecoration(
                    labelText: l10n.profileNamePrompt,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      final res = await FilePicker.pickFiles(
                        type: FileType.image,
                      );
                      final p = res.isNotEmpty ? res.single.path : null;
                      if (p != null) setSt(() => pickedPath = p);
                    },
                    icon: const Icon(Icons.photo),
                    label: Text(l10n.profileChangePhoto),
                  ),
                  if (pickedPath != null && pickedPath!.isNotEmpty)
                    TextButton(
                      onPressed: () => setSt(() => pickedPath = null),
                      child: Text(l10n.commonRemove),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      final v = ctrl.text.trim();
      s.userName = v.isEmpty ? null : v;
      s.avatarPath = (pickedPath == null || pickedPath!.isEmpty)
          ? null
          : pickedPath;
      await repo.update(s);
      ref.invalidate(settingsRepoProvider);
    }
  }
}
