import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'app_locale.dart';

/// App-wide language mode, persisted in AppSettings.localeMode
/// ('es' | 'en' | 'system'). Mirror of [ThemeModeNotifier]: a persisted
/// preference + a StateNotifier that rebuilds the root MaterialApp.
///
/// The initial state is [AppLocaleMode.system] so a fresh install follows the
/// device language (with Spanish fallback); an explicit saved choice overrides
/// it after settings load.
class LocaleModeNotifier extends StateNotifier<AppLocaleMode> {
  final Ref _ref;
  late final Future<void> initialized;
  LocaleModeNotifier(this._ref) : super(AppLocaleMode.system) {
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
