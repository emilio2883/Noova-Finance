// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Noova Finance';

  @override
  String get navConsumo => 'Spending';

  @override
  String get navPresupuestos => 'Budgets';

  @override
  String get navInicio => 'Home';

  @override
  String get navInicioLongPressHint => 'Home (hold for voice)';

  @override
  String get navMetas => 'Goals';

  @override
  String get navNivel101 => 'Level 101';

  @override
  String get navNivelPro => 'Level Pro';

  @override
  String get navAjustes => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGroupGeneral => 'General';

  @override
  String get settingsGroupGeneralSub => 'Management, search, security & voice';

  @override
  String get settingsGroupApariencia => 'Appearance';

  @override
  String get settingsGroupAparienciaSub => 'App theme';

  @override
  String get settingsGroupInversiones => 'Investments/Portfolio';

  @override
  String get settingsGroupInversionesSub => 'Portfolio & installment reminders';

  @override
  String get settingsGroupDatos => 'Data & backups';

  @override
  String get settingsGroupDatosSub => 'Import, export, back up & restore';

  @override
  String get settingsGroupIdioma => 'Language';

  @override
  String get settingsGroupIdiomaSub => 'App language';

  @override
  String get settingsGroupAcerca => 'About';

  @override
  String get settingsGroupAcercaSub => 'Info & version';

  @override
  String get langTitle => 'Language';

  @override
  String get langDescription => 'Choose the app language.';

  @override
  String get langModeSystem => 'Auto (follow system)';

  @override
  String get langModeSpanish => 'Español';

  @override
  String get langModeEnglish => 'English';

  @override
  String get langHelper =>
      'With \"Auto\" the app follows the system language; if it isn\'t Spanish or English, it uses Spanish.';

  @override
  String get dashViewAnalysisTooltip => 'View analysis';

  @override
  String get dashLoadError => 'We couldn\'t load your dashboard.';

  @override
  String get dashSectionComparativas => 'COMPARISONS';

  @override
  String get dashSectionInsights => 'INSIGHTS';

  @override
  String get dashSectionUpcoming => 'UPCOMING PAYMENTS (30 DAYS)';

  @override
  String get dashGlobalBudget => 'Global budget';

  @override
  String dashGlobalBudgetUsed(int pct) {
    return '$pct% of budget used';
  }

  @override
  String dashBudgetAlert(String name, int percent, int threshold) {
    return '$name: $percent% (limit $threshold%)';
  }

  @override
  String get dashGoalsTitle => 'Savings goals';

  @override
  String dashGoalsCount(int count) {
    return '$count goals';
  }

  @override
  String dashGoalsOf(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String dashGoalExceeded(String name, int pct) {
    return '$name: goal exceeded ($pct%)';
  }

  @override
  String dashGoalReached(String name) {
    return '$name: goal reached (100%)';
  }

  @override
  String dashGoalAlmost(String name, int pct) {
    return '$name: $pct% (almost!)';
  }

  @override
  String dashGoalProgress(String name, int pct) {
    return '$name: $pct%';
  }

  @override
  String get dashInvestments => 'Investments';

  @override
  String dashInvestmentValue(String value) {
    return 'Value $value';
  }

  @override
  String dashInvestmentToday(String value) {
    return 'Today $value';
  }

  @override
  String get dashNetWorth => 'Net worth';

  @override
  String dashCashInvestments(String cash, String inv) {
    return 'Cash $cash · Investments $inv';
  }

  @override
  String get dashDebt => 'Debt';

  @override
  String get dashDebtSubtitle => 'Outstanding balance of active loans';

  @override
  String get saldoDisponible => 'AVAILABLE TO SPEND';

  @override
  String saldoTotal(String value) {
    return 'Total balance: $value';
  }

  @override
  String saldoPending(String value) {
    return 'Committed this fortnight: $value';
  }

  @override
  String get utilidadIngresos => 'Income';

  @override
  String get utilidadGastos => 'Expenses';

  @override
  String get utilidadUtilidad => 'Profit';

  @override
  String utilidadAhorro(String value) {
    return 'Includes savings in goals: $value';
  }

  @override
  String quickAddBanner(String text) {
    return 'You said: \"$text\"';
  }

  @override
  String get quickAddExpense => 'Expense';

  @override
  String get quickAddIncome => 'Income';

  @override
  String get quickAddDescLabel => 'Description (optional)';

  @override
  String get quickAddDescHint => 'e.g. Grocery, pharmacy…';

  @override
  String get quickAddRecurring => 'Recurring (monthly)';

  @override
  String get quickAddRecurringSub =>
      'It will be generated automatically each month';

  @override
  String get quickAddSaveAndAnother => 'Save & another';

  @override
  String get quickAddSaveAndAnotherSub =>
      'Keep the window open to keep registering';

  @override
  String get quickAddSave => 'Save';

  @override
  String get quickAddSavedNext => 'Saved. Register the next one.';

  @override
  String get amountHint => '0.00';

  @override
  String get amountPrefix => '\$ ';

  @override
  String get categoryHint => 'Categories';

  @override
  String get categoryEmpty => 'No categories';

  @override
  String categoryError(String e) {
    return 'Error: $e';
  }

  @override
  String get dateLabel => 'Date';

  @override
  String get invLotSectionTitle => 'Lots';

  @override
  String get invLotAdd => 'Add lot';

  @override
  String get invLotEdit => 'Edit lot';

  @override
  String get invLotDelete => 'Delete lot';

  @override
  String get invLotEmpty => 'No lots yet. Add your first purchase.';

  @override
  String get invLotDeleteConfirmTitle => 'Delete lot';

  @override
  String get invLotDeleteConfirmBody =>
      'Delete this lot? The weighted average cost will be recalculated.';

  @override
  String get invLotAdded => 'Lot added';

  @override
  String get invLotUpdated => 'Lot updated';

  @override
  String get invLotDeleted => 'Lot deleted';

  @override
  String get invLotSaveError => 'Couldn\'t save the lot.';

  @override
  String get invLotDate => 'Date';

  @override
  String get invLotChangeDate => 'Change';

  @override
  String get invLotQuantity => 'Quantity';

  @override
  String get invLotPricePerShare => 'Price per share';

  @override
  String get invLotCommissionOptional => 'Commission (optional)';

  @override
  String get invLotSave => 'Save';

  @override
  String get invLotCancel => 'Cancel';

  @override
  String get invLotErrorQuantity => 'Quantity must be greater than 0.';

  @override
  String get invLotErrorPrice => 'Price cannot be negative.';

  @override
  String get invLotErrorCommission => 'Commission cannot be negative.';

  @override
  String get invLotSummaryTitle => 'Weighted average cost';

  @override
  String get invLotSummaryTotalCost => 'Total cost';

  @override
  String get invLotSummaryShares => 'Shares';

  @override
  String get invLotSummaryAvgPrice => 'Average price';

  @override
  String get invLotManage => 'Manage lots';

  @override
  String invLotCount(int count) {
    return '$count lots';
  }

  @override
  String get lockBiometricUnlock => 'Unlock with biometrics';

  @override
  String get lockBiometricReason => 'Unlock Noova Finance';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonChange => 'Change';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonBack => 'Back';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonName => 'Name';

  @override
  String get commonAmount => 'Amount';

  @override
  String get commonType => 'Type';

  @override
  String get commonCategory => 'Category';

  @override
  String get commonSubcategory => 'Subcategory';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonMonthly => 'Monthly';

  @override
  String get commonBiweekly => 'Biweekly';

  @override
  String get commonExpense => 'Expense';

  @override
  String get commonIncome => 'Income';

  @override
  String get commonActive => 'Active';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonAll => 'All';

  @override
  String appErrorGeneric(String e) {
    return 'Error: $e';
  }

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsAboutItemTitle => 'About Noova Finance';

  @override
  String get settingsAboutVersion => 'Version 2.1.0 · 100% offline, local data';

  @override
  String get settingsAboutBody =>
      '100% offline personal finance. Your data never leaves the device.';

  @override
  String get settingsPrivacyTitle => 'Privacy policy';

  @override
  String get settingsPrivacySub => 'How we handle your data';

  @override
  String get settingsPrivacyOpen => 'Open full policy';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsAppearanceDarkMode => 'Dark mode';

  @override
  String get settingsAppearanceDarkModeSub => 'Turn off for light mode';

  @override
  String get settingsInvestmentsTitle => 'Investments & Portfolio';

  @override
  String get settingsInvestmentsShow => 'Show Investments & Portfolio on Home';

  @override
  String get settingsInvestmentsShowSub => 'Portfolio and net worth cards';

  @override
  String get settingsInvestmentsNavReminder =>
      'Remind me to update installment values';

  @override
  String get settingsInvestmentsNavReminderSub =>
      'Monthly reminder for funds (NAV)';

  @override
  String get settingsInvestmentsPortfolio => 'Open Investments & Portfolio';

  @override
  String get settingsInvestmentsPortfolioSub => 'Portfolio, value and return';

  @override
  String get lockEnterPin => 'Enter your PIN';

  @override
  String lockWaitSeconds(int seconds) {
    return 'Wait $seconds s';
  }

  @override
  String get lockVerifying => 'Verifying…';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Too many attempts. Try again in $seconds s';
  }

  @override
  String get settingsDataPinReconfigureAfterRestore =>
      'Reconfigure your PIN after restoring';

  @override
  String get settingsDataTitle => 'Data and backups';

  @override
  String get settingsDataSectionImportExport => 'Import/Export';

  @override
  String get settingsDataImportExcel => 'Import Excel';

  @override
  String get settingsDataImportExcelSub =>
      'Load your Financial Statement Excel file';

  @override
  String get settingsDataExportExcel => 'Export to Excel';

  @override
  String get settingsDataExportExcelSub =>
      'Save .xlsx to the device and open with Excel';

  @override
  String get settingsDataExportCsv => 'Export CSV';

  @override
  String get settingsDataExportCsvSub =>
      'Transactions in .csv (opens in Excel)';

  @override
  String get settingsDataExportPdf => 'Export PDF (report)';

  @override
  String get settingsDataExportPdfSub => 'Monthly summary report by category';

  @override
  String get settingsDataSectionBackup => 'Backup';

  @override
  String get settingsDataBackupTitle => 'Back up data';

  @override
  String get settingsDataBackupSub => 'Local backup (.noova)';

  @override
  String get settingsDataRestoreTitle => 'Restore data';

  @override
  String get settingsDataRestoreSub => 'Recover from a .noova backup';

  @override
  String get settingsDataSectionDanger => 'Danger zone';

  @override
  String get settingsDataResetTitle => 'Delete all data';

  @override
  String get settingsDataResetSub =>
      'Reset the app to zero: data, categories, goals and name';

  @override
  String get settingsDataExportReadyTitle => 'Export ready';

  @override
  String settingsDataFileSaved(String path) {
    return 'File saved at:\n$path';
  }

  @override
  String get settingsDataOpenButton => 'Open';

  @override
  String get settingsDataShareButton => 'Share';

  @override
  String get settingsDataShareBackupText => 'Noova Finance backup';

  @override
  String settingsDataErrorExport(String e) {
    return 'Error exporting: $e';
  }

  @override
  String get settingsDataResetBody =>
      'ALL data will be deleted: transactions, categories and subcategories, budgets, goals and contributions, recurring items, subscriptions and import history. Your name and profile will also be reset, and onboarding will restart. The app will be like new. This action cannot be undone.';

  @override
  String get settingsDataResetConfirm => 'Delete everything';

  @override
  String get settingsDataResetDone => 'App reset: all data has been deleted';

  @override
  String get settingsDataPickRangeHelp =>
      'Choose the range of months to export';

  @override
  String settingsDataCsvGenerated(String name) {
    return 'CSV generated: $name';
  }

  @override
  String settingsDataErrorExportCsv(String e) {
    return 'Error exporting CSV: $e';
  }

  @override
  String settingsDataPdfGenerated(String name) {
    return 'PDF generated: $name';
  }

  @override
  String settingsDataErrorExportPdf(String e) {
    return 'Error exporting PDF: $e';
  }

  @override
  String settingsDataBackupCreated(String name) {
    return 'Backup created: $name';
  }

  @override
  String settingsDataErrorBackup(String e) {
    return 'Error backing up: $e';
  }

  @override
  String get settingsDataRestoreBody =>
      'This will replace ALL current data with the backup contents. Continue?';

  @override
  String get settingsDataRestoreConfirm => 'Restore';

  @override
  String get settingsDataReadFileError => 'Could not read the selected file';

  @override
  String get settingsDataRestoreDone => 'Data restored';

  @override
  String settingsDataErrorRestore(String e) {
    return 'Error restoring: $e';
  }

  @override
  String get settingsDataNoBackups => 'No backups yet';

  @override
  String get settingsDataLastBackupToday => 'Last backup: today';

  @override
  String settingsDataLastBackupDays(int days) {
    return 'Last backup: $days day(s) ago';
  }

  @override
  String get settingsDataSectionTests => 'TESTS';

  @override
  String get settingsDataSampleLoadTitle => 'Load sample data';

  @override
  String get settingsDataSampleLoadSub =>
      'Fill the app with test data (for testers)';

  @override
  String get settingsDataSampleClearTitle => 'Delete sample data';

  @override
  String get settingsDataSampleClearSub =>
      'Remove test data without redoing onboarding';

  @override
  String get settingsDataPrivacyNote =>
      'Your data is stored only on your device and is never sent to any server.';

  @override
  String get settingsDataSampleLoadConfirmBody =>
      'Categories, transactions, budgets, goals, subscriptions and sample investments will be added. Use this on a test install. Continue?';

  @override
  String get settingsDataSampleLoadButton => 'Load';

  @override
  String get settingsDataSampleClearConfirmBody =>
      'ALL test data will be deleted (transactions, categories, budgets, goals, subscriptions and investments). Your profile, PIN and preferences are kept and you will NOT have to redo onboarding. Continue?';

  @override
  String get settingsDataSampleClearButton => 'Delete samples';

  @override
  String get settingsDataSampleLoaded => 'Sample data loaded ✓';

  @override
  String get settingsDataSampleAlready =>
      'Sample data already exists; nothing was duplicated.';

  @override
  String settingsDataSampleErrorLoad(String e) {
    return 'Error loading samples: $e';
  }

  @override
  String get settingsDataSampleCleared => 'Sample data deleted ✓';

  @override
  String settingsDataSampleErrorClear(String e) {
    return 'Error deleting samples: $e';
  }

  @override
  String get settingsGeneralTitle => 'General';

  @override
  String get settingsGeneralSectionManagement => 'Management';

  @override
  String get settingsGeneralCategories => 'Categories';

  @override
  String get settingsGeneralCategoriesSub => 'Main and subcategories';

  @override
  String get settingsGeneralBudgets => 'Budgets';

  @override
  String get settingsGeneralBudgetsSub => 'Limits per subcategory';

  @override
  String get settingsGeneralRecurring => 'Recurring';

  @override
  String get settingsGeneralRecurringSub =>
      'Automatic movements and upcoming payments';

  @override
  String get settingsGeneralSubscriptions => 'Subscriptions';

  @override
  String get settingsGeneralSubscriptionsSub =>
      'Monthly/yearly total and billing reminders';

  @override
  String get settingsGeneralSectionSearch => 'Search';

  @override
  String get settingsGeneralSearch => 'Search transactions';

  @override
  String get settingsGeneralSearchSub =>
      'Filters by text, category, date and amount';

  @override
  String get settingsGeneralSectionVoice => 'Voice';

  @override
  String get settingsGeneralSecurity => 'Security';

  @override
  String get settingsGeneralPinSub => 'Access PIN';

  @override
  String get settingsGeneralVoiceTitle => 'Voice entry';

  @override
  String get settingsGeneralVoiceSub => 'Dictate a transaction and confirm it';

  @override
  String get settingsGeneralVoiceTest => 'Test voice entry';

  @override
  String get settingsBiometricTitle => 'Unlock with biometrics';

  @override
  String get settingsBiometricSub => 'Fingerprint or face to unlock';

  @override
  String get settingsBiometricNeedsPin => 'Set up a PIN first';

  @override
  String get settingsBiometricUnsupported =>
      'This device doesn\'t support biometrics';

  @override
  String get settingsBiometricNotEnrolled =>
      'Add a fingerprint or face in system settings';

  @override
  String get settingsBiometricActivateReason =>
      'Confirm your identity to enable biometrics';

  @override
  String get settingsBiometricEnableFailed => 'Couldn\'t enable biometrics';

  @override
  String get pinCurrent => 'Current PIN';

  @override
  String get pinNew => 'New PIN';

  @override
  String get pinContinue => 'Continue';

  @override
  String get pinIncorrect => 'Incorrect PIN';

  @override
  String get pinConfirm => 'Confirm PIN';

  @override
  String get pinMismatch => 'PINs do not match';

  @override
  String get pinSaved => 'PIN saved';

  @override
  String get pinLabel => 'PIN (4-6 digits)';

  @override
  String get pinTitle => 'Security';

  @override
  String get pinHasPin => 'You have a PIN set up.';

  @override
  String get pinNoPin => 'Set up a PIN to lock the app.';

  @override
  String get pinChange => 'Change PIN';

  @override
  String get pinRemove => 'Remove PIN';

  @override
  String get pinConfigure => 'Set up PIN';

  @override
  String get onboardWelcomeTitle => 'Welcome to Noova Finance';

  @override
  String get onboardWelcomeBody =>
      'Manage your personal finances, 100% offline. Record expenses in seconds and understand your money by biweek, month and year.';

  @override
  String get onboardStart => 'Get started';

  @override
  String get onboardHowToStartTitle => 'How do you want to start?';

  @override
  String get onboardHowToStartBody =>
      'You can import your finance Excel or start from scratch and create your categories.';

  @override
  String get onboardImportExcel => 'Import my Excel';

  @override
  String get onboardStartFromScratch => 'Start from scratch';

  @override
  String get onboardProfileTitle => 'Your profile (optional)';

  @override
  String get onboardProfileBody =>
      'Add your name and photo to personalize the greeting on Home. You can change it later by tapping your avatar.';

  @override
  String get onboardNameLabel => 'Your name';

  @override
  String get onboardContinue => 'Continue';

  @override
  String get onboardSkip => 'Skip for now';

  @override
  String get onboardProtectTitle => 'Protect your app (optional)';

  @override
  String get onboardProtectBody =>
      'You can enable a PIN or biometrics later in Settings → Security. Your data is stored only on your device.';

  @override
  String get onboardDone => 'Done';

  @override
  String get onboardReadyTitle => 'You\'re all set!';

  @override
  String get onboardReadyBody =>
      'Do you want to load sample data to see the full value of the app? Otherwise, you\'ll start entering your data manually.';

  @override
  String get onboardManualStart => 'Start manually';

  @override
  String get onboardLoadSample => 'Load sample data';

  @override
  String get onboardFeaturesTitle => 'Everything you can do';

  @override
  String get onboardFeaturesSubtitle =>
      'Tools designed for your personal finances.';

  @override
  String get importTitle => 'Import Excel';

  @override
  String get importIntroBody =>
      'Select your finance Excel file. You can import multiple files; each import is recorded and does not duplicate data from the same file.';

  @override
  String get importImporting => 'Importing…';

  @override
  String get importSelectFile => 'Select file';

  @override
  String get importCompleted => 'Import completed';

  @override
  String importFileLabel(String name) {
    return 'File: $name';
  }

  @override
  String importTransactionsImported(int count) {
    return 'Transactions imported: $count';
  }

  @override
  String importDuplicatesSkipped(int count) {
    return 'Duplicates skipped: $count';
  }

  @override
  String importUnknownRows(String rows) {
    return 'Unrecognized rows: $rows';
  }

  @override
  String get importBackToSettings => 'Back to Settings';

  @override
  String importError(String error) {
    return 'Error importing: $error';
  }

  @override
  String get importHistoryTitle => 'IMPORT HISTORY';

  @override
  String get importNoImports => 'You haven\'t imported any files yet.';

  @override
  String importRecordSubtitle(String date, int imported, int skipped) {
    return '$date · $imported imported · $skipped duplicated';
  }

  @override
  String get importDeleteHistoryTooltip => 'Delete from history';

  @override
  String get searchHint => 'Search in descriptions…';

  @override
  String searchCategoriesCount(int count) {
    return 'Categories ($count)';
  }

  @override
  String get searchOnlyRecurring => 'Only recurring';

  @override
  String get searchDatesLabel => 'Dates';

  @override
  String get searchAmountLabel => 'Amount';

  @override
  String searchSummary(int count, String income, String expense) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movements · Income $income · Expenses $expense',
      one: '1 movement · Income $income · Expenses $expense',
    );
    return '$_temp0';
  }

  @override
  String get searchNoResults => 'No results';

  @override
  String get searchNoResultsHint =>
      'Adjust the filters or search another term.';

  @override
  String get searchLoadError => 'We couldn\'t load the results.';

  @override
  String get searchNoCategory => 'No category';

  @override
  String get searchRecurring => 'recurring';

  @override
  String get searchAmountRange => 'Amount range';

  @override
  String get searchMin => 'Minimum';

  @override
  String get searchMax => 'Maximum';

  @override
  String get subsPaymentScheduled => 'Scheduled payment';

  @override
  String get subsFallbackLabel => 'Subscription';

  @override
  String get subsCharge => 'Charge';

  @override
  String get subsTitle => 'Subscriptions';

  @override
  String get subsNew => 'New subscription';

  @override
  String get subsTotalMonthly => 'Monthly total';

  @override
  String get subsAnnualProjection => 'Annual projection';

  @override
  String subsPossibleDuplicates(String names) {
    return 'Possible duplicates: $names';
  }

  @override
  String subsListHeader(int count) {
    return 'SUBSCRIPTIONS ($count)';
  }

  @override
  String get subsEmptyTitle => 'No subscriptions';

  @override
  String get subsEmptyMessage =>
      'Add your recurring services to see their real cost.';

  @override
  String get subsDeleteTitle => 'Delete subscription';

  @override
  String get subsDeleteConfirm => 'Delete this subscription?';

  @override
  String get subsDeleteButton => 'Delete';

  @override
  String get subsNoNext => 'No next';

  @override
  String subsSubtitle(String category, String freq, String next) {
    return '$category · $freq · Next: $next';
  }

  @override
  String subsReminderSuffix(int days) {
    return ' · reminder ${days}d before';
  }

  @override
  String get subsPausedSuffix => ' · PAUSED';

  @override
  String get voiceNewSubcategory => 'New subcategory';

  @override
  String get voiceNewCategory => 'New category';

  @override
  String get voiceParentCategory => 'Parent category';

  @override
  String get voiceSubcategoryCreated => 'Subcategory created';

  @override
  String get voiceCategoryCreated => 'Category created';

  @override
  String get voiceFirstCreateExpenseCategory =>
      'First create an expense category.';

  @override
  String get voiceNewBudget => 'New budget';

  @override
  String get voicePeriodBiweekly => 'Biweekly';

  @override
  String get voicePeriodRecurring => 'Recurring';

  @override
  String get voiceBudgetSaved => 'Budget saved';

  @override
  String get voiceNewGoal => 'New goal';

  @override
  String get voiceGoalName => 'Goal name';

  @override
  String get voiceGoalTarget => 'Target';

  @override
  String get voicePeriodManual => 'Manual';

  @override
  String get voiceGoalCreated => 'Goal created';

  @override
  String get voiceMicDenied =>
      'Microphone permission denied. Enable it in system Settings to use voice.';

  @override
  String voiceError(String message) {
    return 'Voice error: $message';
  }

  @override
  String get voiceUnavailable =>
      'Voice recognition is not available on this device.';

  @override
  String get voiceNothingHeard => 'Nothing was heard. Try again.';

  @override
  String get voiceAmountNotUnderstood =>
      'I didn\'t understand the amount, try again.';

  @override
  String get voiceTitle => 'Voice entry';

  @override
  String get voiceHint =>
      'Say something like \"I spent 20.50 at the supermarket\".';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceStop => 'Stop';

  @override
  String get txnDeleteTitle => 'Delete transaction';

  @override
  String get txnDeleteConfirm =>
      'Are you sure you want to delete this transaction?';

  @override
  String get txnTitle => 'Transaction';

  @override
  String get txnRecurringHint =>
      'Monthly recurring · changing the amount updates the automatic rule';

  @override
  String get txnMakeRecurring => 'Make recurring';

  @override
  String get txnMakeRecurringSub => 'Create a rule from this movement';

  @override
  String get txnSalaryDeductionsTitle => 'Legal deductions';

  @override
  String get txnSalaryDeductionsSub =>
      'Adjust ISR, Social Security and Education Insurance for this salary.';

  @override
  String get txnSalaryIsr => 'ISR';

  @override
  String get txnSalarySocialSecurity => 'Social Security';

  @override
  String get txnSalaryEducation => 'Education Insurance';

  @override
  String txnSalaryNet(Object amount) {
    return 'Estimated net: $amount';
  }

  @override
  String get txnRecurringCreated => 'Recurring rule created and linked';

  @override
  String get txnSaveChanges => 'Save changes';

  @override
  String profileGreeting(String name) {
    return 'Hi, $name!';
  }

  @override
  String get profileYou => 'you';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileNamePrompt => 'What\'s your name?';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get periodQuincena => 'Biweek';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String periodYearLabel(String year) {
    return 'Year $year';
  }

  @override
  String get periodPrev => 'Previous period';

  @override
  String get periodNext => 'Next period';

  @override
  String get errorStateDefault => 'Something went wrong.';

  @override
  String get errorStateRetry => 'Retry';

  @override
  String get fabAddMove => 'Add transaction (long press to move)';

  @override
  String get categoriesNewTitle => 'New category';

  @override
  String get categoriesIsGroup => 'Is a top-level category';

  @override
  String get categoriesIsGroupSub => 'Groups subcategories';

  @override
  String get categoriesParentLabel => 'Top-level category';

  @override
  String get categoriesNoParent => 'No parent';

  @override
  String get categoriesRename => 'Rename';

  @override
  String categoriesMoveTitle(String name) {
    return 'Move \"$name\"';
  }

  @override
  String get categoriesNoParentTop => 'No parent (top level)';

  @override
  String get categoriesDeleteTitle => 'Delete category';

  @override
  String categoriesDeleteConfirm(String name) {
    return 'Delete \"$name\"? Existing transactions will keep their record.';
  }

  @override
  String get categoriesMoveTo => 'Move to...';

  @override
  String get categoriesHide => 'Hide';

  @override
  String get categoriesShow => 'Show';

  @override
  String get categoriesUnfavorite => 'Remove from favorites';

  @override
  String get categoriesFavorite => 'Mark as favorite';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String categoriesSubcount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
    );
    return '$_temp0';
  }

  @override
  String get categoriesVariable => 'Variable';

  @override
  String get categoriesFixed => 'Fixed';

  @override
  String get categoriesEmptySub => 'No subcategories. Add one with +';

  @override
  String get budgetNeedCategory =>
      'First create a top-level category in Settings > Categories.';

  @override
  String get budgetNewTitle => 'New budget';

  @override
  String get budgetEditTitle => 'Edit budget';

  @override
  String get budgetCategoryPrincipal => 'Category (top-level)';

  @override
  String get budgetSelectCategory => 'Select the category';

  @override
  String get budgetNewCategory => '＋ New category…';

  @override
  String get budgetNewPrincipalCategory => 'New top-level category';

  @override
  String get budgetSelectSubcategory => 'Select the subcategory';

  @override
  String get budgetNewSubcategory => '＋ New subcategory…';

  @override
  String get budgetNewSubcategoryTitle => 'New subcategory';

  @override
  String get budgetPeriod => 'Period';

  @override
  String get budgetPerBiweekly => 'Per biweek';

  @override
  String get budgetRecurring => 'Recurring';

  @override
  String get budgetAmount => 'Budget amount';

  @override
  String get budgetAlertLimit => 'Alert limit (%)';

  @override
  String get budgetTitle => 'Budgets';

  @override
  String get budgetCreate => 'Create budget';

  @override
  String get budgetSummary => 'Budgets summary';

  @override
  String budgetAtRisk(int count) {
    return '$count at risk';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String get budgetEmptyTitle => 'Create your first budget';

  @override
  String get budgetEmptyMessage =>
      'Choose a subcategory and set the amount and alert limit.';

  @override
  String get budgetPeriodBiweek => 'biweek';

  @override
  String get budgetPeriodMonth => 'month';

  @override
  String budgetSpentLimitPeriod(String spent, String limit, String period) {
    return 'Spent $spent · Limit $limit / $period';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Left $amount';
  }

  @override
  String budgetOver(String amount) {
    return 'Exceeded $amount';
  }

  @override
  String get budgetEditorTitle => 'Budgets per biweek';

  @override
  String get budgetEditorSubtitle =>
      'Amount and alert limit (%) per subcategory';

  @override
  String get budgetLimitPercent => 'Limit %';

  @override
  String get budgetSave => 'Save budgets';

  @override
  String get budgetFocusTitle => 'Budget approach';

  @override
  String get budgetFocusZeroBased => 'Zero-based';

  @override
  String get budgetFocusEmptyGuide =>
      'Record income this month to see the zero-based and 50/30/20 guide.';

  @override
  String budgetFocusAssigned(String assigned, String total, String unassigned) {
    return 'Zero-based: assigned $assigned of $total · unassigned $unassigned';
  }

  @override
  String budgetFocusExceeded(String assigned, String total, String exceeded) {
    return 'Zero-based: assigned $assigned of $total · over by $exceeded';
  }

  @override
  String budgetRule503020(String needs, String wants, String savings) {
    return '50/30/20 rule → Needs $needs · Wants $wants · Savings $savings';
  }

  @override
  String get chartTitle => 'Analysis';

  @override
  String get chartLoadError => 'We couldn\'t load the analysis.';

  @override
  String get chartMonthJan => 'Jan';

  @override
  String get chartMonthFeb => 'Feb';

  @override
  String get chartMonthMar => 'Mar';

  @override
  String get chartMonthApr => 'Apr';

  @override
  String get chartMonthMay => 'May';

  @override
  String get chartMonthJun => 'Jun';

  @override
  String get chartMonthJul => 'Jul';

  @override
  String get chartMonthAug => 'Aug';

  @override
  String get chartMonthSep => 'Sep';

  @override
  String get chartMonthOct => 'Oct';

  @override
  String get chartMonthNov => 'Nov';

  @override
  String get chartMonthDec => 'Dec';

  @override
  String get chartOthers => 'Others';

  @override
  String get chartExpensesByCategory => 'Expenses by category';

  @override
  String get chartNoExpenses => 'No expenses';

  @override
  String get chartNoExpensesMessage => 'No expenses recorded in this period.';

  @override
  String get chartDonutSemantics => 'Donut chart of expenses by category';

  @override
  String get chartCumulativeBalance => 'Cumulative balance';

  @override
  String get chartLast12Months => 'Last 12 months';

  @override
  String get chartLineSemantics => 'Line chart of cumulative balance';

  @override
  String get chartIncomeVsExpenses => 'Income vs Expenses';

  @override
  String get chartNoMovements => 'No movements';

  @override
  String get chartNoMovementsMessage =>
      'No income or expenses in recent months.';

  @override
  String get chartBarsSemantics => 'Bar chart of income vs expenses per month';

  @override
  String get chartIncomeLegend => 'Income';

  @override
  String get chartExpensesLegend => 'Expenses';

  @override
  String get comparativeTitle => 'Comparatives';

  @override
  String comparativeVsPrevious(String label) {
    return '$label vs previous period';
  }

  @override
  String get comparativeAvgDaily => 'Average daily expense';

  @override
  String get comparativeAvgMonth3m => 'Average monthly expense (3m)';

  @override
  String get comparativeAvgBiweek3m => 'Average biweekly expense (3m)';

  @override
  String get comparativeAvgIncomeMonth3m => 'Average monthly income (3m)';

  @override
  String comparativeSpendTrend(String pct) {
    return 'Spend trend vs 3-month average: $pct%';
  }

  @override
  String comparativeTopRise(String name, String amount) {
    return 'Rose most: $name (+$amount)';
  }

  @override
  String comparativeTopFall(String name, String amount) {
    return 'Fell most: $name (-$amount)';
  }

  @override
  String dashCatCardMonthSpend(String amount) {
    return 'Monthly spend: $amount';
  }

  @override
  String get dashCatCardAddExpense => 'Add expense';

  @override
  String get dashCatCardBudget => 'Budget';

  @override
  String dashCatCardPercentOfMonth(String pct) {
    return '$pct% of the month';
  }

  @override
  String dashCatCardBudgetAmount(String amount) {
    return 'Budget: $amount';
  }

  @override
  String get dashRecentEmpty =>
      'No transactions yet.\nAdd your first one with the + button!';

  @override
  String get dashRecentNoCategory => 'Uncategorized';

  @override
  String get goalsNewGoal => 'New goal';

  @override
  String get goalsEditGoal => 'Edit goal';

  @override
  String get goalsNameLabel => 'Name (e.g. Trip, Emergency fund)';

  @override
  String get goalsTargetAmountLabel => 'Target amount';

  @override
  String get goalsPeriodMonthsLabel => 'Period in months (optional)';

  @override
  String get goalsContributionPeriod => 'Contribution period';

  @override
  String get goalsPeriodManual => 'Manual';

  @override
  String get goalsPeriodBiweekly => 'Per fortnight';

  @override
  String get goalsPeriodRecurring => 'Recurring';

  @override
  String get goalsDeleteTitle => 'Delete goal';

  @override
  String goalsDeleteConfirm(String name) {
    return 'Delete \"$name\" and its contributions?';
  }

  @override
  String goalsContributeTo(String name) {
    return 'Contribute to $name';
  }

  @override
  String get goalsContributeAmountLabel => 'Amount to contribute';

  @override
  String get goalsContribute => 'Contribute';

  @override
  String goalsUseSavingsOf(String name) {
    return 'Use savings from $name';
  }

  @override
  String get goalsUseAmountLabel => 'Amount to use';

  @override
  String get goalsExpenseCategoryLabel => 'Expense category';

  @override
  String get goalsRegisterExpense => 'Record expense';

  @override
  String goalsUseDescription(String name) {
    return 'Use of goal $name';
  }

  @override
  String goalsContributionsTo(String name) {
    return 'Contributions to $name';
  }

  @override
  String get goalsNoContributions => 'No contributions yet';

  @override
  String get goalsDeleteContributionTooltip => 'Delete contribution';

  @override
  String get goalsTitle => 'Savings goals';

  @override
  String get goalsCreateGoal => 'Create goal';

  @override
  String get goalsLoadError => 'We couldn\'t load your goals.';

  @override
  String get goalsSummaryTitle => 'Goals summary';

  @override
  String goalsGlobalPercent(int pct) {
    return '$pct% overall';
  }

  @override
  String goalsSavedOf(String saved, String target) {
    return 'Saved $saved of $target';
  }

  @override
  String goalsCountSummary(int total, int done) {
    return '$total goals · $done completed';
  }

  @override
  String get goalsEmptyTitle => 'You don\'t have goals yet';

  @override
  String get goalsEmptyMessage =>
      'Create your first goal with the button below.';

  @override
  String get goalsInProgressSection => 'GOALS IN PROGRESS';

  @override
  String goalsCompletedSection(int count) {
    return 'COMPLETED ($count)';
  }

  @override
  String get goalsUseSavings => 'Use savings';

  @override
  String get goalsModeAuto => 'Automatic';

  @override
  String get goalsModeManual => 'Manual';

  @override
  String goalsMonthlyPlan(String mode, String amount, int months) {
    return '$mode: $amount/month · $months months';
  }

  @override
  String goalsNeededPerPeriod(String amount) {
    return 'Contribution/fortnight needed: $amount';
  }

  @override
  String goalsTargetDate(String date) {
    return 'Target date: $date';
  }

  @override
  String get goalsContributions => 'Contributions';

  @override
  String get recurringDeleteTitle => 'Delete rule';

  @override
  String get recurringDeleteConfirm =>
      'Delete this recurring rule? Transactions already generated are kept.';

  @override
  String get recurringDelete => 'Delete';

  @override
  String get recurringRule => 'Rule';

  @override
  String recurringCopyLabel(String name) {
    return '$name (copy)';
  }

  @override
  String get recurringTitle => 'Recurring';

  @override
  String get recurringNewRule => 'New rule';

  @override
  String get recurringCommittedPerMonth => 'Committed per month';

  @override
  String get recurringSearchHint => 'Search rule by name or category…';

  @override
  String get recurringLoadError => 'We couldn\'t load recurring rules.';

  @override
  String recurringRulesCount(int count) {
    return 'RULES ($count)';
  }

  @override
  String get recurringEmptyTitle => 'No recurring rules';

  @override
  String get recurringEmptyMessage =>
      'Create a rule to generate movements automatically.';

  @override
  String get recurringUpcomingSection => 'UPCOMING PAYMENTS · 90-day view';

  @override
  String get recurringNoUpcoming => 'No scheduled payments.';

  @override
  String recurringFreqMonthly(int day) {
    return 'Monthly · day $day';
  }

  @override
  String recurringFreqBiweekly(int day) {
    return 'Biweekly · day $day';
  }

  @override
  String get recurringNoNextDate => 'No next date';

  @override
  String recurringNextDate(String date) {
    return 'Next: $date';
  }

  @override
  String get recurringInactive => 'Paused';

  @override
  String get recurringDuplicate => 'Duplicate';

  @override
  String get recurringSkipNext => 'Skip next';

  @override
  String get recurringNewCategory => 'New category';

  @override
  String get recurringParentCategory => 'Parent category';

  @override
  String get recurringNewParentCategory => 'New parent category';

  @override
  String recurringSubcategoryOf(String name) {
    return 'Subcategory of $name';
  }

  @override
  String get recurringCategoryExisting => 'Category (existing)';

  @override
  String get recurringSelectCategory => 'Select the category';

  @override
  String get recurringNewCategoryEllipsis => '＋ New category…';

  @override
  String get recurringPeriodManual => 'Manual';

  @override
  String get recurringPeriodBiweekly => 'Per fortnight';

  @override
  String get recurringPeriodRecurring => 'Recurring';

  @override
  String get recurringNewSubscription => 'New subscription';

  @override
  String get recurringEditSubscription => 'Edit subscription';

  @override
  String get recurringSubscriptionLabel => 'Subscription (new subcategory)';

  @override
  String get recurringSubscriptionHint => 'e.g. Netflix, Spotify, Insurance';

  @override
  String get recurringPeriodicity => 'Frequency';

  @override
  String get recurringActivationDay => 'Activation day';

  @override
  String recurringDayN(int day) {
    return 'Day $day';
  }

  @override
  String get recurringSaving => 'Saving…';

  @override
  String get recurringNewRuleRecurring => 'New recurring rule';

  @override
  String get recurringEditRule => 'Edit rule';

  @override
  String get recurringLabelOptional => 'Label (optional)';

  @override
  String get recurringLabelHint => 'e.g. Netflix, Rent, Insurance';

  @override
  String get recurringHasEndDate => 'Has end date';

  @override
  String quincenalYearLabel(int year) {
    return 'Year $year';
  }

  @override
  String get quincenalCategories => 'Categories';

  @override
  String quincenalCategoriesCount(int count) {
    return 'Categories ($count)';
  }

  @override
  String get quincenalAmountRange => 'Amount range';

  @override
  String get quincenalMin => 'Minimum';

  @override
  String get quincenalMax => 'Maximum';

  @override
  String get quincenalLoadError => 'We couldn\'t load spending.';

  @override
  String get quincenalViewQuincena => 'Fortnight';

  @override
  String get quincenalViewMonth => 'Month';

  @override
  String get quincenalViewYear => 'Year';

  @override
  String get quincenalIncomeByCategory => 'INCOME BY CATEGORY';

  @override
  String get quincenalExpenseByCategory => 'EXPENSES BY CATEGORY';

  @override
  String get quincenalNoDataInPeriod => 'No data in the period';

  @override
  String get quincenalVsPrevious => 'VS PREVIOUS PERIOD';

  @override
  String quincenalExpensesCompare(String cur, String prev, String pct) {
    return 'Expenses $cur vs $prev ($pct)';
  }

  @override
  String get quincenalNoIncreases => 'No increases vs the previous period';

  @override
  String get quincenalDates => 'Dates';

  @override
  String get quincenalAmount => 'Amount';

  @override
  String quincenalMovementsCount(int count) {
    return 'MOVEMENTS ($count)';
  }

  @override
  String get quincenalSelectHint => 'Long-press a movement to select several.';

  @override
  String quincenalSelectedCount(Object count) {
    return '$count selected';
  }

  @override
  String get quincenalDeleteSelectedTitle => 'Delete movements';

  @override
  String quincenalDeleteSelectedBody(Object count) {
    return 'Delete $count movements? This action cannot be undone.';
  }

  @override
  String get quincenalOnlyRecurring => 'Only recurring';

  @override
  String get quincenalNoMovements => 'No movements with these filters';

  @override
  String quincenalNet(String amount) {
    return 'Net $amount';
  }

  @override
  String get quincenalNoCategory => 'Uncategorized';

  @override
  String invNavDialogTitle(String name) {
    return 'Unit value · $name';
  }

  @override
  String get invFieldNavValue => 'Unit value';

  @override
  String invFieldDate(String date) {
    return 'Date: $date';
  }

  @override
  String invManualDialogTitle(String name) {
    return 'Current value · $name';
  }

  @override
  String get invFieldCurrentValue => 'Current value';

  @override
  String invContributionDialogTitle(String name) {
    return 'Record contribution · $name';
  }

  @override
  String get invFieldContributionAmount => 'Contribution amount';

  @override
  String get invFieldMonthNavValue => 'This month\'s unit value';

  @override
  String get invContributionCashTitle => 'Deduct from cash';

  @override
  String get invContributionCashSub => 'Records a transfer (not an expense)';

  @override
  String get invContributionSubmit => 'Contribute';

  @override
  String get invModeMarket => 'Market (ticker)';

  @override
  String get invModeNav => 'Fund (unit value)';

  @override
  String get invModeManual => 'Manual (fixed value)';

  @override
  String get invAddAsset => 'Add asset';

  @override
  String get invEditAsset => 'Edit asset';

  @override
  String get invDeleteAsset => 'Delete asset';

  @override
  String invDeleteConfirm(String name) {
    return 'Delete $name? Recorded contributions are kept.';
  }

  @override
  String get invFieldValuationType => 'Valuation type';

  @override
  String get invSaving => 'Saving…';

  @override
  String get invRegisterContribution => 'Record contribution';

  @override
  String get invUpdateNavValue => 'Update unit value';

  @override
  String get invUpdateValue => 'Update value';

  @override
  String get invFieldTicker => 'Ticker';

  @override
  String get invFieldAssetClass => 'Asset class';

  @override
  String get invFieldCurrency => 'Currency';

  @override
  String get invFieldBrokerOptional => 'Broker (optional)';

  @override
  String get invFieldNameFundHint => 'Name (e.g. Progress Fund)';

  @override
  String get invFieldNameManualHint => 'Name (e.g. CD / Fixed income)';

  @override
  String get invFieldUnits => 'No. of units';

  @override
  String get invFieldInvestedCapital => 'Invested capital';

  @override
  String invDateNavRow(String date) {
    return 'Unit value: $date';
  }

  @override
  String invDateValueRow(String date) {
    return 'Value: $date';
  }

  @override
  String get invTitle => 'Investments & Portfolio';

  @override
  String get invMovementsTooltip => 'Movements';

  @override
  String get invRegisterDividend => 'Record dividend';

  @override
  String get invRegisterSale => 'Record sale';

  @override
  String get invRefreshPrices => 'Refresh prices';

  @override
  String get invNotifTitle => 'Update unit values';

  @override
  String invNotifBody(String name) {
    return 'Update the unit value of $name';
  }

  @override
  String get invPricesNotConfigured =>
      'Prices not configured (FINNHUB_API_KEY).';

  @override
  String get invPricesFetchFailed =>
      'Could not fetch prices (check connection or the API key).';

  @override
  String invPricesUpdated(int ok, int total) {
    return 'Prices updated: $ok of $total.';
  }

  @override
  String get invLoadError => 'We couldn\'t load your portfolio.';

  @override
  String get invEmptyTitle => 'You don\'t have investments yet';

  @override
  String get invEmptyMessage =>
      'Add your first asset to see its value and return.';

  @override
  String get invPortfolioValue => 'Portfolio value';

  @override
  String invPortfolioToday(String value, String pct) {
    return 'Today $value ($pct%)';
  }

  @override
  String invUpdatedAgo(String ago) {
    return 'Updated $ago';
  }

  @override
  String invOverdueNav(String name) {
    return 'Update the unit value of 「$name」';
  }

  @override
  String invOverdueLastDays(int days) {
    return '($days days ago)';
  }

  @override
  String get invDistributionTitle => 'Allocation and return';

  @override
  String invPnlCost(String pnl, String cost) {
    return 'P&L $pnl · Cost $cost';
  }

  @override
  String invPositionsHeader(int count) {
    return 'POSITIONS ($count)';
  }

  @override
  String invSubtitleNav(String units, String nav, String weight) {
    return '$units units · unit $nav · weight $weight%';
  }

  @override
  String invSubtitleManual(String weight) {
    return 'Manual value · weight $weight%';
  }

  @override
  String get invUpdateNavShort => 'Update unit value';

  @override
  String get invFieldAsset => 'Asset';

  @override
  String get invFieldTickerOptional => 'Ticker (optional)';

  @override
  String get invDividendRecurringTitle => 'Recurring (monthly)';

  @override
  String get invDividendRecurringSub => 'Records automatically every month';

  @override
  String get invDividendSavedRecurring =>
      'Recurring dividend recorded (monthly)';

  @override
  String get invDividendSaved => 'Dividend recorded as income';

  @override
  String get invFieldQtyToSell => 'Quantity to sell';

  @override
  String get invFieldSalePrice => 'Sale price';

  @override
  String get invSell => 'Sell';

  @override
  String get invSaleRegistered => 'Sale recorded';

  @override
  String invSaleRegisteredWith(String kind, String amount) {
    return 'Sale recorded · $kind $amount';
  }

  @override
  String get invGain => 'gain';

  @override
  String get invLoss => 'loss';

  @override
  String get invAgoMoments => 'just now';

  @override
  String invAgoMins(int mins) {
    return '$mins min ago';
  }

  @override
  String invAgoHours(int hours) {
    return '$hours h ago';
  }

  @override
  String invAgoDays(int days) {
    return '$days day(s) ago';
  }

  @override
  String get invHistoryTitle => 'Value history';

  @override
  String get invHistoryEmpty =>
      'Not enough price data yet. Refresh prices to start the history.';

  @override
  String get invPeriodAll => 'All';

  @override
  String get dashInsightPositiveTitle => 'You\'re in the positive';

  @override
  String dashInsightPositiveSub(String amount) {
    return 'Yearly profit (includes goals): $amount';
  }

  @override
  String get dashInsightDeficitTitle => 'Spending above income';

  @override
  String dashInsightDeficitSub(String amount) {
    return 'Yearly deficit (includes goals): $amount';
  }

  @override
  String dashInsightTopSpendTitle(String name) {
    return 'Top spending: $name';
  }

  @override
  String dashInsightTopSpendSub(String amount) {
    return '$amount this fortnight';
  }

  @override
  String dashInsightCompareUpTitle(String pct) {
    return 'Spending $pct% above the previous period';
  }

  @override
  String dashInsightCompareDownTitle(String pct) {
    return 'Spending $pct% below the previous period';
  }

  @override
  String dashInsightCompareSub(String current, String previous) {
    return '$current vs $previous';
  }

  @override
  String dashInsightOverTitle(String name) {
    return '$name exceeded the budget';
  }

  @override
  String dashInsightNearTitle(String name) {
    return '$name near the limit';
  }

  @override
  String dashInsightBudgetSub(int pct) {
    return '$pct% of budget';
  }

  @override
  String get notifPaymentScheduled => 'Scheduled payment';

  @override
  String get notifRecurring => 'Recurring';

  @override
  String get notifCharge => 'Charge';

  @override
  String get notifIncome => 'Income';

  @override
  String notifBillBody(String label, String kind) {
    return '$label · $kind';
  }

  @override
  String get notifBudgetExceededTitle => 'Budget exceeded';

  @override
  String get notifBudgetAlertTitle => 'Budget alert';

  @override
  String notifBudgetBody(String name, int pct) {
    return '$name: $pct% of the biweekly budget used.';
  }

  @override
  String get notifChannelBudgetDesc => 'Budget alerts and reminders';

  @override
  String get notifDailyChannelName => 'Daily reminder';

  @override
  String get notifDailyChannelDesc => 'Daily reminder to log your transactions';

  @override
  String get notifDailyBody => 'Did you log today\'s transactions?';

  @override
  String get notifMonthlyChannelName => 'Update fund value';

  @override
  String get notifMonthlyChannelDesc => 'Monthly fund installment reminder';

  @override
  String get notifBillsChannelName => 'Payment reminders';

  @override
  String get notifBillsChannelDesc => 'Charge and subscription alerts';

  @override
  String get pdfReportTitle => 'Noova Finance Report';

  @override
  String pdfPeriod(String start, String end) {
    return 'Period: $start - $end';
  }

  @override
  String get pdfSummary => 'Summary';

  @override
  String get pdfComparative => 'Comparison vs previous month';

  @override
  String get pdfTopAnalysis => 'Analysis: top expense categories';

  @override
  String get pdfDistribution => 'Expense distribution by category';

  @override
  String get pdfSuggestions => 'Suggestions to improve your finances';

  @override
  String pdfMovements(int count) {
    return 'Movements ($count)';
  }

  @override
  String get pdfSuggestionOver =>
      'Your expenses exceed your income this period. Review the categories with the highest spending and set budgets.';

  @override
  String get pdfSuggestionPositive =>
      'You\'re in the positive: you could put part of the profit into a savings goal to strengthen your fund.';

  @override
  String pdfSuggestionTop(String name, int pct) {
    return '\"$name\" accounts for $pct% of your spending. It is the category with the greatest optimization opportunity.';
  }

  @override
  String pdfSuggestionUp(int pct) {
    return 'Your spending rose $pct% versus last month. Identify what changed to control it.';
  }

  @override
  String pdfSuggestionDown(int pct) {
    return 'Great! Your spending fell $pct% versus last month.';
  }

  @override
  String get loansTitle => 'Loans & Debts';

  @override
  String get loansNew => 'New loan';

  @override
  String get loansEmptyTitle => 'You have no loans yet';

  @override
  String get loansEmptyMessage =>
      'Add your first loan to see its amortization plan.';

  @override
  String get loansLoadError => 'Could not load loans.';

  @override
  String get loansDebtTotal => 'Consolidated debt';

  @override
  String get loansBadgeReal => 'Reconciled';

  @override
  String get loansBadgeCalc => 'Calculated';

  @override
  String get loansSaldoActual => 'Current balance';

  @override
  String get loansCuotaVigente => 'Current payment';

  @override
  String loansPctPagado(int pct) {
    return '$pct% paid';
  }

  @override
  String get loansOpenLoan => 'Open loan';

  @override
  String get loansNewTitle => 'New loan';

  @override
  String get loansEditTitle => 'Edit loan';

  @override
  String get loansFieldNombre => 'Name';

  @override
  String get loansFieldBanco => 'Bank';

  @override
  String get loansFieldMonto => 'Amount';

  @override
  String get loansFieldEmision => 'Issue date';

  @override
  String get loansFieldDiaPago => 'Payment day';

  @override
  String get loansFieldBase => 'Annual base';

  @override
  String get loansFieldConvencion => 'Convention';

  @override
  String get loansFieldModo => 'Mode';

  @override
  String get loansFieldSaldoInicial => 'Initial balance';

  @override
  String get loansFieldAjuste => 'Initial adjustment';

  @override
  String get loansFieldFeci => 'FECI';

  @override
  String get loansFieldTasa => 'Rate %';

  @override
  String get loansFieldCuota => 'Payment';

  @override
  String get loansFieldSeguro => 'Insurance';

  @override
  String get loansFieldComision => 'Commission';

  @override
  String get loansFieldDesde => 'From';

  @override
  String get loansFieldHasta => 'To';

  @override
  String get loansSectionDatos => 'Loan details';

  @override
  String get loansSectionCondiciones => 'Conditions';

  @override
  String get loansSectionCondicionesSub =>
      'Segments define rate, payment and charges per period.';

  @override
  String get loansAddCondition => '+ Add condition';

  @override
  String get loansRemoveCondition => 'Remove condition';

  @override
  String get loansConvencion30360 => '30/360';

  @override
  String get loansConvencionActual360 => 'Actual/360';

  @override
  String get loansConvencionActual365 => 'Actual/365';

  @override
  String get loansModoReal => 'Actual (bank)';

  @override
  String get loansModoCalc => 'Calculated';

  @override
  String get loansErrorNombre => 'Enter a name.';

  @override
  String get loansErrorMonto => 'Enter a valid amount.';

  @override
  String get loansErrorCondicion =>
      'Add at least one condition with rate and payment.';

  @override
  String get loansErrorCuota => 'Payment must be greater than zero.';

  @override
  String get loansTabResumen => 'Summary';

  @override
  String get loansTabPlan => 'Plan';

  @override
  String get loansTabCondiciones => 'Conditions';

  @override
  String get loansTabEstrategias => 'Strategies';

  @override
  String get loansKpiCuota => 'Payment';

  @override
  String get loansKpiSaldoActual => 'Current balance';

  @override
  String get loansKpiInteresTotal => 'Total interest';

  @override
  String get loansKpiTotalPagado => 'Total paid';

  @override
  String get loansSplitTitle => 'Interest / principal split';

  @override
  String get loansSplitInteres => 'Interest';

  @override
  String get loansSplitCapital => 'Principal';

  @override
  String get loansSaldoChartTitle => 'Balance over time';

  @override
  String get loansProximoPago => 'Next payment';

  @override
  String get loansFechaLiquidacion => 'Payoff date';

  @override
  String get loansSinLiquidacion => 'Not paid off';

  @override
  String get loansNegAmortWarning =>
      'Negative amortization: the payment does not cover interest.';

  @override
  String get loansLimitWarning => 'Projection period limit reached.';

  @override
  String get loansColNum => '#';

  @override
  String get loansColFecha => 'Date';

  @override
  String get loansColDias => 'Days';

  @override
  String get loansColTasa => 'Rate';

  @override
  String get loansColInteres => 'Interest';

  @override
  String get loansColSegCom => 'Ins+Com';

  @override
  String get loansColFeci => 'FECI';

  @override
  String get loansColCapital => 'Principal';

  @override
  String get loansColTotalPagado => 'Total Paid';

  @override
  String get loansColSaldo => 'Balance';

  @override
  String get loansColAbonoCapital => 'Capital payment';

  @override
  String get loansCapitalPayment => 'Capital payment';

  @override
  String get loansCapitalPaymentTitle => 'Capital payment';

  @override
  String get loansCapitalPaymentSub =>
      'Extraordinary payment applied directly to loan principal.';

  @override
  String get loansCapitalAmount => 'Payment amount';

  @override
  String get loansCapitalDate => 'Payment date';

  @override
  String get loansCapitalSaved => 'Capital payment recorded';

  @override
  String get loansExport => 'Export';

  @override
  String get loansExportDone => 'Plan exported';

  @override
  String get loansExportError => 'Could not export the plan.';

  @override
  String get loansPlanEditableHint =>
      'Tap the interest of a real payment to adjust it.';

  @override
  String get loansEditInteresTitle => 'Edit interest';

  @override
  String get loansEditInteresLabel => 'Interest';

  @override
  String get loansInteresUpdated => 'Interest updated; plan recalculated.';

  @override
  String get loansTotalRow => 'Totals';

  @override
  String get loansCondicionesIntro =>
      'Edit the segments. Each segment\'s end is computed automatically.';

  @override
  String get loansCondicionApplied => 'Conditions updated.';

  @override
  String get loansEstrategiasEmpty =>
      'Create a strategy to compare its impact.';

  @override
  String get loansAddStrategy => '+ Add strategy';

  @override
  String get loansNewStrategyTitle => 'New strategy';

  @override
  String get loansColEstrategia => 'Strategy';

  @override
  String get loansColLiquida => 'Payoff';

  @override
  String get loansColTiempoGanado => 'Time saved';

  @override
  String get loansColInteresAhorrado => 'Interest saved';

  @override
  String get loansColEstado => 'Status';

  @override
  String get loansStrategyBest => 'Best';

  @override
  String get loansStrategyTypeLabel => 'Type';

  @override
  String get loansStrategyNameLabel => 'Name';

  @override
  String get loansStrategyMontoLabel => 'Amount';

  @override
  String get loansStrategyPctLabel => 'Payment percentage';

  @override
  String get loansStrategyMesLabel => 'Month';

  @override
  String get loansStrategyFechaLabel => 'Date';

  @override
  String get loansStrategyAbonoMensual => 'Monthly extra';

  @override
  String get loansStrategyCuotaPct => '% of payment';

  @override
  String get loansStrategyPagoUnico => 'One-time payment';

  @override
  String get loansStrategyAbonoAnual => 'Annual extra';

  @override
  String get loansMetaFechaTitle => 'Target date';

  @override
  String get loansMetaFechaHelp =>
      'Computes the monthly extra needed to pay off by that date.';

  @override
  String loansRequiredExtra(String monto) {
    return 'Required monthly extra: $monto';
  }

  @override
  String get loansMetaUnreachable => 'Not reachable with monthly extras.';

  @override
  String get loansApplyStrategy => 'Apply strategy';

  @override
  String get loansStrategyApplied => 'Strategy applied.';

  @override
  String get loansErrorStrategyMonto => 'Enter a valid amount.';

  @override
  String get loansNoImpact => 'No savings';

  @override
  String get loansMonthsUnit => 'months';

  @override
  String get loansSinResultados => 'No results';
}
