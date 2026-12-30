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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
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

  /// No description provided for @navNivel101.
  ///
  /// In es, this message translates to:
  /// **'Nivel 101'**
  String get navNivel101;

  /// No description provided for @navNivelPro.
  ///
  /// In es, this message translates to:
  /// **'Nivel Pro'**
  String get navNivelPro;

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
  /// **'PRÓXIMOS PAGOS (30 DÍAS)'**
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

  /// No description provided for @dashDebt.
  ///
  /// In es, this message translates to:
  /// **'Deuda'**
  String get dashDebt;

  /// No description provided for @dashDebtSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Saldo insoluto de préstamos activos'**
  String get dashDebtSubtitle;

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

  /// No description provided for @commonSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get commonDelete;

  /// No description provided for @commonRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get commonRemove;

  /// No description provided for @commonCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get commonCreate;

  /// No description provided for @commonSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get commonSearch;

  /// No description provided for @commonApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get commonApply;

  /// No description provided for @commonChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get commonChange;

  /// No description provided for @commonEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get commonEdit;

  /// No description provided for @commonClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get commonClose;

  /// No description provided for @commonClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get commonClear;

  /// No description provided for @commonBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get commonBack;

  /// No description provided for @commonAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get commonAdd;

  /// No description provided for @commonName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get commonName;

  /// No description provided for @commonAmount.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get commonAmount;

  /// No description provided for @commonType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get commonType;

  /// No description provided for @commonCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get commonCategory;

  /// No description provided for @commonSubcategory.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría'**
  String get commonSubcategory;

  /// No description provided for @commonDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get commonDescription;

  /// No description provided for @commonMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get commonMonthly;

  /// No description provided for @commonBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Quincenal'**
  String get commonBiweekly;

  /// No description provided for @commonExpense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get commonExpense;

  /// No description provided for @commonIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get commonIncome;

  /// No description provided for @commonActive.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get commonActive;

  /// No description provided for @commonYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get commonAll;

  /// No description provided for @appErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'Error: {e}'**
  String appErrorGeneric(String e);

  /// No description provided for @settingsAboutTitle.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAboutItemTitle.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Noova Finance'**
  String get settingsAboutItemTitle;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión 2.1.0 · 100% offline, datos locales'**
  String get settingsAboutVersion;

  /// No description provided for @settingsAboutBody.
  ///
  /// In es, this message translates to:
  /// **'Finanzas personales 100% offline. Tus datos nunca salen del dispositivo.'**
  String get settingsAboutBody;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacySub.
  ///
  /// In es, this message translates to:
  /// **'Cómo cuidamos tus datos'**
  String get settingsPrivacySub;

  /// No description provided for @settingsPrivacyOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir política completa'**
  String get settingsPrivacyOpen;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsAppearanceDarkMode.
  ///
  /// In es, this message translates to:
  /// **'Modo oscuro'**
  String get settingsAppearanceDarkMode;

  /// No description provided for @settingsAppearanceDarkModeSub.
  ///
  /// In es, this message translates to:
  /// **'Desactiva para modo claro'**
  String get settingsAppearanceDarkModeSub;

  /// No description provided for @settingsInvestmentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Inversiones y Portafolio'**
  String get settingsInvestmentsTitle;

  /// No description provided for @settingsInvestmentsShow.
  ///
  /// In es, this message translates to:
  /// **'Mostrar Inversiones y Portafolio en Inicio'**
  String get settingsInvestmentsShow;

  /// No description provided for @settingsInvestmentsShowSub.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas de portafolio y patrimonio neto'**
  String get settingsInvestmentsShowSub;

  /// No description provided for @settingsInvestmentsNavReminder.
  ///
  /// In es, this message translates to:
  /// **'Recordarme actualizar el valor de las cuotas'**
  String get settingsInvestmentsNavReminder;

  /// No description provided for @settingsInvestmentsNavReminderSub.
  ///
  /// In es, this message translates to:
  /// **'Aviso mensual para fondos (nav)'**
  String get settingsInvestmentsNavReminderSub;

  /// No description provided for @settingsInvestmentsPortfolio.
  ///
  /// In es, this message translates to:
  /// **'Abrir Inversiones y Portafolio'**
  String get settingsInvestmentsPortfolio;

  /// No description provided for @settingsInvestmentsPortfolioSub.
  ///
  /// In es, this message translates to:
  /// **'Portafolio, valor y rentabilidad'**
  String get settingsInvestmentsPortfolioSub;

  /// No description provided for @lockEnterPin.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu PIN'**
  String get lockEnterPin;

  /// No description provided for @lockWaitSeconds.
  ///
  /// In es, this message translates to:
  /// **'Espera {seconds} s'**
  String lockWaitSeconds(int seconds);

  /// No description provided for @lockVerifying.
  ///
  /// In es, this message translates to:
  /// **'Verificando…'**
  String get lockVerifying;

  /// No description provided for @lockTooManyAttempts.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Reintenta en {seconds} s'**
  String lockTooManyAttempts(int seconds);

  /// No description provided for @settingsDataPinReconfigureAfterRestore.
  ///
  /// In es, this message translates to:
  /// **'Reconfigura tu PIN tras restaurar'**
  String get settingsDataPinReconfigureAfterRestore;

  /// No description provided for @settingsDataTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos y respaldos'**
  String get settingsDataTitle;

  /// No description provided for @settingsDataSectionImportExport.
  ///
  /// In es, this message translates to:
  /// **'Importar/Exportar'**
  String get settingsDataSectionImportExport;

  /// No description provided for @settingsDataImportExcel.
  ///
  /// In es, this message translates to:
  /// **'Importar Excel'**
  String get settingsDataImportExcel;

  /// No description provided for @settingsDataImportExcelSub.
  ///
  /// In es, this message translates to:
  /// **'Cargar archivo Excel de tu Estado Financiero'**
  String get settingsDataImportExcelSub;

  /// No description provided for @settingsDataExportExcel.
  ///
  /// In es, this message translates to:
  /// **'Exportar a Excel'**
  String get settingsDataExportExcel;

  /// No description provided for @settingsDataExportExcelSub.
  ///
  /// In es, this message translates to:
  /// **'Guardar .xlsx en el dispositivo y abrir con Excel'**
  String get settingsDataExportExcelSub;

  /// No description provided for @settingsDataExportCsv.
  ///
  /// In es, this message translates to:
  /// **'Exportar CSV'**
  String get settingsDataExportCsv;

  /// No description provided for @settingsDataExportCsvSub.
  ///
  /// In es, this message translates to:
  /// **'Transacciones en .csv (abre en Excel)'**
  String get settingsDataExportCsvSub;

  /// No description provided for @settingsDataExportPdf.
  ///
  /// In es, this message translates to:
  /// **'Exportar PDF (reporte)'**
  String get settingsDataExportPdf;

  /// No description provided for @settingsDataExportPdfSub.
  ///
  /// In es, this message translates to:
  /// **'Reporte resumido del mes por categoría'**
  String get settingsDataExportPdfSub;

  /// No description provided for @settingsDataSectionBackup.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad'**
  String get settingsDataSectionBackup;

  /// No description provided for @settingsDataBackupTitle.
  ///
  /// In es, this message translates to:
  /// **'Respaldar datos'**
  String get settingsDataBackupTitle;

  /// No description provided for @settingsDataBackupSub.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad local (.noova)'**
  String get settingsDataBackupSub;

  /// No description provided for @settingsDataRestoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurar datos'**
  String get settingsDataRestoreTitle;

  /// No description provided for @settingsDataRestoreSub.
  ///
  /// In es, this message translates to:
  /// **'Recuperar desde un respaldo .noova'**
  String get settingsDataRestoreSub;

  /// No description provided for @settingsDataSectionDanger.
  ///
  /// In es, this message translates to:
  /// **'Zona de peligro'**
  String get settingsDataSectionDanger;

  /// No description provided for @settingsDataResetTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar todos los datos'**
  String get settingsDataResetTitle;

  /// No description provided for @settingsDataResetSub.
  ///
  /// In es, this message translates to:
  /// **'Deja la app en cero: datos, categorías, metas y nombre'**
  String get settingsDataResetSub;

  /// No description provided for @settingsDataExportReadyTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportación lista'**
  String get settingsDataExportReadyTitle;

  /// No description provided for @settingsDataFileSaved.
  ///
  /// In es, this message translates to:
  /// **'Archivo guardado en:\n{path}'**
  String settingsDataFileSaved(String path);

  /// No description provided for @settingsDataOpenButton.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get settingsDataOpenButton;

  /// No description provided for @settingsDataShareButton.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get settingsDataShareButton;

  /// No description provided for @settingsDataShareBackupText.
  ///
  /// In es, this message translates to:
  /// **'Respaldo Noova Finance'**
  String get settingsDataShareBackupText;

  /// No description provided for @settingsDataErrorExport.
  ///
  /// In es, this message translates to:
  /// **'Error al exportar: {e}'**
  String settingsDataErrorExport(String e);

  /// No description provided for @settingsDataResetBody.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán TODOS los datos: transacciones, categorías y subcategorías, presupuestos, metas y aportes, recurrentes, suscripciones e historial de importaciones. También se restablece tu nombre y perfil, y se reinicia el onboarding. La app quedará como nueva. Esta acción no se puede deshacer.'**
  String get settingsDataResetBody;

  /// No description provided for @settingsDataResetConfirm.
  ///
  /// In es, this message translates to:
  /// **'Borrar todo'**
  String get settingsDataResetConfirm;

  /// No description provided for @settingsDataResetDone.
  ///
  /// In es, this message translates to:
  /// **'App restablecida: todos los datos fueron eliminados'**
  String get settingsDataResetDone;

  /// No description provided for @settingsDataPickRangeHelp.
  ///
  /// In es, this message translates to:
  /// **'Elige el rango de meses a exportar'**
  String get settingsDataPickRangeHelp;

  /// No description provided for @settingsDataCsvGenerated.
  ///
  /// In es, this message translates to:
  /// **'CSV generado: {name}'**
  String settingsDataCsvGenerated(String name);

  /// No description provided for @settingsDataErrorExportCsv.
  ///
  /// In es, this message translates to:
  /// **'Error al exportar CSV: {e}'**
  String settingsDataErrorExportCsv(String e);

  /// No description provided for @settingsDataPdfGenerated.
  ///
  /// In es, this message translates to:
  /// **'PDF generado: {name}'**
  String settingsDataPdfGenerated(String name);

  /// No description provided for @settingsDataErrorExportPdf.
  ///
  /// In es, this message translates to:
  /// **'Error al exportar PDF: {e}'**
  String settingsDataErrorExportPdf(String e);

  /// No description provided for @settingsDataBackupCreated.
  ///
  /// In es, this message translates to:
  /// **'Respaldo creado: {name}'**
  String settingsDataBackupCreated(String name);

  /// No description provided for @settingsDataErrorBackup.
  ///
  /// In es, this message translates to:
  /// **'Error al respaldar: {e}'**
  String settingsDataErrorBackup(String e);

  /// No description provided for @settingsDataRestoreBody.
  ///
  /// In es, this message translates to:
  /// **'Esto reemplazará TODOS los datos actuales con el contenido del respaldo. ¿Continuar?'**
  String get settingsDataRestoreBody;

  /// No description provided for @settingsDataRestoreConfirm.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get settingsDataRestoreConfirm;

  /// No description provided for @settingsDataReadFileError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el archivo seleccionado'**
  String get settingsDataReadFileError;

  /// No description provided for @settingsDataRestoreDone.
  ///
  /// In es, this message translates to:
  /// **'Datos restaurados'**
  String get settingsDataRestoreDone;

  /// No description provided for @settingsDataErrorRestore.
  ///
  /// In es, this message translates to:
  /// **'Error al restaurar: {e}'**
  String settingsDataErrorRestore(String e);

  /// No description provided for @settingsDataNoBackups.
  ///
  /// In es, this message translates to:
  /// **'Sin respaldos aún'**
  String get settingsDataNoBackups;

  /// No description provided for @settingsDataLastBackupToday.
  ///
  /// In es, this message translates to:
  /// **'Último respaldo: hoy'**
  String get settingsDataLastBackupToday;

  /// No description provided for @settingsDataLastBackupDays.
  ///
  /// In es, this message translates to:
  /// **'Último respaldo: hace {days} día(s)'**
  String settingsDataLastBackupDays(int days);

  /// No description provided for @settingsDataSectionTests.
  ///
  /// In es, this message translates to:
  /// **'PRUEBAS'**
  String get settingsDataSectionTests;

  /// No description provided for @settingsDataSampleLoadTitle.
  ///
  /// In es, this message translates to:
  /// **'Cargar datos de ejemplo'**
  String get settingsDataSampleLoadTitle;

  /// No description provided for @settingsDataSampleLoadSub.
  ///
  /// In es, this message translates to:
  /// **'Rellena la app con datos de prueba (para tester)'**
  String get settingsDataSampleLoadSub;

  /// No description provided for @settingsDataSampleClearTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar datos de ejemplo'**
  String get settingsDataSampleClearTitle;

  /// No description provided for @settingsDataSampleClearSub.
  ///
  /// In es, this message translates to:
  /// **'Quita los datos de prueba sin rehacer el onboarding'**
  String get settingsDataSampleClearSub;

  /// No description provided for @settingsDataPrivacyNote.
  ///
  /// In es, this message translates to:
  /// **'Tus datos se guardan solo en tu dispositivo y no se envían a ningún servidor.'**
  String get settingsDataPrivacyNote;

  /// No description provided for @settingsDataSampleLoadConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se agregarán categorías, movimientos, presupuestos, metas, suscripciones e inversiones de ejemplo. Úsalo en una instalación de prueba. ¿Continuar?'**
  String get settingsDataSampleLoadConfirmBody;

  /// No description provided for @settingsDataSampleLoadButton.
  ///
  /// In es, this message translates to:
  /// **'Cargar'**
  String get settingsDataSampleLoadButton;

  /// No description provided for @settingsDataSampleClearConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán TODOS los datos de prueba (movimientos, categorías, presupuestos, metas, suscripciones e inversiones). Tu perfil, PIN y preferencias se conservan y NO tendrás que rehacer el onboarding. ¿Continuar?'**
  String get settingsDataSampleClearConfirmBody;

  /// No description provided for @settingsDataSampleClearButton.
  ///
  /// In es, this message translates to:
  /// **'Borrar ejemplos'**
  String get settingsDataSampleClearButton;

  /// No description provided for @settingsDataSampleLoaded.
  ///
  /// In es, this message translates to:
  /// **'Datos de ejemplo cargados ✓'**
  String get settingsDataSampleLoaded;

  /// No description provided for @settingsDataSampleAlready.
  ///
  /// In es, this message translates to:
  /// **'Ya existen datos de ejemplo; no se duplicaron.'**
  String get settingsDataSampleAlready;

  /// No description provided for @settingsDataSampleErrorLoad.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar ejemplos: {e}'**
  String settingsDataSampleErrorLoad(String e);

  /// No description provided for @settingsDataSampleCleared.
  ///
  /// In es, this message translates to:
  /// **'Datos de ejemplo eliminados ✓'**
  String get settingsDataSampleCleared;

  /// No description provided for @settingsDataSampleErrorClear.
  ///
  /// In es, this message translates to:
  /// **'Error al borrar ejemplos: {e}'**
  String settingsDataSampleErrorClear(String e);

  /// No description provided for @settingsGeneralTitle.
  ///
  /// In es, this message translates to:
  /// **'General'**
  String get settingsGeneralTitle;

  /// No description provided for @settingsGeneralSectionManagement.
  ///
  /// In es, this message translates to:
  /// **'Gestión'**
  String get settingsGeneralSectionManagement;

  /// No description provided for @settingsGeneralCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get settingsGeneralCategories;

  /// No description provided for @settingsGeneralCategoriesSub.
  ///
  /// In es, this message translates to:
  /// **'Principales y subcategorías'**
  String get settingsGeneralCategoriesSub;

  /// No description provided for @settingsGeneralBudgets.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get settingsGeneralBudgets;

  /// No description provided for @settingsGeneralBudgetsSub.
  ///
  /// In es, this message translates to:
  /// **'Límites por subcategoría'**
  String get settingsGeneralBudgetsSub;

  /// No description provided for @settingsGeneralRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrentes'**
  String get settingsGeneralRecurring;

  /// No description provided for @settingsGeneralRecurringSub.
  ///
  /// In es, this message translates to:
  /// **'Movimientos automáticos y próximos pagos'**
  String get settingsGeneralRecurringSub;

  /// No description provided for @settingsGeneralSubscriptions.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones'**
  String get settingsGeneralSubscriptions;

  /// No description provided for @settingsGeneralSubscriptionsSub.
  ///
  /// In es, this message translates to:
  /// **'Total mensual/anual y recordatorios de cobro'**
  String get settingsGeneralSubscriptionsSub;

  /// No description provided for @settingsGeneralSectionSearch.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda'**
  String get settingsGeneralSectionSearch;

  /// No description provided for @settingsGeneralSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar movimientos'**
  String get settingsGeneralSearch;

  /// No description provided for @settingsGeneralSearchSub.
  ///
  /// In es, this message translates to:
  /// **'Filtros por texto, categoría, fecha e importe'**
  String get settingsGeneralSearchSub;

  /// No description provided for @settingsGeneralSectionVoice.
  ///
  /// In es, this message translates to:
  /// **'Voz'**
  String get settingsGeneralSectionVoice;

  /// No description provided for @settingsGeneralSecurity.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get settingsGeneralSecurity;

  /// No description provided for @settingsGeneralPinSub.
  ///
  /// In es, this message translates to:
  /// **'PIN de acceso'**
  String get settingsGeneralPinSub;

  /// No description provided for @settingsGeneralVoiceTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro por voz'**
  String get settingsGeneralVoiceTitle;

  /// No description provided for @settingsGeneralVoiceSub.
  ///
  /// In es, this message translates to:
  /// **'Dicta una transacción y confírmala'**
  String get settingsGeneralVoiceSub;

  /// No description provided for @settingsGeneralVoiceTest.
  ///
  /// In es, this message translates to:
  /// **'Probar registro por voz'**
  String get settingsGeneralVoiceTest;

  /// No description provided for @settingsBiometricTitle.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear con biometría'**
  String get settingsBiometricTitle;

  /// No description provided for @settingsBiometricSub.
  ///
  /// In es, this message translates to:
  /// **'Huella o rostro para desbloquear'**
  String get settingsBiometricSub;

  /// No description provided for @settingsBiometricNeedsPin.
  ///
  /// In es, this message translates to:
  /// **'Configura un PIN primero'**
  String get settingsBiometricNeedsPin;

  /// No description provided for @settingsBiometricUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo no admite biometría'**
  String get settingsBiometricUnsupported;

  /// No description provided for @settingsBiometricNotEnrolled.
  ///
  /// In es, this message translates to:
  /// **'Añade una huella o rostro en los ajustes del sistema'**
  String get settingsBiometricNotEnrolled;

  /// No description provided for @settingsBiometricActivateReason.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu identidad para activar la biometría'**
  String get settingsBiometricActivateReason;

  /// No description provided for @settingsBiometricEnableFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo activar la biometría'**
  String get settingsBiometricEnableFailed;

  /// No description provided for @pinCurrent.
  ///
  /// In es, this message translates to:
  /// **'PIN actual'**
  String get pinCurrent;

  /// No description provided for @pinNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo PIN'**
  String get pinNew;

  /// No description provided for @pinContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get pinContinue;

  /// No description provided for @pinIncorrect.
  ///
  /// In es, this message translates to:
  /// **'PIN incorrecto'**
  String get pinIncorrect;

  /// No description provided for @pinConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar PIN'**
  String get pinConfirm;

  /// No description provided for @pinMismatch.
  ///
  /// In es, this message translates to:
  /// **'Los PIN no coinciden'**
  String get pinMismatch;

  /// No description provided for @pinSaved.
  ///
  /// In es, this message translates to:
  /// **'PIN guardado'**
  String get pinSaved;

  /// No description provided for @pinLabel.
  ///
  /// In es, this message translates to:
  /// **'PIN (4-6 dígitos)'**
  String get pinLabel;

  /// No description provided for @pinTitle.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get pinTitle;

  /// No description provided for @pinHasPin.
  ///
  /// In es, this message translates to:
  /// **'Tienes un PIN configurado.'**
  String get pinHasPin;

  /// No description provided for @pinNoPin.
  ///
  /// In es, this message translates to:
  /// **'Configura un PIN para bloquear la app.'**
  String get pinNoPin;

  /// No description provided for @pinChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PIN'**
  String get pinChange;

  /// No description provided for @pinRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar PIN'**
  String get pinRemove;

  /// No description provided for @pinConfigure.
  ///
  /// In es, this message translates to:
  /// **'Configurar PIN'**
  String get pinConfigure;

  /// No description provided for @onboardWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a Noova Finance'**
  String get onboardWelcomeTitle;

  /// No description provided for @onboardWelcomeBody.
  ///
  /// In es, this message translates to:
  /// **'Controla tus finanzas personales, 100% offline. Registra gastos en segundos y entiende tu dinero por quincena, mes y año.'**
  String get onboardWelcomeBody;

  /// No description provided for @onboardStart.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get onboardStart;

  /// No description provided for @onboardHowToStartTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres empezar?'**
  String get onboardHowToStartTitle;

  /// No description provided for @onboardHowToStartBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes importar tu Excel de finanzas o comenzar desde cero y crear tus categorías.'**
  String get onboardHowToStartBody;

  /// No description provided for @onboardImportExcel.
  ///
  /// In es, this message translates to:
  /// **'Importar mi Excel'**
  String get onboardImportExcel;

  /// No description provided for @onboardStartFromScratch.
  ///
  /// In es, this message translates to:
  /// **'Empezar de cero'**
  String get onboardStartFromScratch;

  /// No description provided for @onboardProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil (opcional)'**
  String get onboardProfileTitle;

  /// No description provided for @onboardProfileBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu nombre y foto para personalizar el saludo en Inicio. Puedes cambiarlo luego tocando tu avatar.'**
  String get onboardProfileBody;

  /// No description provided for @onboardNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get onboardNameLabel;

  /// No description provided for @onboardContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get onboardContinue;

  /// No description provided for @onboardSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir por ahora'**
  String get onboardSkip;

  /// No description provided for @onboardProtectTitle.
  ///
  /// In es, this message translates to:
  /// **'Protege tu app (opcional)'**
  String get onboardProtectTitle;

  /// No description provided for @onboardProtectBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes activar un PIN o biometría más tarde en Ajustes → Seguridad. Tus datos se guardan solo en tu dispositivo.'**
  String get onboardProtectBody;

  /// No description provided for @onboardDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get onboardDone;

  /// No description provided for @onboardReadyTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Estás listo!'**
  String get onboardReadyTitle;

  /// No description provided for @onboardReadyBody.
  ///
  /// In es, this message translates to:
  /// **'¿Deseas cargar datos de ejemplo para ver todo el valor de la app? Si no, empezarás a cargar tus datos manualmente.'**
  String get onboardReadyBody;

  /// No description provided for @onboardManualStart.
  ///
  /// In es, this message translates to:
  /// **'Comenzar manual'**
  String get onboardManualStart;

  /// No description provided for @onboardLoadSample.
  ///
  /// In es, this message translates to:
  /// **'Cargar datos de ejemplo'**
  String get onboardLoadSample;

  /// No description provided for @onboardFeaturesTitle.
  ///
  /// In es, this message translates to:
  /// **'Todo lo que puedes hacer'**
  String get onboardFeaturesTitle;

  /// No description provided for @onboardFeaturesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Herramientas pensadas para tus finanzas personales.'**
  String get onboardFeaturesSubtitle;

  /// No description provided for @importTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar Excel'**
  String get importTitle;

  /// No description provided for @importIntroBody.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu archivo Excel de finanzas. Puedes importar varios archivos; cada importación queda registrada y no duplica datos del mismo archivo.'**
  String get importIntroBody;

  /// No description provided for @importImporting.
  ///
  /// In es, this message translates to:
  /// **'Importando…'**
  String get importImporting;

  /// No description provided for @importSelectFile.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar archivo'**
  String get importSelectFile;

  /// No description provided for @importCompleted.
  ///
  /// In es, this message translates to:
  /// **'Importación completada'**
  String get importCompleted;

  /// No description provided for @importFileLabel.
  ///
  /// In es, this message translates to:
  /// **'Archivo: {name}'**
  String importFileLabel(String name);

  /// No description provided for @importTransactionsImported.
  ///
  /// In es, this message translates to:
  /// **'Transacciones importadas: {count}'**
  String importTransactionsImported(int count);

  /// No description provided for @importDuplicatesSkipped.
  ///
  /// In es, this message translates to:
  /// **'Duplicados omitidos: {count}'**
  String importDuplicatesSkipped(int count);

  /// No description provided for @importUnknownRows.
  ///
  /// In es, this message translates to:
  /// **'Filas no reconocidas: {rows}'**
  String importUnknownRows(String rows);

  /// No description provided for @importBackToSettings.
  ///
  /// In es, this message translates to:
  /// **'Volver a Ajustes'**
  String get importBackToSettings;

  /// No description provided for @importError.
  ///
  /// In es, this message translates to:
  /// **'Error al importar: {error}'**
  String importError(String error);

  /// No description provided for @importHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'HISTORIAL DE IMPORTACIONES'**
  String get importHistoryTitle;

  /// No description provided for @importNoImports.
  ///
  /// In es, this message translates to:
  /// **'Aún no has importado archivos.'**
  String get importNoImports;

  /// No description provided for @importRecordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{date} · {imported} importadas · {skipped} duplicadas'**
  String importRecordSubtitle(String date, int imported, int skipped);

  /// No description provided for @importDeleteHistoryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Borrar del historial'**
  String get importDeleteHistoryTooltip;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar en descripciones…'**
  String get searchHint;

  /// No description provided for @searchCategoriesCount.
  ///
  /// In es, this message translates to:
  /// **'Categorías ({count})'**
  String searchCategoriesCount(int count);

  /// No description provided for @searchOnlyRecurring.
  ///
  /// In es, this message translates to:
  /// **'Solo recurrentes'**
  String get searchOnlyRecurring;

  /// No description provided for @searchDatesLabel.
  ///
  /// In es, this message translates to:
  /// **'Fechas'**
  String get searchDatesLabel;

  /// No description provided for @searchAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get searchAmountLabel;

  /// No description provided for @searchSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 movimiento · Ingresos {income} · Gastos {expense}} other{{count} movimientos · Ingresos {income} · Gastos {expense}}}'**
  String searchSummary(int count, String income, String expense);

  /// No description provided for @searchNoResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get searchNoResults;

  /// No description provided for @searchNoResultsHint.
  ///
  /// In es, this message translates to:
  /// **'Ajusta los filtros o busca otro término.'**
  String get searchNoResultsHint;

  /// No description provided for @searchLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar los resultados.'**
  String get searchLoadError;

  /// No description provided for @searchNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get searchNoCategory;

  /// No description provided for @searchRecurring.
  ///
  /// In es, this message translates to:
  /// **'recurrente'**
  String get searchRecurring;

  /// No description provided for @searchAmountRange.
  ///
  /// In es, this message translates to:
  /// **'Rango de importe'**
  String get searchAmountRange;

  /// No description provided for @searchMin.
  ///
  /// In es, this message translates to:
  /// **'Mínimo'**
  String get searchMin;

  /// No description provided for @searchMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get searchMax;

  /// No description provided for @subsPaymentScheduled.
  ///
  /// In es, this message translates to:
  /// **'Pago programado'**
  String get subsPaymentScheduled;

  /// No description provided for @subsFallbackLabel.
  ///
  /// In es, this message translates to:
  /// **'Suscripción'**
  String get subsFallbackLabel;

  /// No description provided for @subsCharge.
  ///
  /// In es, this message translates to:
  /// **'Cargo'**
  String get subsCharge;

  /// No description provided for @subsTitle.
  ///
  /// In es, this message translates to:
  /// **'Suscripciones'**
  String get subsTitle;

  /// No description provided for @subsNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva suscripción'**
  String get subsNew;

  /// No description provided for @subsTotalMonthly.
  ///
  /// In es, this message translates to:
  /// **'Total mensual'**
  String get subsTotalMonthly;

  /// No description provided for @subsAnnualProjection.
  ///
  /// In es, this message translates to:
  /// **'Proyección anual'**
  String get subsAnnualProjection;

  /// No description provided for @subsPossibleDuplicates.
  ///
  /// In es, this message translates to:
  /// **'Posibles duplicadas: {names}'**
  String subsPossibleDuplicates(String names);

  /// No description provided for @subsListHeader.
  ///
  /// In es, this message translates to:
  /// **'SUSCRIPCIONES ({count})'**
  String subsListHeader(int count);

  /// No description provided for @subsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin suscripciones'**
  String get subsEmptyTitle;

  /// No description provided for @subsEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Agrega tus servicios recurrentes para ver su costo real.'**
  String get subsEmptyMessage;

  /// No description provided for @subsDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar suscripción'**
  String get subsDeleteTitle;

  /// No description provided for @subsDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta suscripción?'**
  String get subsDeleteConfirm;

  /// No description provided for @subsDeleteButton.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get subsDeleteButton;

  /// No description provided for @subsNoNext.
  ///
  /// In es, this message translates to:
  /// **'Sin próxima'**
  String get subsNoNext;

  /// No description provided for @subsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{category} · {freq} · Próx: {next}'**
  String subsSubtitle(String category, String freq, String next);

  /// No description provided for @subsReminderSuffix.
  ///
  /// In es, this message translates to:
  /// **' · aviso {days}d antes'**
  String subsReminderSuffix(int days);

  /// No description provided for @subsPausedSuffix.
  ///
  /// In es, this message translates to:
  /// **' · PAUSADA'**
  String get subsPausedSuffix;

  /// No description provided for @voiceNewSubcategory.
  ///
  /// In es, this message translates to:
  /// **'Nueva subcategoría'**
  String get voiceNewSubcategory;

  /// No description provided for @voiceNewCategory.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get voiceNewCategory;

  /// No description provided for @voiceParentCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría principal'**
  String get voiceParentCategory;

  /// No description provided for @voiceSubcategoryCreated.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría creada'**
  String get voiceSubcategoryCreated;

  /// No description provided for @voiceCategoryCreated.
  ///
  /// In es, this message translates to:
  /// **'Categoría creada'**
  String get voiceCategoryCreated;

  /// No description provided for @voiceFirstCreateExpenseCategory.
  ///
  /// In es, this message translates to:
  /// **'Primero crea una categoría de gasto.'**
  String get voiceFirstCreateExpenseCategory;

  /// No description provided for @voiceNewBudget.
  ///
  /// In es, this message translates to:
  /// **'Nuevo presupuesto'**
  String get voiceNewBudget;

  /// No description provided for @voicePeriodBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Por quincena'**
  String get voicePeriodBiweekly;

  /// No description provided for @voicePeriodRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get voicePeriodRecurring;

  /// No description provided for @voiceBudgetSaved.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto guardado'**
  String get voiceBudgetSaved;

  /// No description provided for @voiceNewGoal.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get voiceNewGoal;

  /// No description provided for @voiceGoalName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la meta'**
  String get voiceGoalName;

  /// No description provided for @voiceGoalTarget.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get voiceGoalTarget;

  /// No description provided for @voicePeriodManual.
  ///
  /// In es, this message translates to:
  /// **'Manual'**
  String get voicePeriodManual;

  /// No description provided for @voiceGoalCreated.
  ///
  /// In es, this message translates to:
  /// **'Meta creada'**
  String get voiceGoalCreated;

  /// No description provided for @voiceMicDenied.
  ///
  /// In es, this message translates to:
  /// **'Permiso de micrófono denegado. Actívalo en Ajustes del sistema para usar la voz.'**
  String get voiceMicDenied;

  /// No description provided for @voiceError.
  ///
  /// In es, this message translates to:
  /// **'Error de voz: {message}'**
  String voiceError(String message);

  /// No description provided for @voiceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El reconocimiento de voz no está disponible en este dispositivo.'**
  String get voiceUnavailable;

  /// No description provided for @voiceNothingHeard.
  ///
  /// In es, this message translates to:
  /// **'No se escuchó nada. Intenta de nuevo.'**
  String get voiceNothingHeard;

  /// No description provided for @voiceAmountNotUnderstood.
  ///
  /// In es, this message translates to:
  /// **'No entendí el monto, intenta otra vez.'**
  String get voiceAmountNotUnderstood;

  /// No description provided for @voiceTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro por voz'**
  String get voiceTitle;

  /// No description provided for @voiceHint.
  ///
  /// In es, this message translates to:
  /// **'Di algo como “gasté 20.50 en supermercado”.'**
  String get voiceHint;

  /// No description provided for @voiceListening.
  ///
  /// In es, this message translates to:
  /// **'Escuchando…'**
  String get voiceListening;

  /// No description provided for @voiceStop.
  ///
  /// In es, this message translates to:
  /// **'Detener'**
  String get voiceStop;

  /// No description provided for @txnDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar transacción'**
  String get txnDeleteTitle;

  /// No description provided for @txnDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que deseas eliminar esta transacción?'**
  String get txnDeleteConfirm;

  /// No description provided for @txnTitle.
  ///
  /// In es, this message translates to:
  /// **'Transacción'**
  String get txnTitle;

  /// No description provided for @txnRecurringHint.
  ///
  /// In es, this message translates to:
  /// **'Recurrente mensual · cambiar el monto actualiza la regla automática'**
  String get txnRecurringHint;

  /// No description provided for @txnMakeRecurring.
  ///
  /// In es, this message translates to:
  /// **'Definir como recurrente'**
  String get txnMakeRecurring;

  /// No description provided for @txnMakeRecurringSub.
  ///
  /// In es, this message translates to:
  /// **'Crea una regla a partir de este movimiento'**
  String get txnMakeRecurringSub;

  /// No description provided for @txnSalaryDeductionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Deducciones de ley'**
  String get txnSalaryDeductionsTitle;

  /// No description provided for @txnSalaryDeductionsSub.
  ///
  /// In es, this message translates to:
  /// **'Ajusta ISR, Seguro Social y Seguro Educativo de este salario.'**
  String get txnSalaryDeductionsSub;

  /// No description provided for @txnSalaryIsr.
  ///
  /// In es, this message translates to:
  /// **'ISR'**
  String get txnSalaryIsr;

  /// No description provided for @txnSalarySocialSecurity.
  ///
  /// In es, this message translates to:
  /// **'Seguro Social'**
  String get txnSalarySocialSecurity;

  /// No description provided for @txnSalaryEducation.
  ///
  /// In es, this message translates to:
  /// **'Seguro Educativo'**
  String get txnSalaryEducation;

  /// No description provided for @txnSalaryNet.
  ///
  /// In es, this message translates to:
  /// **'Neto estimado: {amount}'**
  String txnSalaryNet(Object amount);

  /// No description provided for @txnRecurringCreated.
  ///
  /// In es, this message translates to:
  /// **'Recurrente creado y vinculado'**
  String get txnRecurringCreated;

  /// No description provided for @txnSaveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get txnSaveChanges;

  /// No description provided for @profileGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}!'**
  String profileGreeting(String name);

  /// No description provided for @profileYou.
  ///
  /// In es, this message translates to:
  /// **'tú'**
  String get profileYou;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil'**
  String get profileTitle;

  /// No description provided for @profileNamePrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te llamas?'**
  String get profileNamePrompt;

  /// No description provided for @profileChangePhoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get profileChangePhoto;

  /// No description provided for @periodQuincena.
  ///
  /// In es, this message translates to:
  /// **'Quincena'**
  String get periodQuincena;

  /// No description provided for @periodMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get periodYear;

  /// No description provided for @periodYearLabel.
  ///
  /// In es, this message translates to:
  /// **'Año {year}'**
  String periodYearLabel(String year);

  /// No description provided for @periodPrev.
  ///
  /// In es, this message translates to:
  /// **'Periodo anterior'**
  String get periodPrev;

  /// No description provided for @periodNext.
  ///
  /// In es, this message translates to:
  /// **'Periodo siguiente'**
  String get periodNext;

  /// No description provided for @errorStateDefault.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal.'**
  String get errorStateDefault;

  /// No description provided for @errorStateRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get errorStateRetry;

  /// No description provided for @fabAddMove.
  ///
  /// In es, this message translates to:
  /// **'Agregar movimiento (mantén presionado para mover)'**
  String get fabAddMove;

  /// No description provided for @categoriesNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get categoriesNewTitle;

  /// No description provided for @categoriesIsGroup.
  ///
  /// In es, this message translates to:
  /// **'Es categoría principal'**
  String get categoriesIsGroup;

  /// No description provided for @categoriesIsGroupSub.
  ///
  /// In es, this message translates to:
  /// **'Agrupa subcategorías'**
  String get categoriesIsGroupSub;

  /// No description provided for @categoriesParentLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría principal'**
  String get categoriesParentLabel;

  /// No description provided for @categoriesNoParent.
  ///
  /// In es, this message translates to:
  /// **'Sin principal'**
  String get categoriesNoParent;

  /// No description provided for @categoriesRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get categoriesRename;

  /// No description provided for @categoriesMoveTitle.
  ///
  /// In es, this message translates to:
  /// **'Mover \"{name}\"'**
  String categoriesMoveTitle(String name);

  /// No description provided for @categoriesNoParentTop.
  ///
  /// In es, this message translates to:
  /// **'Sin principal (nivel superior)'**
  String get categoriesNoParentTop;

  /// No description provided for @categoriesDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar categoría'**
  String get categoriesDeleteTitle;

  /// No description provided for @categoriesDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"? Las transacciones existentes conservarán su registro.'**
  String categoriesDeleteConfirm(String name);

  /// No description provided for @categoriesMoveTo.
  ///
  /// In es, this message translates to:
  /// **'Mover a...'**
  String get categoriesMoveTo;

  /// No description provided for @categoriesHide.
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get categoriesHide;

  /// No description provided for @categoriesShow.
  ///
  /// In es, this message translates to:
  /// **'Mostrar'**
  String get categoriesShow;

  /// No description provided for @categoriesUnfavorite.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get categoriesUnfavorite;

  /// No description provided for @categoriesFavorite.
  ///
  /// In es, this message translates to:
  /// **'Marcar favorito'**
  String get categoriesFavorite;

  /// No description provided for @categoriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubcount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 subcategoría} other{{count} subcategorías}}'**
  String categoriesSubcount(int count);

  /// No description provided for @categoriesVariable.
  ///
  /// In es, this message translates to:
  /// **'Variable'**
  String get categoriesVariable;

  /// No description provided for @categoriesFixed.
  ///
  /// In es, this message translates to:
  /// **'Fija'**
  String get categoriesFixed;

  /// No description provided for @categoriesEmptySub.
  ///
  /// In es, this message translates to:
  /// **'Sin subcategorías. Agrega una con +'**
  String get categoriesEmptySub;

  /// No description provided for @budgetNeedCategory.
  ///
  /// In es, this message translates to:
  /// **'Primero crea una categoría principal en Ajustes > Categorías.'**
  String get budgetNeedCategory;

  /// No description provided for @budgetNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo presupuesto'**
  String get budgetNewTitle;

  /// No description provided for @budgetEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar presupuesto'**
  String get budgetEditTitle;

  /// No description provided for @budgetCategoryPrincipal.
  ///
  /// In es, this message translates to:
  /// **'Categoría (principal)'**
  String get budgetCategoryPrincipal;

  /// No description provided for @budgetSelectCategory.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la categoría'**
  String get budgetSelectCategory;

  /// No description provided for @budgetNewCategory.
  ///
  /// In es, this message translates to:
  /// **'＋ Nueva categoría…'**
  String get budgetNewCategory;

  /// No description provided for @budgetNewPrincipalCategory.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría principal'**
  String get budgetNewPrincipalCategory;

  /// No description provided for @budgetSelectSubcategory.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la subcategoría'**
  String get budgetSelectSubcategory;

  /// No description provided for @budgetNewSubcategory.
  ///
  /// In es, this message translates to:
  /// **'＋ Nueva subcategoría…'**
  String get budgetNewSubcategory;

  /// No description provided for @budgetNewSubcategoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva subcategoría'**
  String get budgetNewSubcategoryTitle;

  /// No description provided for @budgetPeriod.
  ///
  /// In es, this message translates to:
  /// **'Periodo'**
  String get budgetPeriod;

  /// No description provided for @budgetPerBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Por quincena'**
  String get budgetPerBiweekly;

  /// No description provided for @budgetRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get budgetRecurring;

  /// No description provided for @budgetAmount.
  ///
  /// In es, this message translates to:
  /// **'Monto del presupuesto'**
  String get budgetAmount;

  /// No description provided for @budgetAlertLimit.
  ///
  /// In es, this message translates to:
  /// **'Límite de alerta (%)'**
  String get budgetAlertLimit;

  /// No description provided for @budgetTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budgetTitle;

  /// No description provided for @budgetCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear presupuesto'**
  String get budgetCreate;

  /// No description provided for @budgetSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen de presupuestos'**
  String get budgetSummary;

  /// No description provided for @budgetAtRisk.
  ///
  /// In es, this message translates to:
  /// **'{count} en riesgo'**
  String budgetAtRisk(int count);

  /// No description provided for @budgetSpentOf.
  ///
  /// In es, this message translates to:
  /// **'Gastado {spent} de {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer presupuesto'**
  String get budgetEmptyTitle;

  /// No description provided for @budgetEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Elige una subcategoría y define el monto y el límite de alerta.'**
  String get budgetEmptyMessage;

  /// No description provided for @budgetPeriodBiweek.
  ///
  /// In es, this message translates to:
  /// **'quincena'**
  String get budgetPeriodBiweek;

  /// No description provided for @budgetPeriodMonth.
  ///
  /// In es, this message translates to:
  /// **'mes'**
  String get budgetPeriodMonth;

  /// No description provided for @budgetSpentLimitPeriod.
  ///
  /// In es, this message translates to:
  /// **'Gastado {spent} · Límite {limit} / {period}'**
  String budgetSpentLimitPeriod(String spent, String limit, String period);

  /// No description provided for @budgetRemaining.
  ///
  /// In es, this message translates to:
  /// **'Queda {amount}'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In es, this message translates to:
  /// **'Excedido {amount}'**
  String budgetOver(String amount);

  /// No description provided for @budgetEditorTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos por quincena'**
  String get budgetEditorTitle;

  /// No description provided for @budgetEditorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Monto y límite de alerta (%) por subcategoría'**
  String get budgetEditorSubtitle;

  /// No description provided for @budgetLimitPercent.
  ///
  /// In es, this message translates to:
  /// **'Límite %'**
  String get budgetLimitPercent;

  /// No description provided for @budgetSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar presupuestos'**
  String get budgetSave;

  /// No description provided for @budgetFocusTitle.
  ///
  /// In es, this message translates to:
  /// **'Enfoque de presupuesto'**
  String get budgetFocusTitle;

  /// No description provided for @budgetFocusZeroBased.
  ///
  /// In es, this message translates to:
  /// **'Base cero'**
  String get budgetFocusZeroBased;

  /// No description provided for @budgetFocusEmptyGuide.
  ///
  /// In es, this message translates to:
  /// **'Registra ingresos este mes para ver la guía Base cero y 50/30/20.'**
  String get budgetFocusEmptyGuide;

  /// No description provided for @budgetFocusAssigned.
  ///
  /// In es, this message translates to:
  /// **'Base cero: asignado {assigned} de {total} · sin asignar {unassigned}'**
  String budgetFocusAssigned(String assigned, String total, String unassigned);

  /// No description provided for @budgetFocusExceeded.
  ///
  /// In es, this message translates to:
  /// **'Base cero: asignado {assigned} de {total} · excedido {exceeded}'**
  String budgetFocusExceeded(String assigned, String total, String exceeded);

  /// No description provided for @budgetRule503020.
  ///
  /// In es, this message translates to:
  /// **'Regla 50/30/20 → Necesidades {needs} · Gustos {wants} · Ahorro {savings}'**
  String budgetRule503020(String needs, String wants, String savings);

  /// No description provided for @chartTitle.
  ///
  /// In es, this message translates to:
  /// **'Análisis'**
  String get chartTitle;

  /// No description provided for @chartLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar el análisis.'**
  String get chartLoadError;

  /// No description provided for @chartMonthJan.
  ///
  /// In es, this message translates to:
  /// **'Ene'**
  String get chartMonthJan;

  /// No description provided for @chartMonthFeb.
  ///
  /// In es, this message translates to:
  /// **'Feb'**
  String get chartMonthFeb;

  /// No description provided for @chartMonthMar.
  ///
  /// In es, this message translates to:
  /// **'Mar'**
  String get chartMonthMar;

  /// No description provided for @chartMonthApr.
  ///
  /// In es, this message translates to:
  /// **'Abr'**
  String get chartMonthApr;

  /// No description provided for @chartMonthMay.
  ///
  /// In es, this message translates to:
  /// **'May'**
  String get chartMonthMay;

  /// No description provided for @chartMonthJun.
  ///
  /// In es, this message translates to:
  /// **'Jun'**
  String get chartMonthJun;

  /// No description provided for @chartMonthJul.
  ///
  /// In es, this message translates to:
  /// **'Jul'**
  String get chartMonthJul;

  /// No description provided for @chartMonthAug.
  ///
  /// In es, this message translates to:
  /// **'Ago'**
  String get chartMonthAug;

  /// No description provided for @chartMonthSep.
  ///
  /// In es, this message translates to:
  /// **'Sep'**
  String get chartMonthSep;

  /// No description provided for @chartMonthOct.
  ///
  /// In es, this message translates to:
  /// **'Oct'**
  String get chartMonthOct;

  /// No description provided for @chartMonthNov.
  ///
  /// In es, this message translates to:
  /// **'Nov'**
  String get chartMonthNov;

  /// No description provided for @chartMonthDec.
  ///
  /// In es, this message translates to:
  /// **'Dic'**
  String get chartMonthDec;

  /// No description provided for @chartOthers.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get chartOthers;

  /// No description provided for @chartExpensesByCategory.
  ///
  /// In es, this message translates to:
  /// **'Gastos por categoría'**
  String get chartExpensesByCategory;

  /// No description provided for @chartNoExpenses.
  ///
  /// In es, this message translates to:
  /// **'Sin gastos'**
  String get chartNoExpenses;

  /// No description provided for @chartNoExpensesMessage.
  ///
  /// In es, this message translates to:
  /// **'No hay gastos registrados en este periodo.'**
  String get chartNoExpensesMessage;

  /// No description provided for @chartDonutSemantics.
  ///
  /// In es, this message translates to:
  /// **'Gráfico de dona de gastos por categoría'**
  String get chartDonutSemantics;

  /// No description provided for @chartCumulativeBalance.
  ///
  /// In es, this message translates to:
  /// **'Saldo acumulado'**
  String get chartCumulativeBalance;

  /// No description provided for @chartLast12Months.
  ///
  /// In es, this message translates to:
  /// **'Últimos 12 meses'**
  String get chartLast12Months;

  /// No description provided for @chartLineSemantics.
  ///
  /// In es, this message translates to:
  /// **'Gráfico de línea del saldo acumulado'**
  String get chartLineSemantics;

  /// No description provided for @chartIncomeVsExpenses.
  ///
  /// In es, this message translates to:
  /// **'Ingresos vs Gastos'**
  String get chartIncomeVsExpenses;

  /// No description provided for @chartNoMovements.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos'**
  String get chartNoMovements;

  /// No description provided for @chartNoMovementsMessage.
  ///
  /// In es, this message translates to:
  /// **'No hay ingresos ni gastos en los últimos meses.'**
  String get chartNoMovementsMessage;

  /// No description provided for @chartBarsSemantics.
  ///
  /// In es, this message translates to:
  /// **'Gráfico de barras de ingresos contra gastos por mes'**
  String get chartBarsSemantics;

  /// No description provided for @chartIncomeLegend.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get chartIncomeLegend;

  /// No description provided for @chartExpensesLegend.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get chartExpensesLegend;

  /// No description provided for @comparativeTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparativos'**
  String get comparativeTitle;

  /// No description provided for @comparativeVsPrevious.
  ///
  /// In es, this message translates to:
  /// **'{label} vs periodo anterior'**
  String comparativeVsPrevious(String label);

  /// No description provided for @comparativeAvgDaily.
  ///
  /// In es, this message translates to:
  /// **'Gasto promedio diario'**
  String get comparativeAvgDaily;

  /// No description provided for @comparativeAvgMonth3m.
  ///
  /// In es, this message translates to:
  /// **'Gasto promedio por mes (3m)'**
  String get comparativeAvgMonth3m;

  /// No description provided for @comparativeAvgBiweek3m.
  ///
  /// In es, this message translates to:
  /// **'Gasto promedio por quincena (3m)'**
  String get comparativeAvgBiweek3m;

  /// No description provided for @comparativeAvgIncomeMonth3m.
  ///
  /// In es, this message translates to:
  /// **'Ingreso promedio por mes (3m)'**
  String get comparativeAvgIncomeMonth3m;

  /// No description provided for @comparativeSpendTrend.
  ///
  /// In es, this message translates to:
  /// **'Tendencia del gasto vs promedio 3 meses: {pct}%'**
  String comparativeSpendTrend(String pct);

  /// No description provided for @comparativeTopRise.
  ///
  /// In es, this message translates to:
  /// **'Subió más: {name} (+{amount})'**
  String comparativeTopRise(String name, String amount);

  /// No description provided for @comparativeTopFall.
  ///
  /// In es, this message translates to:
  /// **'Bajó más: {name} (-{amount})'**
  String comparativeTopFall(String name, String amount);

  /// No description provided for @dashCatCardMonthSpend.
  ///
  /// In es, this message translates to:
  /// **'Gasto del mes: {amount}'**
  String dashCatCardMonthSpend(String amount);

  /// No description provided for @dashCatCardAddExpense.
  ///
  /// In es, this message translates to:
  /// **'Agregar gasto'**
  String get dashCatCardAddExpense;

  /// No description provided for @dashCatCardBudget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto'**
  String get dashCatCardBudget;

  /// No description provided for @dashCatCardPercentOfMonth.
  ///
  /// In es, this message translates to:
  /// **'{pct}% del mes'**
  String dashCatCardPercentOfMonth(String pct);

  /// No description provided for @dashCatCardBudgetAmount.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto: {amount}'**
  String dashCatCardBudgetAmount(String amount);

  /// No description provided for @dashRecentEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin transacciones todavía.\n¡Registra la primera con el botón +!'**
  String get dashRecentEmpty;

  /// No description provided for @dashRecentNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get dashRecentNoCategory;

  /// No description provided for @goalsNewGoal.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get goalsNewGoal;

  /// No description provided for @goalsEditGoal.
  ///
  /// In es, this message translates to:
  /// **'Editar meta'**
  String get goalsEditGoal;

  /// No description provided for @goalsNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre (ej. Viaje, Fondo de emergencia)'**
  String get goalsNameLabel;

  /// No description provided for @goalsTargetAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Monto objetivo'**
  String get goalsTargetAmountLabel;

  /// No description provided for @goalsPeriodMonthsLabel.
  ///
  /// In es, this message translates to:
  /// **'Periodo en meses (opcional)'**
  String get goalsPeriodMonthsLabel;

  /// No description provided for @goalsContributionPeriod.
  ///
  /// In es, this message translates to:
  /// **'Periodo de aporte'**
  String get goalsContributionPeriod;

  /// No description provided for @goalsPeriodManual.
  ///
  /// In es, this message translates to:
  /// **'Manual'**
  String get goalsPeriodManual;

  /// No description provided for @goalsPeriodBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Por quincena'**
  String get goalsPeriodBiweekly;

  /// No description provided for @goalsPeriodRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get goalsPeriodRecurring;

  /// No description provided for @goalsDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar meta'**
  String get goalsDeleteTitle;

  /// No description provided for @goalsDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\" y sus aportes?'**
  String goalsDeleteConfirm(String name);

  /// No description provided for @goalsContributeTo.
  ///
  /// In es, this message translates to:
  /// **'Aportar a {name}'**
  String goalsContributeTo(String name);

  /// No description provided for @goalsContributeAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Monto a aportar'**
  String get goalsContributeAmountLabel;

  /// No description provided for @goalsContribute.
  ///
  /// In es, this message translates to:
  /// **'Aportar'**
  String get goalsContribute;

  /// No description provided for @goalsUseSavingsOf.
  ///
  /// In es, this message translates to:
  /// **'Usar ahorro de {name}'**
  String goalsUseSavingsOf(String name);

  /// No description provided for @goalsUseAmountLabel.
  ///
  /// In es, this message translates to:
  /// **'Monto a usar'**
  String get goalsUseAmountLabel;

  /// No description provided for @goalsExpenseCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría del gasto'**
  String get goalsExpenseCategoryLabel;

  /// No description provided for @goalsRegisterExpense.
  ///
  /// In es, this message translates to:
  /// **'Registrar gasto'**
  String get goalsRegisterExpense;

  /// No description provided for @goalsUseDescription.
  ///
  /// In es, this message translates to:
  /// **'Uso de meta {name}'**
  String goalsUseDescription(String name);

  /// No description provided for @goalsContributionsTo.
  ///
  /// In es, this message translates to:
  /// **'Aportes a {name}'**
  String goalsContributionsTo(String name);

  /// No description provided for @goalsNoContributions.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay aportes'**
  String get goalsNoContributions;

  /// No description provided for @goalsDeleteContributionTooltip.
  ///
  /// In es, this message translates to:
  /// **'Eliminar aporte'**
  String get goalsDeleteContributionTooltip;

  /// No description provided for @goalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Metas de ahorro'**
  String get goalsTitle;

  /// No description provided for @goalsCreateGoal.
  ///
  /// In es, this message translates to:
  /// **'Crear meta'**
  String get goalsCreateGoal;

  /// No description provided for @goalsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tus metas.'**
  String get goalsLoadError;

  /// No description provided for @goalsSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen de metas'**
  String get goalsSummaryTitle;

  /// No description provided for @goalsGlobalPercent.
  ///
  /// In es, this message translates to:
  /// **'{pct}% global'**
  String goalsGlobalPercent(int pct);

  /// No description provided for @goalsSavedOf.
  ///
  /// In es, this message translates to:
  /// **'Ahorrado {saved} de {target}'**
  String goalsSavedOf(String saved, String target);

  /// No description provided for @goalsCountSummary.
  ///
  /// In es, this message translates to:
  /// **'{total} metas · {done} completadas'**
  String goalsCountSummary(int total, int done);

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes metas'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera meta con el botón de abajo.'**
  String get goalsEmptyMessage;

  /// No description provided for @goalsInProgressSection.
  ///
  /// In es, this message translates to:
  /// **'METAS EN CURSO'**
  String get goalsInProgressSection;

  /// No description provided for @goalsCompletedSection.
  ///
  /// In es, this message translates to:
  /// **'COMPLETADAS ({count})'**
  String goalsCompletedSection(int count);

  /// No description provided for @goalsUseSavings.
  ///
  /// In es, this message translates to:
  /// **'Usar ahorro'**
  String get goalsUseSavings;

  /// No description provided for @goalsModeAuto.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get goalsModeAuto;

  /// No description provided for @goalsModeManual.
  ///
  /// In es, this message translates to:
  /// **'Manual'**
  String get goalsModeManual;

  /// No description provided for @goalsMonthlyPlan.
  ///
  /// In es, this message translates to:
  /// **'{mode}: {amount}/mes · {months} meses'**
  String goalsMonthlyPlan(String mode, String amount, int months);

  /// No description provided for @goalsNeededPerPeriod.
  ///
  /// In es, this message translates to:
  /// **'Aporte/quincena necesario: {amount}'**
  String goalsNeededPerPeriod(String amount);

  /// No description provided for @goalsTargetDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha objetivo: {date}'**
  String goalsTargetDate(String date);

  /// No description provided for @goalsContributions.
  ///
  /// In es, this message translates to:
  /// **'Aportes'**
  String get goalsContributions;

  /// No description provided for @recurringDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar regla'**
  String get recurringDeleteTitle;

  /// No description provided for @recurringDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta regla recurrente? Las transacciones ya generadas se conservan.'**
  String get recurringDeleteConfirm;

  /// No description provided for @recurringDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get recurringDelete;

  /// No description provided for @recurringRule.
  ///
  /// In es, this message translates to:
  /// **'Regla'**
  String get recurringRule;

  /// No description provided for @recurringCopyLabel.
  ///
  /// In es, this message translates to:
  /// **'{name} (copia)'**
  String recurringCopyLabel(String name);

  /// No description provided for @recurringTitle.
  ///
  /// In es, this message translates to:
  /// **'Recurrentes'**
  String get recurringTitle;

  /// No description provided for @recurringNewRule.
  ///
  /// In es, this message translates to:
  /// **'Nueva regla'**
  String get recurringNewRule;

  /// No description provided for @recurringCommittedPerMonth.
  ///
  /// In es, this message translates to:
  /// **'Comprometido por mes'**
  String get recurringCommittedPerMonth;

  /// No description provided for @recurringSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar regla por nombre o categoría…'**
  String get recurringSearchHint;

  /// No description provided for @recurringLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar las reglas recurrentes.'**
  String get recurringLoadError;

  /// No description provided for @recurringRulesCount.
  ///
  /// In es, this message translates to:
  /// **'REGLAS ({count})'**
  String recurringRulesCount(int count);

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin reglas recurrentes'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Crea una regla para generar movimientos automáticamente.'**
  String get recurringEmptyMessage;

  /// No description provided for @recurringUpcomingSection.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMOS PAGOS · vista 90 días'**
  String get recurringUpcomingSection;

  /// No description provided for @recurringNoUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Sin pagos programados.'**
  String get recurringNoUpcoming;

  /// No description provided for @recurringFreqMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual · día {day}'**
  String recurringFreqMonthly(int day);

  /// No description provided for @recurringFreqBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Quincenal · día {day}'**
  String recurringFreqBiweekly(int day);

  /// No description provided for @recurringNoNextDate.
  ///
  /// In es, this message translates to:
  /// **'Sin próxima fecha'**
  String get recurringNoNextDate;

  /// No description provided for @recurringNextDate.
  ///
  /// In es, this message translates to:
  /// **'Próx: {date}'**
  String recurringNextDate(String date);

  /// No description provided for @recurringInactive.
  ///
  /// In es, this message translates to:
  /// **'Pausada'**
  String get recurringInactive;

  /// No description provided for @recurringDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get recurringDuplicate;

  /// No description provided for @recurringSkipNext.
  ///
  /// In es, this message translates to:
  /// **'Omitir siguiente'**
  String get recurringSkipNext;

  /// No description provided for @recurringNewCategory.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get recurringNewCategory;

  /// No description provided for @recurringParentCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría principal'**
  String get recurringParentCategory;

  /// No description provided for @recurringNewParentCategory.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría principal'**
  String get recurringNewParentCategory;

  /// No description provided for @recurringSubcategoryOf.
  ///
  /// In es, this message translates to:
  /// **'Subcategoría de {name}'**
  String recurringSubcategoryOf(String name);

  /// No description provided for @recurringCategoryExisting.
  ///
  /// In es, this message translates to:
  /// **'Categoría (existente)'**
  String get recurringCategoryExisting;

  /// No description provided for @recurringSelectCategory.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la categoría'**
  String get recurringSelectCategory;

  /// No description provided for @recurringNewCategoryEllipsis.
  ///
  /// In es, this message translates to:
  /// **'＋ Nueva categoría…'**
  String get recurringNewCategoryEllipsis;

  /// No description provided for @recurringPeriodManual.
  ///
  /// In es, this message translates to:
  /// **'Manual'**
  String get recurringPeriodManual;

  /// No description provided for @recurringPeriodBiweekly.
  ///
  /// In es, this message translates to:
  /// **'Por quincena'**
  String get recurringPeriodBiweekly;

  /// No description provided for @recurringPeriodRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get recurringPeriodRecurring;

  /// No description provided for @recurringNewSubscription.
  ///
  /// In es, this message translates to:
  /// **'Nueva suscripción'**
  String get recurringNewSubscription;

  /// No description provided for @recurringEditSubscription.
  ///
  /// In es, this message translates to:
  /// **'Editar suscripción'**
  String get recurringEditSubscription;

  /// No description provided for @recurringSubscriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Suscripción (nueva subcategoría)'**
  String get recurringSubscriptionLabel;

  /// No description provided for @recurringSubscriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Netflix, Spotify, Seguro'**
  String get recurringSubscriptionHint;

  /// No description provided for @recurringPeriodicity.
  ///
  /// In es, this message translates to:
  /// **'Periodicidad'**
  String get recurringPeriodicity;

  /// No description provided for @recurringActivationDay.
  ///
  /// In es, this message translates to:
  /// **'Día de activación'**
  String get recurringActivationDay;

  /// No description provided for @recurringDayN.
  ///
  /// In es, this message translates to:
  /// **'Día {day}'**
  String recurringDayN(int day);

  /// No description provided for @recurringSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get recurringSaving;

  /// No description provided for @recurringNewRuleRecurring.
  ///
  /// In es, this message translates to:
  /// **'Nueva regla recurrente'**
  String get recurringNewRuleRecurring;

  /// No description provided for @recurringEditRule.
  ///
  /// In es, this message translates to:
  /// **'Editar regla'**
  String get recurringEditRule;

  /// No description provided for @recurringLabelOptional.
  ///
  /// In es, this message translates to:
  /// **'Etiqueta (opcional)'**
  String get recurringLabelOptional;

  /// No description provided for @recurringLabelHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Netflix, Renta, Seguro'**
  String get recurringLabelHint;

  /// No description provided for @recurringHasEndDate.
  ///
  /// In es, this message translates to:
  /// **'Tiene fecha de fin'**
  String get recurringHasEndDate;

  /// No description provided for @quincenalYearLabel.
  ///
  /// In es, this message translates to:
  /// **'Año {year}'**
  String quincenalYearLabel(int year);

  /// No description provided for @quincenalCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get quincenalCategories;

  /// No description provided for @quincenalCategoriesCount.
  ///
  /// In es, this message translates to:
  /// **'Categorías ({count})'**
  String quincenalCategoriesCount(int count);

  /// No description provided for @quincenalAmountRange.
  ///
  /// In es, this message translates to:
  /// **'Rango de importe'**
  String get quincenalAmountRange;

  /// No description provided for @quincenalMin.
  ///
  /// In es, this message translates to:
  /// **'Mínimo'**
  String get quincenalMin;

  /// No description provided for @quincenalMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get quincenalMax;

  /// No description provided for @quincenalLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar el consumo.'**
  String get quincenalLoadError;

  /// No description provided for @quincenalViewQuincena.
  ///
  /// In es, this message translates to:
  /// **'Quincena'**
  String get quincenalViewQuincena;

  /// No description provided for @quincenalViewMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get quincenalViewMonth;

  /// No description provided for @quincenalViewYear.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get quincenalViewYear;

  /// No description provided for @quincenalIncomeByCategory.
  ///
  /// In es, this message translates to:
  /// **'INGRESOS POR CATEGORÍA'**
  String get quincenalIncomeByCategory;

  /// No description provided for @quincenalExpenseByCategory.
  ///
  /// In es, this message translates to:
  /// **'GASTOS POR CATEGORÍA'**
  String get quincenalExpenseByCategory;

  /// No description provided for @quincenalNoDataInPeriod.
  ///
  /// In es, this message translates to:
  /// **'Sin datos en el periodo'**
  String get quincenalNoDataInPeriod;

  /// No description provided for @quincenalVsPrevious.
  ///
  /// In es, this message translates to:
  /// **'VS PERÍODO ANTERIOR'**
  String get quincenalVsPrevious;

  /// No description provided for @quincenalExpensesCompare.
  ///
  /// In es, this message translates to:
  /// **'Gastos {cur} vs {prev} ({pct})'**
  String quincenalExpensesCompare(String cur, String prev, String pct);

  /// No description provided for @quincenalNoIncreases.
  ///
  /// In es, this message translates to:
  /// **'Sin aumentos vs el periodo anterior'**
  String get quincenalNoIncreases;

  /// No description provided for @quincenalDates.
  ///
  /// In es, this message translates to:
  /// **'Fechas'**
  String get quincenalDates;

  /// No description provided for @quincenalAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get quincenalAmount;

  /// No description provided for @quincenalMovementsCount.
  ///
  /// In es, this message translates to:
  /// **'MOVIMIENTOS ({count})'**
  String quincenalMovementsCount(int count);

  /// No description provided for @quincenalSelectHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado un movimiento para seleccionar varios.'**
  String get quincenalSelectHint;

  /// No description provided for @quincenalSelectedCount.
  ///
  /// In es, this message translates to:
  /// **'{count} seleccionados'**
  String quincenalSelectedCount(Object count);

  /// No description provided for @quincenalDeleteSelectedTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar movimientos'**
  String get quincenalDeleteSelectedTitle;

  /// No description provided for @quincenalDeleteSelectedBody.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar {count} movimientos? Esta acción no se puede deshacer.'**
  String quincenalDeleteSelectedBody(Object count);

  /// No description provided for @quincenalOnlyRecurring.
  ///
  /// In es, this message translates to:
  /// **'Solo recurrentes'**
  String get quincenalOnlyRecurring;

  /// No description provided for @quincenalNoMovements.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos con estos filtros'**
  String get quincenalNoMovements;

  /// No description provided for @quincenalNet.
  ///
  /// In es, this message translates to:
  /// **'Neto {amount}'**
  String quincenalNet(String amount);

  /// No description provided for @quincenalNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get quincenalNoCategory;

  /// No description provided for @invNavDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Valor de la cuota · {name}'**
  String invNavDialogTitle(String name);

  /// No description provided for @invFieldNavValue.
  ///
  /// In es, this message translates to:
  /// **'Valor de la cuota'**
  String get invFieldNavValue;

  /// No description provided for @invFieldDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha: {date}'**
  String invFieldDate(String date);

  /// No description provided for @invManualDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Valor actual · {name}'**
  String invManualDialogTitle(String name);

  /// No description provided for @invFieldCurrentValue.
  ///
  /// In es, this message translates to:
  /// **'Valor actual'**
  String get invFieldCurrentValue;

  /// No description provided for @invContributionDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar aporte · {name}'**
  String invContributionDialogTitle(String name);

  /// No description provided for @invFieldContributionAmount.
  ///
  /// In es, this message translates to:
  /// **'Monto del aporte'**
  String get invFieldContributionAmount;

  /// No description provided for @invFieldMonthNavValue.
  ///
  /// In es, this message translates to:
  /// **'Valor de la cuota del mes'**
  String get invFieldMonthNavValue;

  /// No description provided for @invContributionCashTitle.
  ///
  /// In es, this message translates to:
  /// **'Descontar del efectivo'**
  String get invContributionCashTitle;

  /// No description provided for @invContributionCashSub.
  ///
  /// In es, this message translates to:
  /// **'Registra transferencia (no es gasto)'**
  String get invContributionCashSub;

  /// No description provided for @invContributionSubmit.
  ///
  /// In es, this message translates to:
  /// **'Aportar'**
  String get invContributionSubmit;

  /// No description provided for @invModeMarket.
  ///
  /// In es, this message translates to:
  /// **'Mercado (ticker)'**
  String get invModeMarket;

  /// No description provided for @invModeNav.
  ///
  /// In es, this message translates to:
  /// **'Fondo (valor de cuota)'**
  String get invModeNav;

  /// No description provided for @invModeManual.
  ///
  /// In es, this message translates to:
  /// **'Manual (valor fijo)'**
  String get invModeManual;

  /// No description provided for @invAddAsset.
  ///
  /// In es, this message translates to:
  /// **'Agregar activo'**
  String get invAddAsset;

  /// No description provided for @invEditAsset.
  ///
  /// In es, this message translates to:
  /// **'Editar activo'**
  String get invEditAsset;

  /// No description provided for @invDeleteAsset.
  ///
  /// In es, this message translates to:
  /// **'Eliminar activo'**
  String get invDeleteAsset;

  /// No description provided for @invDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar {name}? No borra los aportes ya registrados.'**
  String invDeleteConfirm(String name);

  /// No description provided for @invFieldValuationType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de valoración'**
  String get invFieldValuationType;

  /// No description provided for @invSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get invSaving;

  /// No description provided for @invRegisterContribution.
  ///
  /// In es, this message translates to:
  /// **'Registrar aporte'**
  String get invRegisterContribution;

  /// No description provided for @invUpdateNavValue.
  ///
  /// In es, this message translates to:
  /// **'Actualizar valor de la cuota'**
  String get invUpdateNavValue;

  /// No description provided for @invUpdateValue.
  ///
  /// In es, this message translates to:
  /// **'Actualizar valor'**
  String get invUpdateValue;

  /// No description provided for @invFieldTicker.
  ///
  /// In es, this message translates to:
  /// **'Ticker'**
  String get invFieldTicker;

  /// No description provided for @invFieldAssetClass.
  ///
  /// In es, this message translates to:
  /// **'Clase de activo'**
  String get invFieldAssetClass;

  /// No description provided for @invFieldCurrency.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get invFieldCurrency;

  /// No description provided for @invFieldBrokerOptional.
  ///
  /// In es, this message translates to:
  /// **'Broker (opcional)'**
  String get invFieldBrokerOptional;

  /// No description provided for @invFieldNameFundHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre (ej. Fondo Progreso)'**
  String get invFieldNameFundHint;

  /// No description provided for @invFieldNameManualHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre (ej. CD / Renta fija)'**
  String get invFieldNameManualHint;

  /// No description provided for @invFieldUnits.
  ///
  /// In es, this message translates to:
  /// **'Nº de cuotas'**
  String get invFieldUnits;

  /// No description provided for @invFieldInvestedCapital.
  ///
  /// In es, this message translates to:
  /// **'Capital aportado'**
  String get invFieldInvestedCapital;

  /// No description provided for @invDateNavRow.
  ///
  /// In es, this message translates to:
  /// **'Cuota: {date}'**
  String invDateNavRow(String date);

  /// No description provided for @invDateValueRow.
  ///
  /// In es, this message translates to:
  /// **'Valor: {date}'**
  String invDateValueRow(String date);

  /// No description provided for @invTitle.
  ///
  /// In es, this message translates to:
  /// **'Inversiones y Portafolio'**
  String get invTitle;

  /// No description provided for @invMovementsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get invMovementsTooltip;

  /// No description provided for @invRegisterDividend.
  ///
  /// In es, this message translates to:
  /// **'Registrar dividendo'**
  String get invRegisterDividend;

  /// No description provided for @invRegisterSale.
  ///
  /// In es, this message translates to:
  /// **'Registrar venta'**
  String get invRegisterSale;

  /// No description provided for @invRefreshPrices.
  ///
  /// In es, this message translates to:
  /// **'Refrescar precios'**
  String get invRefreshPrices;

  /// No description provided for @invNotifTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualizar valor de cuotas'**
  String get invNotifTitle;

  /// No description provided for @invNotifBody.
  ///
  /// In es, this message translates to:
  /// **'Actualiza la cuota de {name}'**
  String invNotifBody(String name);

  /// No description provided for @invPricesNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Precios no configurados (FINNHUB_API_KEY).'**
  String get invPricesNotConfigured;

  /// No description provided for @invPricesFetchFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener precios (revisa conexión o la API key).'**
  String get invPricesFetchFailed;

  /// No description provided for @invPricesUpdated.
  ///
  /// In es, this message translates to:
  /// **'Precios actualizados: {ok} de {total}.'**
  String invPricesUpdated(int ok, int total);

  /// No description provided for @invLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tu portafolio.'**
  String get invLoadError;

  /// No description provided for @invEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes inversiones'**
  String get invEmptyTitle;

  /// No description provided for @invEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu primer activo para ver su valor y rentabilidad.'**
  String get invEmptyMessage;

  /// No description provided for @invPortfolioValue.
  ///
  /// In es, this message translates to:
  /// **'Valor del portafolio'**
  String get invPortfolioValue;

  /// No description provided for @invPortfolioToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy {value} ({pct}%)'**
  String invPortfolioToday(String value, String pct);

  /// No description provided for @invUpdatedAgo.
  ///
  /// In es, this message translates to:
  /// **'Actualizado {ago}'**
  String invUpdatedAgo(String ago);

  /// No description provided for @invOverdueNav.
  ///
  /// In es, this message translates to:
  /// **'Actualiza la cuota de 「{name}」'**
  String invOverdueNav(String name);

  /// No description provided for @invOverdueLastDays.
  ///
  /// In es, this message translates to:
  /// **'(última hace {days} días)'**
  String invOverdueLastDays(int days);

  /// No description provided for @invDistributionTitle.
  ///
  /// In es, this message translates to:
  /// **'Distribución y rentabilidad'**
  String get invDistributionTitle;

  /// No description provided for @invPnlCost.
  ///
  /// In es, this message translates to:
  /// **'P&L {pnl} · Costo {cost}'**
  String invPnlCost(String pnl, String cost);

  /// No description provided for @invPositionsHeader.
  ///
  /// In es, this message translates to:
  /// **'POSICIONES ({count})'**
  String invPositionsHeader(int count);

  /// No description provided for @invSubtitleNav.
  ///
  /// In es, this message translates to:
  /// **'{units} cuotas · cuota {nav} · peso {weight}%'**
  String invSubtitleNav(String units, String nav, String weight);

  /// No description provided for @invSubtitleManual.
  ///
  /// In es, this message translates to:
  /// **'Valor manual · peso {weight}%'**
  String invSubtitleManual(String weight);

  /// No description provided for @invUpdateNavShort.
  ///
  /// In es, this message translates to:
  /// **'Actualizar cuota'**
  String get invUpdateNavShort;

  /// No description provided for @invFieldAsset.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get invFieldAsset;

  /// No description provided for @invFieldTickerOptional.
  ///
  /// In es, this message translates to:
  /// **'Ticker (opcional)'**
  String get invFieldTickerOptional;

  /// No description provided for @invDividendRecurringTitle.
  ///
  /// In es, this message translates to:
  /// **'Recurrente (mensual)'**
  String get invDividendRecurringTitle;

  /// No description provided for @invDividendRecurringSub.
  ///
  /// In es, this message translates to:
  /// **'Se registra solo cada mes'**
  String get invDividendRecurringSub;

  /// No description provided for @invDividendSavedRecurring.
  ///
  /// In es, this message translates to:
  /// **'Dividendo recurrente registrado (mensual)'**
  String get invDividendSavedRecurring;

  /// No description provided for @invDividendSaved.
  ///
  /// In es, this message translates to:
  /// **'Dividendo registrado como ingreso'**
  String get invDividendSaved;

  /// No description provided for @invFieldQtyToSell.
  ///
  /// In es, this message translates to:
  /// **'Cantidad a vender'**
  String get invFieldQtyToSell;

  /// No description provided for @invFieldSalePrice.
  ///
  /// In es, this message translates to:
  /// **'Precio de venta'**
  String get invFieldSalePrice;

  /// No description provided for @invSell.
  ///
  /// In es, this message translates to:
  /// **'Vender'**
  String get invSell;

  /// No description provided for @invSaleRegistered.
  ///
  /// In es, this message translates to:
  /// **'Venta registrada'**
  String get invSaleRegistered;

  /// No description provided for @invSaleRegisteredWith.
  ///
  /// In es, this message translates to:
  /// **'Venta registrada · {kind} {amount}'**
  String invSaleRegisteredWith(String kind, String amount);

  /// No description provided for @invGain.
  ///
  /// In es, this message translates to:
  /// **'plusvalía'**
  String get invGain;

  /// No description provided for @invLoss.
  ///
  /// In es, this message translates to:
  /// **'pérdida'**
  String get invLoss;

  /// No description provided for @invAgoMoments.
  ///
  /// In es, this message translates to:
  /// **'hace instantes'**
  String get invAgoMoments;

  /// No description provided for @invAgoMins.
  ///
  /// In es, this message translates to:
  /// **'hace {mins} min'**
  String invAgoMins(int mins);

  /// No description provided for @invAgoHours.
  ///
  /// In es, this message translates to:
  /// **'hace {hours} h'**
  String invAgoHours(int hours);

  /// No description provided for @invAgoDays.
  ///
  /// In es, this message translates to:
  /// **'hace {days} día(s)'**
  String invAgoDays(int days);

  /// No description provided for @invHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Histórico de valor'**
  String get invHistoryTitle;

  /// No description provided for @invHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay suficientes datos de precio. Refresca precios para empezar el histórico.'**
  String get invHistoryEmpty;

  /// No description provided for @invPeriodAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get invPeriodAll;

  /// No description provided for @dashInsightPositiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Vas en positivo'**
  String get dashInsightPositiveTitle;

  /// No description provided for @dashInsightPositiveSub.
  ///
  /// In es, this message translates to:
  /// **'Utilidad del año (incluye metas): {amount}'**
  String dashInsightPositiveSub(String amount);

  /// No description provided for @dashInsightDeficitTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos por encima de ingresos'**
  String get dashInsightDeficitTitle;

  /// No description provided for @dashInsightDeficitSub.
  ///
  /// In es, this message translates to:
  /// **'Déficit del año (incluye metas): {amount}'**
  String dashInsightDeficitSub(String amount);

  /// No description provided for @dashInsightTopSpendTitle.
  ///
  /// In es, this message translates to:
  /// **'Mayor gasto: {name}'**
  String dashInsightTopSpendTitle(String name);

  /// No description provided for @dashInsightTopSpendSub.
  ///
  /// In es, this message translates to:
  /// **'{amount} esta quincena'**
  String dashInsightTopSpendSub(String amount);

  /// No description provided for @dashInsightCompareUpTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos {pct}% sobre el periodo anterior'**
  String dashInsightCompareUpTitle(String pct);

  /// No description provided for @dashInsightCompareDownTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos {pct}% bajo el periodo anterior'**
  String dashInsightCompareDownTitle(String pct);

  /// No description provided for @dashInsightCompareSub.
  ///
  /// In es, this message translates to:
  /// **'{current} vs {previous}'**
  String dashInsightCompareSub(String current, String previous);

  /// No description provided for @dashInsightOverTitle.
  ///
  /// In es, this message translates to:
  /// **'{name} excedió el presupuesto'**
  String dashInsightOverTitle(String name);

  /// No description provided for @dashInsightNearTitle.
  ///
  /// In es, this message translates to:
  /// **'{name} cerca del límite'**
  String dashInsightNearTitle(String name);

  /// No description provided for @dashInsightBudgetSub.
  ///
  /// In es, this message translates to:
  /// **'{pct}% del presupuesto'**
  String dashInsightBudgetSub(int pct);

  /// No description provided for @notifPaymentScheduled.
  ///
  /// In es, this message translates to:
  /// **'Pago programado'**
  String get notifPaymentScheduled;

  /// No description provided for @notifRecurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get notifRecurring;

  /// No description provided for @notifCharge.
  ///
  /// In es, this message translates to:
  /// **'Cargo'**
  String get notifCharge;

  /// No description provided for @notifIncome.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get notifIncome;

  /// No description provided for @notifBillBody.
  ///
  /// In es, this message translates to:
  /// **'{label} · {kind}'**
  String notifBillBody(String label, String kind);

  /// No description provided for @notifBudgetExceededTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto excedido'**
  String get notifBudgetExceededTitle;

  /// No description provided for @notifBudgetAlertTitle.
  ///
  /// In es, this message translates to:
  /// **'Alerta de presupuesto'**
  String get notifBudgetAlertTitle;

  /// No description provided for @notifBudgetBody.
  ///
  /// In es, this message translates to:
  /// **'{name}: {pct}% del presupuesto quincenal usado.'**
  String notifBudgetBody(String name, int pct);

  /// No description provided for @notifChannelBudgetDesc.
  ///
  /// In es, this message translates to:
  /// **'Alertas de presupuesto y recordatorios'**
  String get notifChannelBudgetDesc;

  /// No description provided for @notifDailyChannelName.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio diario'**
  String get notifDailyChannelName;

  /// No description provided for @notifDailyChannelDesc.
  ///
  /// In es, this message translates to:
  /// **'Aviso diario para registrar transacciones'**
  String get notifDailyChannelDesc;

  /// No description provided for @notifDailyBody.
  ///
  /// In es, this message translates to:
  /// **'¿Registraste tus transacciones de hoy?'**
  String get notifDailyBody;

  /// No description provided for @notifMonthlyChannelName.
  ///
  /// In es, this message translates to:
  /// **'Actualizar valor de cuotas'**
  String get notifMonthlyChannelName;

  /// No description provided for @notifMonthlyChannelDesc.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio mensual de cuotas de fondos'**
  String get notifMonthlyChannelDesc;

  /// No description provided for @notifBillsChannelName.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios de pago'**
  String get notifBillsChannelName;

  /// No description provided for @notifBillsChannelDesc.
  ///
  /// In es, this message translates to:
  /// **'Avisos de cobros y suscripciones'**
  String get notifBillsChannelDesc;

  /// No description provided for @pdfReportTitle.
  ///
  /// In es, this message translates to:
  /// **'Reporte Noova Finance'**
  String get pdfReportTitle;

  /// No description provided for @pdfPeriod.
  ///
  /// In es, this message translates to:
  /// **'Periodo: {start} - {end}'**
  String pdfPeriod(String start, String end);

  /// No description provided for @pdfSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get pdfSummary;

  /// No description provided for @pdfComparative.
  ///
  /// In es, this message translates to:
  /// **'Comparativo vs mes anterior'**
  String get pdfComparative;

  /// No description provided for @pdfTopAnalysis.
  ///
  /// In es, this message translates to:
  /// **'Análisis: top categorías de gasto'**
  String get pdfTopAnalysis;

  /// No description provided for @pdfDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución de gastos por categoría'**
  String get pdfDistribution;

  /// No description provided for @pdfSuggestions.
  ///
  /// In es, this message translates to:
  /// **'Sugerencias para mejorar tus finanzas'**
  String get pdfSuggestions;

  /// No description provided for @pdfMovements.
  ///
  /// In es, this message translates to:
  /// **'Movimientos ({count})'**
  String pdfMovements(int count);

  /// No description provided for @pdfSuggestionOver.
  ///
  /// In es, this message translates to:
  /// **'Tus gastos superan tus ingresos este periodo. Revisa las categorías con mayor gasto y define presupuestos.'**
  String get pdfSuggestionOver;

  /// No description provided for @pdfSuggestionPositive.
  ///
  /// In es, this message translates to:
  /// **'Vas en positivo: podrías destinar parte de la utilidad a una meta de ahorro para fortalecer tu fondo.'**
  String get pdfSuggestionPositive;

  /// No description provided for @pdfSuggestionTop.
  ///
  /// In es, this message translates to:
  /// **'\"{name}\" concentra el {pct}% de tus gastos. Es la categoría con mayor oportunidad de optimización.'**
  String pdfSuggestionTop(String name, int pct);

  /// No description provided for @pdfSuggestionUp.
  ///
  /// In es, this message translates to:
  /// **'Tu gasto subió {pct}% frente al mes anterior. Identifica qué cambió para controlarlo.'**
  String pdfSuggestionUp(int pct);

  /// No description provided for @pdfSuggestionDown.
  ///
  /// In es, this message translates to:
  /// **'¡Bien! Tu gasto bajó {pct}% frente al mes anterior.'**
  String pdfSuggestionDown(int pct);

  /// No description provided for @loansTitle.
  ///
  /// In es, this message translates to:
  /// **'Préstamos y Deudas'**
  String get loansTitle;

  /// No description provided for @loansNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo préstamo'**
  String get loansNew;

  /// No description provided for @loansEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes préstamos'**
  String get loansEmptyTitle;

  /// No description provided for @loansEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu primer préstamo para ver su plan de amortización.'**
  String get loansEmptyMessage;

  /// No description provided for @loansLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los préstamos.'**
  String get loansLoadError;

  /// No description provided for @loansDebtTotal.
  ///
  /// In es, this message translates to:
  /// **'Deuda consolidada'**
  String get loansDebtTotal;

  /// No description provided for @loansBadgeReal.
  ///
  /// In es, this message translates to:
  /// **'Conciliado'**
  String get loansBadgeReal;

  /// No description provided for @loansBadgeCalc.
  ///
  /// In es, this message translates to:
  /// **'Calculado'**
  String get loansBadgeCalc;

  /// No description provided for @loansSaldoActual.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual'**
  String get loansSaldoActual;

  /// No description provided for @loansCuotaVigente.
  ///
  /// In es, this message translates to:
  /// **'Cuota vigente'**
  String get loansCuotaVigente;

  /// No description provided for @loansPctPagado.
  ///
  /// In es, this message translates to:
  /// **'{pct}% pagado'**
  String loansPctPagado(int pct);

  /// No description provided for @loansOpenLoan.
  ///
  /// In es, this message translates to:
  /// **'Abrir préstamo'**
  String get loansOpenLoan;

  /// No description provided for @loansNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo préstamo'**
  String get loansNewTitle;

  /// No description provided for @loansEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar préstamo'**
  String get loansEditTitle;

  /// No description provided for @loansFieldNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get loansFieldNombre;

  /// No description provided for @loansFieldBanco.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get loansFieldBanco;

  /// No description provided for @loansFieldMonto.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get loansFieldMonto;

  /// No description provided for @loansFieldEmision.
  ///
  /// In es, this message translates to:
  /// **'Fecha de emisión'**
  String get loansFieldEmision;

  /// No description provided for @loansFieldDiaPago.
  ///
  /// In es, this message translates to:
  /// **'Día de pago'**
  String get loansFieldDiaPago;

  /// No description provided for @loansFieldBase.
  ///
  /// In es, this message translates to:
  /// **'Base anual'**
  String get loansFieldBase;

  /// No description provided for @loansFieldConvencion.
  ///
  /// In es, this message translates to:
  /// **'Convención'**
  String get loansFieldConvencion;

  /// No description provided for @loansFieldModo.
  ///
  /// In es, this message translates to:
  /// **'Modo'**
  String get loansFieldModo;

  /// No description provided for @loansFieldSaldoInicial.
  ///
  /// In es, this message translates to:
  /// **'Saldo inicial'**
  String get loansFieldSaldoInicial;

  /// No description provided for @loansFieldAjuste.
  ///
  /// In es, this message translates to:
  /// **'Ajuste inicial'**
  String get loansFieldAjuste;

  /// No description provided for @loansFieldFeci.
  ///
  /// In es, this message translates to:
  /// **'FECI'**
  String get loansFieldFeci;

  /// No description provided for @loansFieldTasa.
  ///
  /// In es, this message translates to:
  /// **'Tasa %'**
  String get loansFieldTasa;

  /// No description provided for @loansFieldCuota.
  ///
  /// In es, this message translates to:
  /// **'Cuota'**
  String get loansFieldCuota;

  /// No description provided for @loansFieldSeguro.
  ///
  /// In es, this message translates to:
  /// **'Seguro'**
  String get loansFieldSeguro;

  /// No description provided for @loansFieldComision.
  ///
  /// In es, this message translates to:
  /// **'Comisión'**
  String get loansFieldComision;

  /// No description provided for @loansFieldDesde.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get loansFieldDesde;

  /// No description provided for @loansFieldHasta.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get loansFieldHasta;

  /// No description provided for @loansSectionDatos.
  ///
  /// In es, this message translates to:
  /// **'Datos del préstamo'**
  String get loansSectionDatos;

  /// No description provided for @loansSectionCondiciones.
  ///
  /// In es, this message translates to:
  /// **'Condiciones'**
  String get loansSectionCondiciones;

  /// No description provided for @loansSectionCondicionesSub.
  ///
  /// In es, this message translates to:
  /// **'Los tramos definen tasa, cuota y cargos por período.'**
  String get loansSectionCondicionesSub;

  /// No description provided for @loansAddCondition.
  ///
  /// In es, this message translates to:
  /// **'+ Agregar condición'**
  String get loansAddCondition;

  /// No description provided for @loansRemoveCondition.
  ///
  /// In es, this message translates to:
  /// **'Quitar condición'**
  String get loansRemoveCondition;

  /// No description provided for @loansConvencion30360.
  ///
  /// In es, this message translates to:
  /// **'30/360'**
  String get loansConvencion30360;

  /// No description provided for @loansConvencionActual360.
  ///
  /// In es, this message translates to:
  /// **'Actual/360'**
  String get loansConvencionActual360;

  /// No description provided for @loansConvencionActual365.
  ///
  /// In es, this message translates to:
  /// **'Actual/365'**
  String get loansConvencionActual365;

  /// No description provided for @loansModoReal.
  ///
  /// In es, this message translates to:
  /// **'Real (banco)'**
  String get loansModoReal;

  /// No description provided for @loansModoCalc.
  ///
  /// In es, this message translates to:
  /// **'Calculado'**
  String get loansModoCalc;

  /// No description provided for @loansErrorNombre.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un nombre.'**
  String get loansErrorNombre;

  /// No description provided for @loansErrorMonto.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un monto válido.'**
  String get loansErrorMonto;

  /// No description provided for @loansErrorCondicion.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos una condición con tasa y cuota.'**
  String get loansErrorCondicion;

  /// No description provided for @loansErrorCuota.
  ///
  /// In es, this message translates to:
  /// **'La cuota debe ser mayor que cero.'**
  String get loansErrorCuota;

  /// No description provided for @loansTabResumen.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get loansTabResumen;

  /// No description provided for @loansTabPlan.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get loansTabPlan;

  /// No description provided for @loansTabCondiciones.
  ///
  /// In es, this message translates to:
  /// **'Condiciones'**
  String get loansTabCondiciones;

  /// No description provided for @loansTabEstrategias.
  ///
  /// In es, this message translates to:
  /// **'Estrategias'**
  String get loansTabEstrategias;

  /// No description provided for @loansKpiCuota.
  ///
  /// In es, this message translates to:
  /// **'Cuota'**
  String get loansKpiCuota;

  /// No description provided for @loansKpiSaldoActual.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual'**
  String get loansKpiSaldoActual;

  /// No description provided for @loansKpiInteresTotal.
  ///
  /// In es, this message translates to:
  /// **'Interés total'**
  String get loansKpiInteresTotal;

  /// No description provided for @loansKpiTotalPagado.
  ///
  /// In es, this message translates to:
  /// **'Total pagado'**
  String get loansKpiTotalPagado;

  /// No description provided for @loansSplitTitle.
  ///
  /// In es, this message translates to:
  /// **'Reparto interés / capital'**
  String get loansSplitTitle;

  /// No description provided for @loansSplitInteres.
  ///
  /// In es, this message translates to:
  /// **'Interés'**
  String get loansSplitInteres;

  /// No description provided for @loansSplitCapital.
  ///
  /// In es, this message translates to:
  /// **'Capital'**
  String get loansSplitCapital;

  /// No description provided for @loansSaldoChartTitle.
  ///
  /// In es, this message translates to:
  /// **'Saldo en el tiempo'**
  String get loansSaldoChartTitle;

  /// No description provided for @loansProximoPago.
  ///
  /// In es, this message translates to:
  /// **'Próximo pago'**
  String get loansProximoPago;

  /// No description provided for @loansFechaLiquidacion.
  ///
  /// In es, this message translates to:
  /// **'Fecha de liquidación'**
  String get loansFechaLiquidacion;

  /// No description provided for @loansSinLiquidacion.
  ///
  /// In es, this message translates to:
  /// **'No se liquida'**
  String get loansSinLiquidacion;

  /// No description provided for @loansNegAmortWarning.
  ///
  /// In es, this message translates to:
  /// **'Amortización negativa: la cuota no cubre los intereses.'**
  String get loansNegAmortWarning;

  /// No description provided for @loansLimitWarning.
  ///
  /// In es, this message translates to:
  /// **'Se alcanzó el límite de períodos proyectados.'**
  String get loansLimitWarning;

  /// No description provided for @loansColNum.
  ///
  /// In es, this message translates to:
  /// **'#'**
  String get loansColNum;

  /// No description provided for @loansColFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get loansColFecha;

  /// No description provided for @loansColDias.
  ///
  /// In es, this message translates to:
  /// **'Días'**
  String get loansColDias;

  /// No description provided for @loansColTasa.
  ///
  /// In es, this message translates to:
  /// **'Tasa'**
  String get loansColTasa;

  /// No description provided for @loansColInteres.
  ///
  /// In es, this message translates to:
  /// **'Interés'**
  String get loansColInteres;

  /// No description provided for @loansColSegCom.
  ///
  /// In es, this message translates to:
  /// **'Seg+Com'**
  String get loansColSegCom;

  /// No description provided for @loansColFeci.
  ///
  /// In es, this message translates to:
  /// **'FECI'**
  String get loansColFeci;

  /// No description provided for @loansColCapital.
  ///
  /// In es, this message translates to:
  /// **'Capital'**
  String get loansColCapital;

  /// No description provided for @loansColTotalPagado.
  ///
  /// In es, this message translates to:
  /// **'Total Pagado'**
  String get loansColTotalPagado;

  /// No description provided for @loansColSaldo.
  ///
  /// In es, this message translates to:
  /// **'Saldo'**
  String get loansColSaldo;

  /// No description provided for @loansColAbonoCapital.
  ///
  /// In es, this message translates to:
  /// **'Abono a capital'**
  String get loansColAbonoCapital;

  /// No description provided for @loansCapitalPayment.
  ///
  /// In es, this message translates to:
  /// **'Pago a capital'**
  String get loansCapitalPayment;

  /// No description provided for @loansCapitalPaymentTitle.
  ///
  /// In es, this message translates to:
  /// **'Pago a capital'**
  String get loansCapitalPaymentTitle;

  /// No description provided for @loansCapitalPaymentSub.
  ///
  /// In es, this message translates to:
  /// **'Abono extraordinario directo al capital del préstamo.'**
  String get loansCapitalPaymentSub;

  /// No description provided for @loansCapitalAmount.
  ///
  /// In es, this message translates to:
  /// **'Monto del abono'**
  String get loansCapitalAmount;

  /// No description provided for @loansCapitalDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha del abono'**
  String get loansCapitalDate;

  /// No description provided for @loansCapitalSaved.
  ///
  /// In es, this message translates to:
  /// **'Pago a capital registrado'**
  String get loansCapitalSaved;

  /// No description provided for @loansExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get loansExport;

  /// No description provided for @loansExportDone.
  ///
  /// In es, this message translates to:
  /// **'Plan exportado'**
  String get loansExportDone;

  /// No description provided for @loansExportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo exportar el plan.'**
  String get loansExportError;

  /// No description provided for @loansPlanEditableHint.
  ///
  /// In es, this message translates to:
  /// **'Toca el interés de un pago real para ajustarlo.'**
  String get loansPlanEditableHint;

  /// No description provided for @loansEditInteresTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar interés'**
  String get loansEditInteresTitle;

  /// No description provided for @loansEditInteresLabel.
  ///
  /// In es, this message translates to:
  /// **'Interés'**
  String get loansEditInteresLabel;

  /// No description provided for @loansInteresUpdated.
  ///
  /// In es, this message translates to:
  /// **'Interés actualizado; plan recalculado.'**
  String get loansInteresUpdated;

  /// No description provided for @loansTotalRow.
  ///
  /// In es, this message translates to:
  /// **'Totales'**
  String get loansTotalRow;

  /// No description provided for @loansCondicionesIntro.
  ///
  /// In es, this message translates to:
  /// **'Edita los tramos. El fin de cada tramo se calcula automáticamente.'**
  String get loansCondicionesIntro;

  /// No description provided for @loansCondicionApplied.
  ///
  /// In es, this message translates to:
  /// **'Condiciones actualizadas.'**
  String get loansCondicionApplied;

  /// No description provided for @loansEstrategiasEmpty.
  ///
  /// In es, this message translates to:
  /// **'Crea una estrategia para comparar su impacto.'**
  String get loansEstrategiasEmpty;

  /// No description provided for @loansAddStrategy.
  ///
  /// In es, this message translates to:
  /// **'+ Agregar estrategia'**
  String get loansAddStrategy;

  /// No description provided for @loansNewStrategyTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva estrategia'**
  String get loansNewStrategyTitle;

  /// No description provided for @loansColEstrategia.
  ///
  /// In es, this message translates to:
  /// **'Estrategia'**
  String get loansColEstrategia;

  /// No description provided for @loansColLiquida.
  ///
  /// In es, this message translates to:
  /// **'Liquida'**
  String get loansColLiquida;

  /// No description provided for @loansColTiempoGanado.
  ///
  /// In es, this message translates to:
  /// **'Tiempo ganado'**
  String get loansColTiempoGanado;

  /// No description provided for @loansColInteresAhorrado.
  ///
  /// In es, this message translates to:
  /// **'Interés ahorrado'**
  String get loansColInteresAhorrado;

  /// No description provided for @loansColEstado.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get loansColEstado;

  /// No description provided for @loansStrategyBest.
  ///
  /// In es, this message translates to:
  /// **'Mejor'**
  String get loansStrategyBest;

  /// No description provided for @loansStrategyTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get loansStrategyTypeLabel;

  /// No description provided for @loansStrategyNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get loansStrategyNameLabel;

  /// No description provided for @loansStrategyMontoLabel.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get loansStrategyMontoLabel;

  /// No description provided for @loansStrategyPctLabel.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje de la cuota'**
  String get loansStrategyPctLabel;

  /// No description provided for @loansStrategyMesLabel.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get loansStrategyMesLabel;

  /// No description provided for @loansStrategyFechaLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get loansStrategyFechaLabel;

  /// No description provided for @loansStrategyAbonoMensual.
  ///
  /// In es, this message translates to:
  /// **'Abono mensual'**
  String get loansStrategyAbonoMensual;

  /// No description provided for @loansStrategyCuotaPct.
  ///
  /// In es, this message translates to:
  /// **'% de la cuota'**
  String get loansStrategyCuotaPct;

  /// No description provided for @loansStrategyPagoUnico.
  ///
  /// In es, this message translates to:
  /// **'Pago único'**
  String get loansStrategyPagoUnico;

  /// No description provided for @loansStrategyAbonoAnual.
  ///
  /// In es, this message translates to:
  /// **'Abono anual'**
  String get loansStrategyAbonoAnual;

  /// No description provided for @loansMetaFechaTitle.
  ///
  /// In es, this message translates to:
  /// **'Meta de fecha'**
  String get loansMetaFechaTitle;

  /// No description provided for @loansMetaFechaHelp.
  ///
  /// In es, this message translates to:
  /// **'Calcula el abono mensual necesario para liquidar en esa fecha.'**
  String get loansMetaFechaHelp;

  /// No description provided for @loansRequiredExtra.
  ///
  /// In es, this message translates to:
  /// **'Abono mensual requerido: {monto}'**
  String loansRequiredExtra(String monto);

  /// No description provided for @loansMetaUnreachable.
  ///
  /// In es, this message translates to:
  /// **'No alcanzable con abonos mensuales.'**
  String get loansMetaUnreachable;

  /// No description provided for @loansApplyStrategy.
  ///
  /// In es, this message translates to:
  /// **'Aplicar estrategia'**
  String get loansApplyStrategy;

  /// No description provided for @loansStrategyApplied.
  ///
  /// In es, this message translates to:
  /// **'Estrategia aplicada.'**
  String get loansStrategyApplied;

  /// No description provided for @loansErrorStrategyMonto.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un monto válido.'**
  String get loansErrorStrategyMonto;

  /// No description provided for @loansNoImpact.
  ///
  /// In es, this message translates to:
  /// **'Sin ahorro'**
  String get loansNoImpact;

  /// No description provided for @loansMonthsUnit.
  ///
  /// In es, this message translates to:
  /// **'meses'**
  String get loansMonthsUnit;

  /// No description provided for @loansSinResultados.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get loansSinResultados;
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
    'that was used.',
  );
}
