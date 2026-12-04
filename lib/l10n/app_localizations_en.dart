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
  String get dashSectionUpcoming => 'UPCOMING PAYMENTS (7 DAYS)';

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
}
