import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import '../../data/providers.dart';
import '../../features/voice/voice_entry_sheet.dart';
import '../../features/capture/capture_providers.dart';
import 'noova_logo.dart';

/// Bottom navigation: Consumo · Presupuestos · [N Inicio] · Metas · Ajustes.
/// Center "Inicio": single tap -> Home; long press -> voice entry (if enabled).
class MainNavBar extends ConsumerWidget {
  final String location;
  const MainNavBar({super.key, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    final l10n = AppLocalizations.of(context);
    final voiceEnabled = ref.watch(voiceEntryEnabledProvider);
    final pendingCaptures = ref.watch(pendingCaptureCountProvider).maybeWhen(
        data: (v) => v, orElse: () => 0);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long,
                  label: l10n.navConsumo,
                  selected: location.startsWith('/quincenal'),
                  onTap: () => context.go('/quincenal'),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.pie_chart_outline,
                  activeIcon: Icons.pie_chart,
                  label: l10n.navPresupuestos,
                  selected: location.startsWith('/budgets'),
                  onTap: () => context.go('/budgets'),
                ),
              ),
              _CenterHome(
                selected: location.startsWith('/dashboard'),
                onTap: () => context.go('/dashboard'),
                onLongPress:
                    voiceEnabled ? () => startVoiceEntry(context, ref) : null,
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.savings_outlined,
                  activeIcon: Icons.savings,
                  label: l10n.navMetas,
                  selected: location.startsWith('/goals'),
                  onTap: () => context.go('/goals'),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: l10n.navAjustes,
                  selected: location.startsWith('/settings'),
                  badge: pendingCaptures,
                  onTap: () => context.go('/settings'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final color = selected ? c.primary : c.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? activeIcon : icon, color: color, size: 22),
                if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                          color: c.expense,
                          borderRadius: context.app.radii.brSm),
                      child: Text('$badge',
                          style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 10, color: color, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterHome extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CenterHome(
      {required this.selected, required this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: onLongPress == null ? l10n.navInicio : l10n.navInicioLongPressHint,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: InkResponse(
          onTap: onTap,
          radius: 38,
          child: SizedBox(
            width: 64,
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -8),
                child: const NoovaMarkImage(size: 52),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
