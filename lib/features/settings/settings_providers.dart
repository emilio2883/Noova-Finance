import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_settings.dart';
import '../../data/providers.dart';

/// Ajustes de la aplicación como **valor cacheado** para las pantallas de
/// Ajustes. Se deriva de [settingsRepoProvider] y se invalida tras cada
/// escritura, evitando reconstruir `FutureBuilder` con futuros nuevos en cada
/// frame (anti-patrón que provoca parpadeo/estado indeterminado).
final appSettingsProvider = FutureProvider<AppSettings>((ref) async {
  final repo = await ref.watch(settingsRepoProvider.future);
  return repo.get();
});
