import 'package:isar_community/isar.dart';

part 'app_settings.g.dart';

/// App configuration singleton (id = 0).
@collection
class AppSettings {
  Id id = 0;

  /// PIN credential (v2). Stores the hardened, versioned credential
  /// `pbkdf2-sha256$v1$…` — never the clear PIN. Pre-011 builds stored the raw
  /// 4–6 digit PIN here; the PIN security migration upgrades it in place.
  String? pinHash;

  /// Consecutive failed PIN attempts (persisted lockout state, FR-011).
  /// Nullable/additive so Isar migrates the schema without friction; read `?? 0`.
  int? pinFailedAttempts;

  /// Absolute wall-clock time until which PIN entry is locked out (FR-011/013).
  DateTime? pinLockoutUntil;

  bool biometricEnabled;

  bool reminderEnabled;

  /// 0-23
  int reminderHour;

  /// 0-59
  int reminderMinute;

  String defaultCurrency;

  /// 'dark' | 'light'
  String themeMode;

  /// Modo de idioma persistido: 'es' | 'en' | 'system'. Default 'es' (Español).
  /// Auto (seguir el sistema) solo si el usuario lo elige explícitamente.
  String localeMode;

  /// True once the user explicitly picks a theme via the switch. When false
  /// the app follows the brand default (light), ignoring a stale stored value.
  bool themeChoiceMade;

  /// Optional display name for the profile greeting.
  String? userName;

  /// Has historical Excel data been imported
  bool isImported;

  /// True once the first-run onboarding has been completed/skipped.
  bool onboardingDone;

  /// Feature flag: show Investments on Home and allow /investments.
  bool investmentsEnabled;

  /// Remind to update fund unit values monthly.
  bool navReminderEnabled;

  /// Opt-in: enable on-device voice transaction entry.
  bool voiceEntryEnabled;

  /// Feature flag: show Loans/Debts on Home and allow the section.
  bool loansEnabled;

  /// Feature flag: show Mi Retiro on Home and allow /retirement.
  bool retirementEnabled;

  /// Whether the demo/sample dataset is currently loaded (drives the switch).
  bool sampleDataLoaded;

  /// Opt-in: capture expenses from Google Wallet notifications (Android).
  bool walletCaptureEnabled;

  /// Opt-in: mirror each loan payment as an expense transaction in Consumo.
  /// Nullable/additive so Isar migrates the schema without friction.
  bool? loanPaymentsToConsumo;

  DateTime? lastExportDate;

  /// When the last local backup (.noova) was created.
  DateTime? lastBackupDate;

  /// Optional local file path of the profile photo.
  String? avatarPath;

  /// Draggable floating app button position as fractions of screen (0..1).
  double fabFracX;
  double fabFracY;

  /// Applied data-schema version (governs app-level migrations such as lots).
  /// 0 = pre-lots; 1 = lots migration applied. Additive field (default 0).
  int dbSchemaVersion = 0;

  AppSettings({
    this.pinHash,
    this.pinFailedAttempts,
    this.pinLockoutUntil,
    this.biometricEnabled = false,
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.defaultCurrency = 'USD',
    this.themeMode = 'light',
    this.themeChoiceMade = false,
    this.localeMode = 'system',
    this.userName,
    this.isImported = false,
    this.onboardingDone = false,
    this.investmentsEnabled = false,
    this.navReminderEnabled = true,
    this.voiceEntryEnabled = false,
    this.loansEnabled = false,
    this.retirementEnabled = false,
    this.sampleDataLoaded = false,
    this.walletCaptureEnabled = false,
    this.loanPaymentsToConsumo,
    this.lastExportDate,
    this.lastBackupDate,
    this.avatarPath,
    this.fabFracX = 0.85,
    this.fabFracY = 0.78,
    this.dbSchemaVersion = 0,
  });
}
