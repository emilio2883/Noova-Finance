import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

import '../../core/utils/i18n_lite.dart';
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
    final pendingCaptures = ref
        .watch(pendingCaptureCountProvider)
        .maybeWhen(data: (v) => v, orElse: () => 0);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.divider)),
        ),
        child: SafeArea(
          top: false,
          minimum: EdgeInsets.only(
            bottom: MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: SizedBox(
            height: 72,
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
                    icon: Icons.school_outlined,
                    activeIcon: Icons.school,
                    label: l10n.navNivel101,
                    selected: _inHub(location, _basicRoutes),
                    onTap: () => _openHub(
                      context,
                      title: l10n.navNivel101,
                      items: [
                        _HubItem(
                          Icons.pie_chart_outline,
                          l10n.navPresupuestos,
                          '/budgets',
                        ),
                        _HubItem(
                          Icons.savings_outlined,
                          l10n.navMetas,
                          '/goals',
                        ),
                        _HubItem(
                          Icons.subscriptions_outlined,
                          tr(context, 'Suscripciones', 'Subscriptions'),
                          '/subscriptions',
                        ),
                      ],
                    ),
                  ),
                ),
                _CenterHome(
                  selected: location.startsWith('/dashboard'),
                  onTap: () => context.go('/dashboard'),
                  onLongPress: voiceEnabled
                      ? () => startVoiceEntry(context, ref)
                      : null,
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.diamond_outlined,
                    activeIcon: Icons.diamond,
                    label: l10n.navNivelPro,
                    selected: _inHub(location, _proRoutes),
                    onTap: () => _openHub(
                      context,
                      title: l10n.navNivelPro,
                      items: [
                        _HubItem(
                          Icons.account_balance_outlined,
                          tr(context, 'Préstamos y Deudas', 'Loans & Debts'),
                          '/loans',
                        ),
                        _HubItem(
                          Icons.beach_access_outlined,
                          tr(context, 'Mi Retiro', 'My Retirement'),
                          '/retirement',
                        ),
                        _HubItem(
                          Icons.trending_up,
                          tr(
                            context,
                            'Inversiones y Portafolio',
                            'Investments & Portfolio',
                          ),
                          '/investments',
                        ),
                      ],
                    ),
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
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: c.expense,
                        borderRadius: context.app.radii.brSm,
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFFF2F6FA),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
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

  const _CenterHome({
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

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

// --- Level hubs (Nivel 101 / Nivel Pro) -------------------------------------

/// Routes grouped under each level hub, used to highlight the active hub tab.
const List<String> _basicRoutes = ['/budgets', '/goals', '/subscriptions'];
const List<String> _proRoutes = ['/investments', '/retirement', '/loans'];

bool _inHub(String location, List<String> routes) =>
    routes.any((r) => location.startsWith(r));

class _HubItem {
  final IconData icon;
  final String label;
  final String route;
  const _HubItem(this.icon, this.label, this.route);
}

/// Opens a bottom-sheet menu of features for the tapped level hub.
void _openHub(
  BuildContext context, {
  required String title,
  required List<_HubItem> items,
}) {
  final c = context.app.colors;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
            ),
          ),
          for (final it in items)
            ListTile(
              leading: Icon(it.icon, color: c.primary),
              title: Text(it.label, style: TextStyle(color: c.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                context.go(it.route);
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
