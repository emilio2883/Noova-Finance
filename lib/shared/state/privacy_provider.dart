import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global privacy toggle (spec 044). When true, sensitive balances are masked
/// with dots across the app (dashboard hero, investments portfolio, …).
/// Session-scoped in-memory state (resets on app restart).
final privacyModeProvider = StateProvider<bool>((ref) => false);

/// Mask shown in place of a hidden amount.
const String kMaskedAmount = '••••••';
