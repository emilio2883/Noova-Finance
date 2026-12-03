import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts open, *dirty* capture drafts: transaction entry forms with at least
/// one field filled in but not yet saved. A freshly opened empty modal is NOT
/// a draft (spec FR-008), so this is a counter of dirty drafts rather than a
/// simple bool. It is read synchronously on resume to decide whether to keep
/// the current screen instead of resetting to Inicio (spec FR-007/FR-013).
final activeDraftCountProvider =
    NotifierProvider<ActiveDraftCountNotifier, int>(
  ActiveDraftCountNotifier.new,
);

class ActiveDraftCountNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state = state + 1;

  void decrement() => state = state > 0 ? state - 1 : 0;

  void reset() => state = 0;
}
