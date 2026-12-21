/// Lightweight session-level flags cached at startup so the synchronous
/// GoRouter redirect can read them without awaiting settings.
class AppFlags {
  AppFlags._();
  // Default true so widget tests (which don't run main) skip onboarding;
  // main() overwrites this from persisted settings.
  static bool onboardingDone = true;

  /// Investments feature flag (cached for the synchronous router redirect).
  static bool investmentsEnabled = false;

  /// Voice entry feature flag.
  static bool voiceEntryEnabled = false;

  /// Loans/Debts feature flag (show on Home).
  static bool loansEnabled = false;

  /// Mi Retiro feature flag (show on Home + allow /retirement).
  static bool retirementEnabled = false;

  /// Branded launch intro (spec 039). Off by default so widget tests (which
  /// build NoovaApp directly) skip the animation; main() enables it for the
  /// real app.
  static bool showSplash = false;
}
