import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'app_locale.dart';

/// App-wide language mode, persisted in AppSettings.localeMode
/// ('es' | 'en' | 'system'). Mirror of [ThemeModeNotifier]: a persisted
/// preference + a StateNotifier that rebuilds the root MaterialApp.
///
/// The initial state is [AppLocaleMode.es] (default Español, never Auto) so a
/// fresh install never flashes English even when the system is in English.
class LocaleModeNotifier extends StateNotifier<AppLocaleMode> {
  final Ref _ref;
  late final Future<void> initialized;
  LocaleModeNotifier(this._ref) : super(AppLocaleMode.es) {
    initialized = _load();
  }

  Future<void> _load() async {
    try {
      final repo = await _ref.read(settingsRepoProvider.future);
      final s = await repo.get();
      state = AppLocaleMode.fromStorage(s.localeMode);
    } catch (_) {}
  }

  Future<void> setMode(AppLocaleMode mode) async {
    state = mode;
    try {
      final repo = await _ref.read(settingsRepoProvider.future);
      final s = await repo.get();
      s.localeMode = mode.toStorage();
      await repo.update(s);
    } catch (_) {}
  }
}

final localeModeProvider =
    StateNotifierProvider<LocaleModeNotifier, AppLocaleMode>((ref) {
  return LocaleModeNotifier(ref);
});
