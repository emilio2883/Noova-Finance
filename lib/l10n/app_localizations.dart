import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Noova Finance'**
  String get appTitle;

  /// No description provided for @navConsumo.
  ///
  /// In es, this message translates to:
  /// **'Consumo'**
  String get navConsumo;

  /// No description provided for @navPresupuestos.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get navPresupuestos;

  /// No description provided for @navInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navInicio;

  /// No description provided for @navInicioLongPressHint.
  ///
  /// In es, this message translates to:
  /// **'Inicio (mantén para voz)'**
  String get navInicioLongPressHint;

  /// No description provided for @navMetas.
  ///
  /// In es, this message translates to:
  /// **'Metas'**
  String get navMetas;

  /// No description provided for @navAjustes.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navAjustes;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsGroupGeneral.
  ///
  /// In es, this message translates to:
  /// **'General'**
  String get settingsGroupGeneral;

  /// No description provided for @settingsGroupGeneralSub.
  ///
  /// In es, this message translates to:
  /// **'Gestión, búsqueda, seguridad y voz'**
  String get settingsGroupGeneralSub;

  /// No description provided for @settingsGroupApariencia.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsGroupApariencia;

  /// No description provided for @settingsGroupAparienciaSub.
  ///
  /// In es, this message translates to:
  /// **'Tema de la aplicación'**
  String get settingsGroupAparienciaSub;

  /// No description provided for @settingsGroupInversiones.
  ///
  /// In es, this message translates to:
  /// **'Inversiones/Portafolio'**
  String get settingsGroupInversiones;

  /// No description provided for @settingsGroupInversionesSub.
  ///
  /// In es, this message translates to:
  /// **'Portafolio y recordatorios de cuotas'**
  String get settingsGroupInversionesSub;

  /// No description provided for @settingsGroupDatos.
  ///
  /// In es, this message translates to:
  /// **'Datos y respaldos'**
  String get settingsGroupDatos;

  /// No description provided for @settingsGroupDatosSub.
  ///
  /// In es, this message translates to:
  /// **'Importar, exportar, respaldar y restaurar'**
  String get settingsGroupDatosSub;

  /// No description provided for @settingsGroupIdioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsGroupIdioma;

  /// No description provided for @settingsGroupIdiomaSub.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la aplicación'**
  String get settingsGroupIdiomaSub;

  /// No description provided for @settingsGroupAcerca.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get settingsGroupAcerca;

  /// No description provided for @settingsGroupAcercaSub.
  ///
  /// In es, this message translates to:
  /// **'Información y versión'**
  String get settingsGroupAcercaSub;

  /// No description provided for @langTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get langTitle;

  /// No description provided for @langDescription.
  ///
  /// In es, this message translates to:
  /// **'Elige el idioma de la aplicación.'**
  String get langDescription;

  /// No description provided for @langModeSystem.
  ///
  /// In es, this message translates to:
  /// **'Auto (seguir el sistema)'**
  String get langModeSystem;

  /// No description provided for @langModeSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get langModeSpanish;

  /// No description provided for @langModeEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get langModeEnglish;

  /// No description provided for @langHelper.
  ///
  /// In es, this message translates to:
  /// **'Con «Auto» la app usa el idioma del sistema; si no es español ni inglés, usa español.'**
  String get langHelper;

  /// No description provided for @dashViewAnalysisTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ver análisis'**
  String get dashViewAnalysisTooltip;

  /// No description provided for @dashLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tu dashboard.'**
  String get dashLoadError;

  /// No description provided for @dashSectionComparativas.
  ///
  /// In es, this message translates to:
  /// **'COMPARATIVOS'**
  String get dashSectionComparativas;

  /// No description provided for @dashSectionInsights.
  ///
  /// In es, this message translates to:
  /// **'INSIGHTS'**
  String get dashSectionInsights;

  /// No description provided for @dashSectionUpcoming.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMOS PAGOS (7 DÍAS)'**
  String get dashSectionUpcoming;

  /// No description provided for @dashGlobalBudget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto global'**
  String get dashGlobalBudget;

  /// No description provided for @dashGlobalBudgetUsed.
  ///
  /// In es, this message translates to:
  /// **'{pct}% del presupuesto usado'**
  String dashGlobalBudgetUsed(int pct);

  /// No description provided for @dashBudgetAlert.
  ///
  /// In es, this message translates to:
  /// **'{name}: {percent}% (límite {threshold}%)'**
  String dashBudgetAlert(String name, int percent, int threshold);

  /// No description provided for @dashGoalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Metas de ahorro'**
  String get dashGoalsTitle;

  /// No description provided for @dashGoalsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} metas'**
  String dashGoalsCount(int count);

  /// No description provided for @dashGoalsOf.
  ///
  /// In es, this message translates to:
  /// **'{saved} de {target}'**
  String dashGoalsOf(String saved, String target);

  /// No description provided for @dashGoalExceeded.
  ///
  /// In es, this message translates to:
  /// **'{name}: meta superada ({pct}%)'**
  String dashGoalExceeded(String name, int pct);

  /// No description provided for @dashGoalReached.
  ///
  /// In es, this message translates to:
  /// **'{name}: meta alcanzada (100%)'**
  String dashGoalReached(String name);

  /// No description provided for @dashGoalAlmost.
  ///
  /// In es, this message translates to:
  /// **'{name}: {pct}% (¡casi!)'**
  String dashGoalAlmost(String name, int pct);

  /// No description provided for @dashGoalProgress.
  ///
  /// In es, this message translates to:
  /// **'{name}: {pct}%'**
  String dashGoalProgress(String name, int pct);

  /// No description provided for @dashInvestments.
  ///
  /// In es, this message translates to:
  /// **'Inversiones'**
  String get dashInvestments;

  /// No description provided for @dashInvestmentValue.
  ///
  /// In es, this message translates to:
  /// **'Valor {value}'**
  String dashInvestmentValue(String value);

  /// No description provided for @dashInvestmentToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy {value}'**
  String dashInvestmentToday(String value);

  /// No description provided for @dashNetWorth.
  ///
  /// In es, this message translates to:
  /// **'Patrimonio neto'**
  String get dashNetWorth;

  /// No description provided for @dashCashInvestments.
  ///
  /// In es, this message translates to:
  /// **'Efectivo {cash} · Inversiones {inv}'**
  String dashCashInvestments(String cash, String inv);

  /// No description provided for @saldoDisponible.
  ///
  /// In es, this message translates to:
  /// **'DISPONIBLE PARA GASTAR'**
  String get saldoDisponible;

  /// No description provided for @saldoTotal.
  ///
  /// In es, this message translates to:
  /// **'Saldo total: {value}'**
  String saldoTotal(String value);

  /// No description provided for @saldoPending.
  ///
  /// In es, this message translates to:
  /// **'Comprometido esta quincena: {value}'**
  String saldoPending(String value);

  /// No description provided for @utilidadIngresos.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get utilidadIngresos;

  /// No description provided for @utilidadGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get utilidadGastos;

  /// No description provided for @utilidadUtilidad.
  ///
  /// In es, this message translates to:
  /// **'Utilidad'**
  String get utilidadUtilidad;

  /// No description provided for @utilidadAhorro.
  ///
  /// In es, this message translates to:
  /// **'Incluye ahorro en metas: {value}'**
  String utilidadAhorro(String value);

  /// No description provided for @quickAddBanner.
  ///
  /// In es, this message translates to:
  /// **'Dijiste: \"{text}\"'**
  String quickAddBanner(String text);

  /// No description provided for @quickAddExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get quickAddExpense;

  /// No description provided for @quickAddIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get quickAddIncome;

  /// No description provided for @quickAddDescLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get quickAddDescLabel;

  /// No description provided for @quickAddDescHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Supermercado, farmacia…'**
  String get quickAddDescHint;

  /// No description provided for @quickAddRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrente (cada mes)'**
  String get quickAddRecurring;

  /// No description provided for @quickAddRecurringSub.
  ///
  /// In es, this message translates to:
  /// **'Se generará automáticamente cada mes'**
  String get quickAddRecurringSub;

  /// No description provided for @quickAddSaveAndAnother.
  ///
  /// In es, this message translates to:
  /// **'Guardar y otro'**
  String get quickAddSaveAndAnother;

  /// No description provided for @quickAddSaveAndAnotherSub.
  ///
  /// In es, this message translates to:
  /// **'Mantén la ventana abierta para seguir registrando'**
  String get quickAddSaveAndAnotherSub;

  /// No description provided for @quickAddSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get quickAddSave;

  /// No description provided for @quickAddSavedNext.
  ///
  /// In es, this message translates to:
  /// **'Guardado. Registra el siguiente.'**
  String get quickAddSavedNext;

  /// No description provided for @amountHint.
  ///
  /// In es, this message translates to:
  /// **'0.00'**
  String get amountHint;

  /// No description provided for @amountPrefix.
  ///
  /// In es, this message translates to:
  /// **'\$ '**
  String get amountPrefix;

  /// No description provided for @categoryHint.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categoryHint;

  /// No description provided for @categoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin categorías'**
  String get categoryEmpty;

  /// No description provided for @categoryError.
  ///
  /// In es, this message translates to:
  /// **'Error: {e}'**
  String categoryError(String e);

  /// No description provided for @dateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get dateLabel;

  /// No description provided for @invLotSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Lotes'**
  String get invLotSectionTitle;

  /// No description provided for @invLotAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar lote'**
  String get invLotAdd;

  /// No description provided for @invLotEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar lote'**
  String get invLotEdit;

  /// No description provided for @invLotDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar lote'**
  String get invLotDelete;

  /// No description provided for @invLotEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay lotes. Agrega la primera compra.'**
  String get invLotEmpty;

  /// No description provided for @invLotDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar lote'**
  String get invLotDeleteConfirmTitle;

  /// No description provided for @invLotDeleteConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar este lote? El costo promedio se recalculará.'**
  String get invLotDeleteConfirmBody;

  /// No description provided for @invLotAdded.
  ///
  /// In es, this message translates to:
  /// **'Lote agregado'**
  String get invLotAdded;

  /// No description provided for @invLotUpdated.
  ///
  /// In es, this message translates to:
  /// **'Lote actualizado'**
  String get invLotUpdated;

  /// No description provided for @invLotDeleted.
  ///
  /// In es, this message translates to:
  /// **'Lote borrado'**
  String get invLotDeleted;

  /// No description provided for @invLotSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el lote.'**
  String get invLotSaveError;

  /// No description provided for @invLotDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get invLotDate;

  /// No description provided for @invLotChangeDate.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get invLotChangeDate;

  /// No description provided for @invLotQuantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get invLotQuantity;

  /// No description provided for @invLotPricePerShare.
  ///
  /// In es, this message translates to:
  /// **'Precio por acción'**
  String get invLotPricePerShare;

  /// No description provided for @invLotCommissionOptional.
  ///
  /// In es, this message translates to:
  /// **'Comisión (opcional)'**
  String get invLotCommissionOptional;

  /// No description provided for @invLotSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get invLotSave;

  /// No description provided for @invLotCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get invLotCancel;

  /// No description provided for @invLotErrorQuantity.
  ///
  /// In es, this message translates to:
  /// **'La cantidad debe ser mayor que 0.'**
  String get invLotErrorQuantity;

  /// No description provided for @invLotErrorPrice.
  ///
  /// In es, this message translates to:
  /// **'El precio no puede ser negativo.'**
  String get invLotErrorPrice;

  /// No description provided for @invLotErrorCommission.
  ///
  /// In es, this message translates to:
  /// **'La comisión no puede ser negativa.'**
  String get invLotErrorCommission;

  /// No description provided for @invLotSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Costo promedio ponderado'**
  String get invLotSummaryTitle;

  /// No description provided for @invLotSummaryTotalCost.
  ///
  /// In es, this message translates to:
  /// **'Costo total'**
  String get invLotSummaryTotalCost;

  /// No description provided for @invLotSummaryShares.
  ///
  /// In es, this message translates to:
  /// **'Acciones'**
  String get invLotSummaryShares;

  /// No description provided for @invLotSummaryAvgPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio promedio'**
  String get invLotSummaryAvgPrice;

  /// No description provided for @invLotManage.
  ///
  /// In es, this message translates to:
  /// **'Gestionar lotes'**
  String get invLotManage;

  /// No description provided for @invLotCount.
  ///
  /// In es, this message translates to:
  /// **'{count} lotes'**
  String invLotCount(int count);

  /// No description provided for @lockBiometricUnlock.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear con biometría'**
  String get lockBiometricUnlock;

  /// No description provided for @lockBiometricReason.
  ///
  /// In es, this message translates to:
  /// **'Desbloquea Noova Finance'**
  String get lockBiometricReason;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
