import 'package:flutter/material.dart';

import 'package:noova_finance/theme/app_theme.dart';

/// Non-actionable visual label used to group items inside a settings screen.
/// Carries no tap target, so it never adds navigation depth (FR-006).
class SettingsSectionLabel extends StatelessWidget {
  final String title;
  const SettingsSectionLabel(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          color: context.app.colors.textSecondary,
          fontSize: 12,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

/// Card + ListTile row used both for the hub group rows (with
/// `settings_group_*` keys) and for navigation/action items inside a group
/// (`settings_item_*` keys). [enabled] mirrors the previous behaviour of
/// conditional destinations (e.g. Inversiones), disabling tap when off.
class SettingsItemTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;
  final bool enabled;

  const SettingsItemTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(
          icon,
          color: enabled
              ? (color ?? app.colors.primary)
              : app.colors.textSecondary,
        ),
        title: Text(
          title,
          style: TextStyle(color: enabled ? color : app.colors.textSecondary),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, size: 18),
        enabled: enabled,
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
