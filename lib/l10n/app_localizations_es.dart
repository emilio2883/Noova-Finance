// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Noova Finance';

  @override
  String get navConsumo => 'Consumo';

  @override
  String get navPresupuestos => 'Presupuestos';

  @override
  String get navInicio => 'Inicio';

  @override
  String get navInicioLongPressHint => 'Inicio (mantén para voz)';

  @override
  String get navMetas => 'Metas';

  @override
  String get navNivel101 => 'Nivel 101';

  @override
  String get navNivelPro => 'Nivel Pro';

  @override
  String get navAjustes => 'Ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsGroupGeneral => 'General';

  @override
  String get settingsGroupGeneralSub => 'Gestión, búsqueda, seguridad y voz';

  @override
  String get settingsGroupApariencia => 'Apariencia';

  @override
  String get settingsGroupAparienciaSub => 'Tema de la aplicación';

  @override
  String get settingsGroupInversiones => 'Inversiones/Portafolio';

  @override
  String get settingsGroupInversionesSub =>
      'Portafolio y recordatorios de cuotas';

  @override
  String get settingsGroupDatos => 'Datos y respaldos';

  @override
  String get settingsGroupDatosSub =>
      'Importar, exportar, respaldar y restaurar';

  @override
  String get settingsGroupIdioma => 'Idioma';

  @override
  String get settingsGroupIdiomaSub => 'Idioma de la aplicación';

  @override
  String get settingsGroupAcerca => 'Acerca de';

  @override
  String get settingsGroupAcercaSub => 'Información y versión';

  @override
  String get langTitle => 'Idioma';

  @override
  String get langDescription => 'Elige el idioma de la aplicación.';

  @override
  String get langModeSystem => 'Auto (seguir el sistema)';

  @override
  String get langModeSpanish => 'Español';

  @override
  String get langModeEnglish => 'English';

  @override
  String get langHelper =>
      'Con «Auto» la app usa el idioma del sistema; si no es español ni inglés, usa español.';

  @override
  String get dashViewAnalysisTooltip => 'Ver análisis';

  @override
  String get dashLoadError => 'No pudimos cargar tu dashboard.';

  @override
  String get dashSectionComparativas => 'COMPARATIVOS';

  @override
  String get dashSectionInsights => 'INSIGHTS';

  @override
  String get dashSectionUpcoming => 'PRÓXIMOS PAGOS (30 DÍAS)';

  @override
  String get dashGlobalBudget => 'Presupuesto global';

  @override
  String dashGlobalBudgetUsed(int pct) {
    return '$pct% del presupuesto usado';
  }

  @override
  String dashBudgetAlert(String name, int percent, int threshold) {
    return '$name: $percent% (límite $threshold%)';
  }

  @override
  String get dashGoalsTitle => 'Metas de ahorro';

  @override
  String dashGoalsCount(int count) {
    return '$count metas';
  }

  @override
  String dashGoalsOf(String saved, String target) {
    return '$saved de $target';
  }

  @override
  String dashGoalExceeded(String name, int pct) {
    return '$name: meta superada ($pct%)';
  }

  @override
  String dashGoalReached(String name) {
    return '$name: meta alcanzada (100%)';
  }

  @override
  String dashGoalAlmost(String name, int pct) {
    return '$name: $pct% (¡casi!)';
  }

  @override
  String dashGoalProgress(String name, int pct) {
    return '$name: $pct%';
  }

  @override
  String get dashInvestments => 'Inversiones';

  @override
  String dashInvestmentValue(String value) {
    return 'Valor $value';
  }

  @override
  String dashInvestmentToday(String value) {
    return 'Hoy $value';
  }

  @override
  String get dashNetWorth => 'Patrimonio neto';

  @override
  String dashCashInvestments(String cash, String inv) {
    return 'Efectivo $cash · Inversiones $inv';
  }

  @override
  String get dashDebt => 'Deuda';

  @override
  String get dashDebtSubtitle => 'Saldo insoluto de préstamos activos';

  @override
  String get saldoDisponible => 'DISPONIBLE PARA GASTAR';

  @override
  String saldoTotal(String value) {
    return 'Saldo total: $value';
  }

  @override
  String saldoPending(String value) {
    return 'Comprometido esta quincena: $value';
  }

  @override
  String get utilidadIngresos => 'Ingresos';

  @override
  String get utilidadGastos => 'Gastos';

  @override
  String get utilidadUtilidad => 'Utilidad';

  @override
  String utilidadAhorro(String value) {
    return 'Incluye ahorro en metas: $value';
  }

  @override
  String quickAddBanner(String text) {
    return 'Dijiste: \"$text\"';
  }

  @override
  String get quickAddExpense => 'Gasto';

  @override
  String get quickAddIncome => 'Ingreso';

  @override
  String get quickAddDescLabel => 'Descripción (opcional)';

  @override
  String get quickAddDescHint => 'Ej. Supermercado, farmacia…';

  @override
  String get quickAddRecurring => 'Recurrente (cada mes)';

  @override
  String get quickAddRecurringSub => 'Se generará automáticamente cada mes';

  @override
  String get quickAddSaveAndAnother => 'Guardar y otro';

  @override
  String get quickAddSaveAndAnotherSub =>
      'Mantén la ventana abierta para seguir registrando';

  @override
  String get quickAddSave => 'Guardar';

  @override
  String get quickAddSavedNext => 'Guardado. Registra el siguiente.';

  @override
  String get amountHint => '0.00';

  @override
  String get amountPrefix => '\$ ';

  @override
  String get categoryHint => 'Categorías';

  @override
  String get categoryEmpty => 'Sin categorías';

  @override
  String categoryError(String e) {
    return 'Error: $e';
  }

  @override
  String get dateLabel => 'Fecha';

  @override
  String get invLotSectionTitle => 'Lotes';

  @override
  String get invLotAdd => 'Agregar lote';

  @override
  String get invLotEdit => 'Editar lote';

  @override
  String get invLotDelete => 'Borrar lote';

  @override
  String get invLotEmpty => 'Aún no hay lotes. Agrega la primera compra.';

  @override
  String get invLotDeleteConfirmTitle => 'Borrar lote';

  @override
  String get invLotDeleteConfirmBody =>
      '¿Borrar este lote? El costo promedio se recalculará.';

  @override
  String get invLotAdded => 'Lote agregado';

  @override
  String get invLotUpdated => 'Lote actualizado';

  @override
  String get invLotDeleted => 'Lote borrado';

  @override
  String get invLotSaveError => 'No se pudo guardar el lote.';

  @override
  String get invLotDate => 'Fecha';

  @override
  String get invLotChangeDate => 'Cambiar';

  @override
  String get invLotQuantity => 'Cantidad';

  @override
  String get invLotPricePerShare => 'Precio por acción';

  @override
  String get invLotCommissionOptional => 'Comisión (opcional)';

  @override
  String get invLotSave => 'Guardar';

  @override
  String get invLotCancel => 'Cancelar';

  @override
  String get invLotErrorQuantity => 'La cantidad debe ser mayor que 0.';

  @override
  String get invLotErrorPrice => 'El precio no puede ser negativo.';

  @override
  String get invLotErrorCommission => 'La comisión no puede ser negativa.';

  @override
  String get invLotSummaryTitle => 'Costo promedio ponderado';

  @override
  String get invLotSummaryTotalCost => 'Costo total';

  @override
  String get invLotSummaryShares => 'Acciones';

  @override
  String get invLotSummaryAvgPrice => 'Precio promedio';

  @override
  String get invLotManage => 'Gestionar lotes';

  @override
  String invLotCount(int count) {
    return '$count lotes';
  }

  @override
  String get lockBiometricUnlock => 'Desbloquear con biometría';

  @override
  String get lockBiometricReason => 'Desbloquea Noova Finance';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get commonCreate => 'Crear';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get commonApply => 'Aplicar';

  @override
  String get commonChange => 'Cambiar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonClear => 'Limpiar';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonAdd => 'Agregar';

  @override
  String get commonName => 'Nombre';

  @override
  String get commonAmount => 'Monto';

  @override
  String get commonType => 'Tipo';

  @override
  String get commonCategory => 'Categoría';

  @override
  String get commonSubcategory => 'Subcategoría';

  @override
  String get commonDescription => 'Descripción';

  @override
  String get commonMonthly => 'Mensual';

  @override
  String get commonBiweekly => 'Quincenal';

  @override
  String get commonExpense => 'Gasto';

  @override
  String get commonIncome => 'Ingreso';

  @override
  String get commonActive => 'Activa';

  @override
  String get commonYes => 'Sí';

  @override
  String get commonNo => 'No';

  @override
  String get commonAll => 'Todos';

  @override
  String appErrorGeneric(String e) {
    return 'Error: $e';
  }

  @override
  String get settingsAboutTitle => 'Acerca de';

  @override
  String get settingsAboutItemTitle => 'Acerca de Noova Finance';

  @override
  String get settingsAboutVersion =>
      'Versión 2.1.0 · 100% offline, datos locales';

  @override
  String get settingsAboutBody =>
      'Finanzas personales 100% offline. Tus datos nunca salen del dispositivo.';

  @override
  String get settingsPrivacyTitle => 'Política de privacidad';

  @override
  String get settingsPrivacySub => 'Cómo cuidamos tus datos';

  @override
  String get settingsPrivacyOpen => 'Abrir política completa';

  @override
  String get settingsAppearanceTitle => 'Apariencia';

  @override
  String get settingsAppearanceDarkMode => 'Modo oscuro';

  @override
  String get settingsAppearanceDarkModeSub => 'Desactiva para modo claro';

  @override
  String get settingsInvestmentsTitle => 'Inversiones y Portafolio';

  @override
  String get settingsInvestmentsShow =>
      'Mostrar Inversiones y Portafolio en Inicio';

  @override
  String get settingsInvestmentsShowSub =>
      'Tarjetas de portafolio y patrimonio neto';

  @override
  String get settingsInvestmentsNavReminder =>
      'Recordarme actualizar el valor de las cuotas';

  @override
  String get settingsInvestmentsNavReminderSub =>
      'Aviso mensual para fondos (nav)';

  @override
  String get settingsInvestmentsPortfolio => 'Abrir Inversiones y Portafolio';

  @override
  String get settingsInvestmentsPortfolioSub =>
      'Portafolio, valor y rentabilidad';

  @override
  String get lockEnterPin => 'Ingresa tu PIN';

  @override
  String lockWaitSeconds(int seconds) {
    return 'Espera $seconds s';
  }

  @override
  String get lockVerifying => 'Verificando…';

  @override
  String lockTooManyAttempts(int seconds) {
    return 'Demasiados intentos. Reintenta en $seconds s';
  }

  @override
  String get settingsDataPinReconfigureAfterRestore =>
      'Reconfigura tu PIN tras restaurar';

  @override
  String get settingsDataTitle => 'Datos y respaldos';

  @override
  String get settingsDataSectionImportExport => 'Importar/Exportar';

  @override
  String get settingsDataImportExcel => 'Importar Excel';

  @override
  String get settingsDataImportExcelSub =>
      'Cargar archivo Excel de tu Estado Financiero';

  @override
  String get settingsDataExportExcel => 'Exportar a Excel';

  @override
  String get settingsDataExportExcelSub =>
      'Guardar .xlsx en el dispositivo y abrir con Excel';

  @override
  String get settingsDataExportCsv => 'Exportar CSV';

  @override
  String get settingsDataExportCsvSub =>
      'Transacciones en .csv (abre en Excel)';

  @override
  String get settingsDataExportPdf => 'Exportar PDF (reporte)';

  @override
  String get settingsDataExportPdfSub =>
      'Reporte resumido del mes por categoría';

  @override
  String get settingsDataSectionBackup => 'Copia de seguridad';

  @override
  String get settingsDataBackupTitle => 'Respaldar datos';

  @override
  String get settingsDataBackupSub => 'Copia de seguridad local (.noova)';

  @override
  String get settingsDataRestoreTitle => 'Restaurar datos';

  @override
  String get settingsDataRestoreSub => 'Recuperar desde un respaldo .noova';

  @override
  String get settingsDataSectionDanger => 'Zona de peligro';

  @override
  String get settingsDataResetTitle => 'Borrar todos los datos';

  @override
  String get settingsDataResetSub =>
      'Deja la app en cero: datos, categorías, metas y nombre';

  @override
  String get settingsDataExportReadyTitle => 'Exportación lista';

  @override
  String settingsDataFileSaved(String path) {
    return 'Archivo guardado en:\n$path';
  }

  @override
  String get settingsDataOpenButton => 'Abrir';

  @override
  String get settingsDataShareButton => 'Compartir';

  @override
  String get settingsDataShareBackupText => 'Respaldo Noova Finance';

  @override
  String settingsDataErrorExport(String e) {
    return 'Error al exportar: $e';
  }

  @override
  String get settingsDataResetBody =>
      'Se eliminarán TODOS los datos: transacciones, categorías y subcategorías, presupuestos, metas y aportes, recurrentes, suscripciones e historial de importaciones. También se restablece tu nombre y perfil, y se reinicia el onboarding. La app quedará como nueva. Esta acción no se puede deshacer.';

  @override
  String get settingsDataResetConfirm => 'Borrar todo';

  @override
  String get settingsDataResetDone =>
      'App restablecida: todos los datos fueron eliminados';

  @override
  String get settingsDataPickRangeHelp => 'Elige el rango de meses a exportar';

  @override
  String settingsDataCsvGenerated(String name) {
    return 'CSV generado: $name';
  }

  @override
  String settingsDataErrorExportCsv(String e) {
    return 'Error al exportar CSV: $e';
  }

  @override
  String settingsDataPdfGenerated(String name) {
    return 'PDF generado: $name';
  }

  @override
  String settingsDataErrorExportPdf(String e) {
    return 'Error al exportar PDF: $e';
  }

  @override
  String settingsDataBackupCreated(String name) {
    return 'Respaldo creado: $name';
  }

  @override
  String settingsDataErrorBackup(String e) {
    return 'Error al respaldar: $e';
  }

  @override
  String get settingsDataRestoreBody =>
      'Esto reemplazará TODOS los datos actuales con el contenido del respaldo. ¿Continuar?';

  @override
  String get settingsDataRestoreConfirm => 'Restaurar';

  @override
  String get settingsDataReadFileError =>
      'No se pudo leer el archivo seleccionado';

  @override
  String get settingsDataRestoreDone => 'Datos restaurados';

  @override
  String settingsDataErrorRestore(String e) {
    return 'Error al restaurar: $e';
  }

  @override
  String get settingsDataNoBackups => 'Sin respaldos aún';

  @override
  String get settingsDataLastBackupToday => 'Último respaldo: hoy';

  @override
  String settingsDataLastBackupDays(int days) {
    return 'Último respaldo: hace $days día(s)';
  }

  @override
  String get settingsDataSectionTests => 'PRUEBAS';

  @override
  String get settingsDataSampleLoadTitle => 'Cargar datos de ejemplo';

  @override
  String get settingsDataSampleLoadSub =>
      'Rellena la app con datos de prueba (para tester)';

  @override
  String get settingsDataSampleClearTitle => 'Borrar datos de ejemplo';

  @override
  String get settingsDataSampleClearSub =>
      'Quita los datos de prueba sin rehacer el onboarding';

  @override
  String get settingsDataPrivacyNote =>
      'Tus datos se guardan solo en tu dispositivo y no se envían a ningún servidor.';

  @override
  String get settingsDataSampleLoadConfirmBody =>
      'Se agregarán categorías, movimientos, presupuestos, metas, suscripciones e inversiones de ejemplo. Úsalo en una instalación de prueba. ¿Continuar?';

  @override
  String get settingsDataSampleLoadButton => 'Cargar';

  @override
  String get settingsDataSampleClearConfirmBody =>
      'Se eliminarán TODOS los datos de prueba (movimientos, categorías, presupuestos, metas, suscripciones e inversiones). Tu perfil, PIN y preferencias se conservan y NO tendrás que rehacer el onboarding. ¿Continuar?';

  @override
  String get settingsDataSampleClearButton => 'Borrar ejemplos';

  @override
  String get settingsDataSampleLoaded => 'Datos de ejemplo cargados ✓';

  @override
  String get settingsDataSampleAlready =>
      'Ya existen datos de ejemplo; no se duplicaron.';

  @override
  String settingsDataSampleErrorLoad(String e) {
    return 'Error al cargar ejemplos: $e';
  }

  @override
  String get settingsDataSampleCleared => 'Datos de ejemplo eliminados ✓';

  @override
  String settingsDataSampleErrorClear(String e) {
    return 'Error al borrar ejemplos: $e';
  }

  @override
  String get settingsGeneralTitle => 'General';

  @override
  String get settingsGeneralSectionManagement => 'Gestión';

  @override
  String get settingsGeneralCategories => 'Categorías';

  @override
  String get settingsGeneralCategoriesSub => 'Principales y subcategorías';

  @override
  String get settingsGeneralBudgets => 'Presupuestos';

  @override
  String get settingsGeneralBudgetsSub => 'Límites por subcategoría';

  @override
  String get settingsGeneralRecurring => 'Recurrentes';

  @override
  String get settingsGeneralRecurringSub =>
      'Movimientos automáticos y próximos pagos';

  @override
  String get settingsGeneralSubscriptions => 'Suscripciones';

  @override
  String get settingsGeneralSubscriptionsSub =>
      'Total mensual/anual y recordatorios de cobro';

  @override
  String get settingsGeneralSectionSearch => 'Búsqueda';

  @override
  String get settingsGeneralSearch => 'Buscar movimientos';

  @override
  String get settingsGeneralSearchSub =>
      'Filtros por texto, categoría, fecha e importe';

  @override
  String get settingsGeneralSectionVoice => 'Voz';

  @override
  String get settingsGeneralSecurity => 'Seguridad';

  @override
  String get settingsGeneralPinSub => 'PIN de acceso';

  @override
  String get settingsGeneralVoiceTitle => 'Registro por voz';

  @override
  String get settingsGeneralVoiceSub => 'Dicta una transacción y confírmala';

  @override
  String get settingsGeneralVoiceTest => 'Probar registro por voz';

  @override
  String get settingsBiometricTitle => 'Desbloquear con biometría';

  @override
  String get settingsBiometricSub => 'Huella o rostro para desbloquear';

  @override
  String get settingsBiometricNeedsPin => 'Configura un PIN primero';

  @override
  String get settingsBiometricUnsupported =>
      'Este dispositivo no admite biometría';

  @override
  String get settingsBiometricNotEnrolled =>
      'Añade una huella o rostro en los ajustes del sistema';

  @override
  String get settingsBiometricActivateReason =>
      'Confirma tu identidad para activar la biometría';

  @override
  String get settingsBiometricEnableFailed => 'No se pudo activar la biometría';

  @override
  String get pinCurrent => 'PIN actual';

  @override
  String get pinNew => 'Nuevo PIN';

  @override
  String get pinContinue => 'Continuar';

  @override
  String get pinIncorrect => 'PIN incorrecto';

  @override
  String get pinConfirm => 'Confirmar PIN';

  @override
  String get pinMismatch => 'Los PIN no coinciden';

  @override
  String get pinSaved => 'PIN guardado';

  @override
  String get pinLabel => 'PIN (4-6 dígitos)';

  @override
  String get pinTitle => 'Seguridad';

  @override
  String get pinHasPin => 'Tienes un PIN configurado.';

  @override
  String get pinNoPin => 'Configura un PIN para bloquear la app.';

  @override
  String get pinChange => 'Cambiar PIN';

  @override
  String get pinRemove => 'Quitar PIN';

  @override
  String get pinConfigure => 'Configurar PIN';

  @override
  String get onboardWelcomeTitle => 'Bienvenido a Noova Finance';

  @override
  String get onboardWelcomeBody =>
      'Controla tus finanzas personales, 100% offline. Registra gastos en segundos y entiende tu dinero por quincena, mes y año.';

  @override
  String get onboardStart => 'Comenzar';

  @override
  String get onboardHowToStartTitle => '¿Cómo quieres empezar?';

  @override
  String get onboardHowToStartBody =>
      'Puedes importar tu Excel de finanzas o comenzar desde cero y crear tus categorías.';

  @override
  String get onboardImportExcel => 'Importar mi Excel';

  @override
  String get onboardStartFromScratch => 'Empezar de cero';

  @override
  String get onboardProfileTitle => 'Tu perfil (opcional)';

  @override
  String get onboardProfileBody =>
      'Agrega tu nombre y foto para personalizar el saludo en Inicio. Puedes cambiarlo luego tocando tu avatar.';

  @override
  String get onboardNameLabel => 'Tu nombre';

  @override
  String get onboardContinue => 'Continuar';

  @override
  String get onboardSkip => 'Omitir por ahora';

  @override
  String get onboardProtectTitle => 'Protege tu app (opcional)';

  @override
  String get onboardProtectBody =>
      'Puedes activar un PIN o biometría más tarde en Ajustes → Seguridad. Tus datos se guardan solo en tu dispositivo.';

  @override
  String get onboardDone => 'Listo';

  @override
  String get onboardReadyTitle => '¡Estás listo!';

  @override
  String get onboardReadyBody =>
      '¿Deseas cargar datos de ejemplo para ver todo el valor de la app? Si no, empezarás a cargar tus datos manualmente.';

  @override
  String get onboardManualStart => 'Comenzar manual';

  @override
  String get onboardLoadSample => 'Cargar datos de ejemplo';

  @override
  String get onboardFeaturesTitle => 'Todo lo que puedes hacer';

  @override
  String get onboardFeaturesSubtitle =>
      'Herramientas pensadas para tus finanzas personales.';

  @override
  String get importTitle => 'Importar Excel';

  @override
  String get importIntroBody =>
      'Selecciona tu archivo Excel de finanzas. Puedes importar varios archivos; cada importación queda registrada y no duplica datos del mismo archivo.';

  @override
  String get importImporting => 'Importando…';

  @override
  String get importSelectFile => 'Seleccionar archivo';

  @override
  String get importCompleted => 'Importación completada';

  @override
  String importFileLabel(String name) {
    return 'Archivo: $name';
  }

  @override
  String importTransactionsImported(int count) {
    return 'Transacciones importadas: $count';
  }

  @override
  String importDuplicatesSkipped(int count) {
    return 'Duplicados omitidos: $count';
  }

  @override
  String importUnknownRows(String rows) {
    return 'Filas no reconocidas: $rows';
  }

  @override
  String get importBackToSettings => 'Volver a Ajustes';

  @override
  String importError(String error) {
    return 'Error al importar: $error';
  }

  @override
  String get importHistoryTitle => 'HISTORIAL DE IMPORTACIONES';

  @override
  String get importNoImports => 'Aún no has importado archivos.';

  @override
  String importRecordSubtitle(String date, int imported, int skipped) {
    return '$date · $imported importadas · $skipped duplicadas';
  }

  @override
  String get importDeleteHistoryTooltip => 'Borrar del historial';

  @override
  String get searchHint => 'Buscar en descripciones…';

  @override
  String searchCategoriesCount(int count) {
    return 'Categorías ($count)';
  }

  @override
  String get searchOnlyRecurring => 'Solo recurrentes';

  @override
  String get searchDatesLabel => 'Fechas';

  @override
  String get searchAmountLabel => 'Importe';

  @override
  String searchSummary(int count, String income, String expense) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimientos · Ingresos $income · Gastos $expense',
      one: '1 movimiento · Ingresos $income · Gastos $expense',
    );
    return '$_temp0';
  }

  @override
  String get searchNoResults => 'Sin resultados';

  @override
  String get searchNoResultsHint => 'Ajusta los filtros o busca otro término.';

  @override
  String get searchLoadError => 'No pudimos cargar los resultados.';

  @override
  String get searchNoCategory => 'Sin categoría';

  @override
  String get searchRecurring => 'recurrente';

  @override
  String get searchAmountRange => 'Rango de importe';

  @override
  String get searchMin => 'Mínimo';

  @override
  String get searchMax => 'Máximo';

  @override
  String get subsPaymentScheduled => 'Pago programado';

  @override
  String get subsFallbackLabel => 'Suscripción';

  @override
  String get subsCharge => 'Cargo';

  @override
  String get subsTitle => 'Suscripciones';

  @override
  String get subsNew => 'Nueva suscripción';

  @override
  String get subsTotalMonthly => 'Total mensual';

  @override
  String get subsAnnualProjection => 'Proyección anual';

  @override
  String subsPossibleDuplicates(String names) {
    return 'Posibles duplicadas: $names';
  }

  @override
  String subsListHeader(int count) {
    return 'SUSCRIPCIONES ($count)';
  }

  @override
  String get subsEmptyTitle => 'Sin suscripciones';

  @override
  String get subsEmptyMessage =>
      'Agrega tus servicios recurrentes para ver su costo real.';

  @override
  String get subsDeleteTitle => 'Borrar suscripción';

  @override
  String get subsDeleteConfirm => '¿Eliminar esta suscripción?';

  @override
  String get subsDeleteButton => 'Borrar';

  @override
  String get subsNoNext => 'Sin próxima';

  @override
  String subsSubtitle(String category, String freq, String next) {
    return '$category · $freq · Próx: $next';
  }

  @override
  String subsReminderSuffix(int days) {
    return ' · aviso ${days}d antes';
  }

  @override
  String get subsPausedSuffix => ' · PAUSADA';

  @override
  String get voiceNewSubcategory => 'Nueva subcategoría';

  @override
  String get voiceNewCategory => 'Nueva categoría';

  @override
  String get voiceParentCategory => 'Categoría principal';

  @override
  String get voiceSubcategoryCreated => 'Subcategoría creada';

  @override
  String get voiceCategoryCreated => 'Categoría creada';

  @override
  String get voiceFirstCreateExpenseCategory =>
      'Primero crea una categoría de gasto.';

  @override
  String get voiceNewBudget => 'Nuevo presupuesto';

  @override
  String get voicePeriodBiweekly => 'Por quincena';

  @override
  String get voicePeriodRecurring => 'Recurrente';

  @override
  String get voiceBudgetSaved => 'Presupuesto guardado';

  @override
  String get voiceNewGoal => 'Nueva meta';

  @override
  String get voiceGoalName => 'Nombre de la meta';

  @override
  String get voiceGoalTarget => 'Objetivo';

  @override
  String get voicePeriodManual => 'Manual';

  @override
  String get voiceGoalCreated => 'Meta creada';

  @override
  String get voiceMicDenied =>
      'Permiso de micrófono denegado. Actívalo en Ajustes del sistema para usar la voz.';

  @override
  String voiceError(String message) {
    return 'Error de voz: $message';
  }

  @override
  String get voiceUnavailable =>
      'El reconocimiento de voz no está disponible en este dispositivo.';

  @override
  String get voiceNothingHeard => 'No se escuchó nada. Intenta de nuevo.';

  @override
  String get voiceAmountNotUnderstood =>
      'No entendí el monto, intenta otra vez.';

  @override
  String get voiceTitle => 'Registro por voz';

  @override
  String get voiceHint => 'Di algo como “gasté 20.50 en supermercado”.';

  @override
  String get voiceListening => 'Escuchando…';

  @override
  String get voiceStop => 'Detener';

  @override
  String get txnDeleteTitle => 'Eliminar transacción';

  @override
  String get txnDeleteConfirm =>
      '¿Seguro que deseas eliminar esta transacción?';

  @override
  String get txnTitle => 'Transacción';

  @override
  String get txnRecurringHint =>
      'Recurrente mensual · cambiar el monto actualiza la regla automática';

  @override
  String get txnMakeRecurring => 'Definir como recurrente';

  @override
  String get txnMakeRecurringSub =>
      'Crea una regla a partir de este movimiento';

  @override
  String get txnSalaryDeductionsTitle => 'Deducciones de ley';

  @override
  String get txnSalaryDeductionsSub =>
      'Ajusta ISR, Seguro Social y Seguro Educativo de este salario.';

  @override
  String get txnSalaryIsr => 'ISR';

  @override
  String get txnSalarySocialSecurity => 'Seguro Social';

  @override
  String get txnSalaryEducation => 'Seguro Educativo';

  @override
  String txnSalaryNet(Object amount) {
    return 'Neto estimado: $amount';
  }

  @override
  String get txnRecurringCreated => 'Recurrente creado y vinculado';

  @override
  String get txnSaveChanges => 'Guardar cambios';

  @override
  String profileGreeting(String name) {
    return 'Hola, $name!';
  }

  @override
  String get profileYou => 'tú';

  @override
  String get profileTitle => 'Tu perfil';

  @override
  String get profileNamePrompt => '¿Cómo te llamas?';

  @override
  String get profileChangePhoto => 'Cambiar foto';

  @override
  String get periodQuincena => 'Quincena';

  @override
  String get periodMonth => 'Mes';

  @override
  String get periodYear => 'Año';

  @override
  String periodYearLabel(String year) {
    return 'Año $year';
  }

  @override
  String get periodPrev => 'Periodo anterior';

  @override
  String get periodNext => 'Periodo siguiente';

  @override
  String get errorStateDefault => 'Algo salió mal.';

  @override
  String get errorStateRetry => 'Reintentar';

  @override
  String get fabAddMove => 'Agregar movimiento (mantén presionado para mover)';

  @override
  String get categoriesNewTitle => 'Nueva categoría';

  @override
  String get categoriesIsGroup => 'Es categoría principal';

  @override
  String get categoriesIsGroupSub => 'Agrupa subcategorías';

  @override
  String get categoriesParentLabel => 'Categoría principal';

  @override
  String get categoriesNoParent => 'Sin principal';

  @override
  String get categoriesRename => 'Renombrar';

  @override
  String categoriesMoveTitle(String name) {
    return 'Mover \"$name\"';
  }

  @override
  String get categoriesNoParentTop => 'Sin principal (nivel superior)';

  @override
  String get categoriesDeleteTitle => 'Eliminar categoría';

  @override
  String categoriesDeleteConfirm(String name) {
    return '¿Eliminar \"$name\"? Las transacciones existentes conservarán su registro.';
  }

  @override
  String get categoriesMoveTo => 'Mover a...';

  @override
  String get categoriesHide => 'Ocultar';

  @override
  String get categoriesShow => 'Mostrar';

  @override
  String get categoriesUnfavorite => 'Quitar de favoritos';

  @override
  String get categoriesFavorite => 'Marcar favorito';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String categoriesSubcount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategorías',
      one: '1 subcategoría',
    );
    return '$_temp0';
  }

  @override
  String get categoriesVariable => 'Variable';

  @override
  String get categoriesFixed => 'Fija';

  @override
  String get categoriesEmptySub => 'Sin subcategorías. Agrega una con +';

  @override
  String get budgetNeedCategory =>
      'Primero crea una categoría principal en Ajustes > Categorías.';

  @override
  String get budgetNewTitle => 'Nuevo presupuesto';

  @override
  String get budgetEditTitle => 'Editar presupuesto';

  @override
  String get budgetCategoryPrincipal => 'Categoría (principal)';

  @override
  String get budgetSelectCategory => 'Selecciona la categoría';

  @override
  String get budgetNewCategory => '＋ Nueva categoría…';

  @override
  String get budgetNewPrincipalCategory => 'Nueva categoría principal';

  @override
  String get budgetSelectSubcategory => 'Selecciona la subcategoría';

  @override
  String get budgetNewSubcategory => '＋ Nueva subcategoría…';

  @override
  String get budgetNewSubcategoryTitle => 'Nueva subcategoría';

  @override
  String get budgetPeriod => 'Periodo';

  @override
  String get budgetPerBiweekly => 'Por quincena';

  @override
  String get budgetRecurring => 'Recurrente';

  @override
  String get budgetAmount => 'Monto del presupuesto';

  @override
  String get budgetAlertLimit => 'Límite de alerta (%)';

  @override
  String get budgetTitle => 'Presupuestos';

  @override
  String get budgetCreate => 'Crear presupuesto';

  @override
  String get budgetSummary => 'Resumen de presupuestos';

  @override
  String budgetAtRisk(int count) {
    return '$count en riesgo';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Gastado $spent de $limit';
  }

  @override
  String get budgetEmptyTitle => 'Crea tu primer presupuesto';

  @override
  String get budgetEmptyMessage =>
      'Elige una subcategoría y define el monto y el límite de alerta.';

  @override
  String get budgetPeriodBiweek => 'quincena';

  @override
  String get budgetPeriodMonth => 'mes';

  @override
  String budgetSpentLimitPeriod(String spent, String limit, String period) {
    return 'Gastado $spent · Límite $limit / $period';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Queda $amount';
  }

  @override
  String budgetOver(String amount) {
    return 'Excedido $amount';
  }

  @override
  String get budgetEditorTitle => 'Presupuestos por quincena';

  @override
  String get budgetEditorSubtitle =>
      'Monto y límite de alerta (%) por subcategoría';

  @override
  String get budgetLimitPercent => 'Límite %';

  @override
  String get budgetSave => 'Guardar presupuestos';

  @override
  String get budgetFocusTitle => 'Enfoque de presupuesto';

  @override
  String get budgetFocusZeroBased => 'Base cero';

  @override
  String get budgetFocusEmptyGuide =>
      'Registra ingresos este mes para ver la guía Base cero y 50/30/20.';

  @override
  String budgetFocusAssigned(String assigned, String total, String unassigned) {
    return 'Base cero: asignado $assigned de $total · sin asignar $unassigned';
  }

  @override
  String budgetFocusExceeded(String assigned, String total, String exceeded) {
    return 'Base cero: asignado $assigned de $total · excedido $exceeded';
  }

  @override
  String budgetRule503020(String needs, String wants, String savings) {
    return 'Regla 50/30/20 → Necesidades $needs · Gustos $wants · Ahorro $savings';
  }

  @override
  String get chartTitle => 'Análisis';

  @override
  String get chartLoadError => 'No pudimos cargar el análisis.';

  @override
  String get chartMonthJan => 'Ene';

  @override
  String get chartMonthFeb => 'Feb';

  @override
  String get chartMonthMar => 'Mar';

  @override
  String get chartMonthApr => 'Abr';

  @override
  String get chartMonthMay => 'May';

  @override
  String get chartMonthJun => 'Jun';

  @override
  String get chartMonthJul => 'Jul';

  @override
  String get chartMonthAug => 'Ago';

  @override
  String get chartMonthSep => 'Sep';

  @override
  String get chartMonthOct => 'Oct';

  @override
  String get chartMonthNov => 'Nov';

  @override
  String get chartMonthDec => 'Dic';

  @override
  String get chartOthers => 'Otros';

  @override
  String get chartExpensesByCategory => 'Gastos por categoría';

  @override
  String get chartNoExpenses => 'Sin gastos';

  @override
  String get chartNoExpensesMessage =>
      'No hay gastos registrados en este periodo.';

  @override
  String get chartDonutSemantics => 'Gráfico de dona de gastos por categoría';

  @override
  String get chartCumulativeBalance => 'Saldo acumulado';

  @override
  String get chartLast12Months => 'Últimos 12 meses';

  @override
  String get chartLineSemantics => 'Gráfico de línea del saldo acumulado';

  @override
  String get chartIncomeVsExpenses => 'Ingresos vs Gastos';

  @override
  String get chartNoMovements => 'Sin movimientos';

  @override
  String get chartNoMovementsMessage =>
      'No hay ingresos ni gastos en los últimos meses.';

  @override
  String get chartBarsSemantics =>
      'Gráfico de barras de ingresos contra gastos por mes';

  @override
  String get chartIncomeLegend => 'Ingresos';

  @override
  String get chartExpensesLegend => 'Gastos';

  @override
  String get comparativeTitle => 'Comparativos';

  @override
  String comparativeVsPrevious(String label) {
    return '$label vs periodo anterior';
  }

  @override
  String get comparativeAvgDaily => 'Gasto promedio diario';

  @override
  String get comparativeAvgMonth3m => 'Gasto promedio por mes (3m)';

  @override
  String get comparativeAvgBiweek3m => 'Gasto promedio por quincena (3m)';

  @override
  String get comparativeAvgIncomeMonth3m => 'Ingreso promedio por mes (3m)';

  @override
  String comparativeSpendTrend(String pct) {
    return 'Tendencia del gasto vs promedio 3 meses: $pct%';
  }

  @override
  String comparativeTopRise(String name, String amount) {
    return 'Subió más: $name (+$amount)';
  }

  @override
  String comparativeTopFall(String name, String amount) {
    return 'Bajó más: $name (-$amount)';
  }

  @override
  String dashCatCardMonthSpend(String amount) {
    return 'Gasto del mes: $amount';
  }

  @override
  String get dashCatCardAddExpense => 'Agregar gasto';

  @override
  String get dashCatCardBudget => 'Presupuesto';

  @override
  String dashCatCardPercentOfMonth(String pct) {
    return '$pct% del mes';
  }

  @override
  String dashCatCardBudgetAmount(String amount) {
    return 'Presupuesto: $amount';
  }

  @override
  String get dashRecentEmpty =>
      'Sin transacciones todavía.\n¡Registra la primera con el botón +!';

  @override
  String get dashRecentNoCategory => 'Sin categoría';

  @override
  String get goalsNewGoal => 'Nueva meta';

  @override
  String get goalsEditGoal => 'Editar meta';

  @override
  String get goalsNameLabel => 'Nombre (ej. Viaje, Fondo de emergencia)';

  @override
  String get goalsTargetAmountLabel => 'Monto objetivo';

  @override
  String get goalsPeriodMonthsLabel => 'Periodo en meses (opcional)';

  @override
  String get goalsContributionPeriod => 'Periodo de aporte';

  @override
  String get goalsPeriodManual => 'Manual';

  @override
  String get goalsPeriodBiweekly => 'Por quincena';

  @override
  String get goalsPeriodRecurring => 'Recurrente';

  @override
  String get goalsDeleteTitle => 'Eliminar meta';

  @override
  String goalsDeleteConfirm(String name) {
    return '¿Eliminar \"$name\" y sus aportes?';
  }

  @override
  String goalsContributeTo(String name) {
    return 'Aportar a $name';
  }

  @override
  String get goalsContributeAmountLabel => 'Monto a aportar';

  @override
  String get goalsContribute => 'Aportar';

  @override
  String goalsUseSavingsOf(String name) {
    return 'Usar ahorro de $name';
  }

  @override
  String get goalsUseAmountLabel => 'Monto a usar';

  @override
  String get goalsExpenseCategoryLabel => 'Categoría del gasto';

  @override
  String get goalsRegisterExpense => 'Registrar gasto';

  @override
  String goalsUseDescription(String name) {
    return 'Uso de meta $name';
  }

  @override
  String goalsContributionsTo(String name) {
    return 'Aportes a $name';
  }

  @override
  String get goalsNoContributions => 'Aún no hay aportes';

  @override
  String get goalsDeleteContributionTooltip => 'Eliminar aporte';

  @override
  String get goalsTitle => 'Metas de ahorro';

  @override
  String get goalsCreateGoal => 'Crear meta';

  @override
  String get goalsLoadError => 'No pudimos cargar tus metas.';

  @override
  String get goalsSummaryTitle => 'Resumen de metas';

  @override
  String goalsGlobalPercent(int pct) {
    return '$pct% global';
  }

  @override
  String goalsSavedOf(String saved, String target) {
    return 'Ahorrado $saved de $target';
  }

  @override
  String goalsCountSummary(int total, int done) {
    return '$total metas · $done completadas';
  }

  @override
  String get goalsEmptyTitle => 'Aún no tienes metas';

  @override
  String get goalsEmptyMessage => 'Crea tu primera meta con el botón de abajo.';

  @override
  String get goalsInProgressSection => 'METAS EN CURSO';

  @override
  String goalsCompletedSection(int count) {
    return 'COMPLETADAS ($count)';
  }

  @override
  String get goalsUseSavings => 'Usar ahorro';

  @override
  String get goalsModeAuto => 'Automático';

  @override
  String get goalsModeManual => 'Manual';

  @override
  String goalsMonthlyPlan(String mode, String amount, int months) {
    return '$mode: $amount/mes · $months meses';
  }

  @override
  String goalsNeededPerPeriod(String amount) {
    return 'Aporte/quincena necesario: $amount';
  }

  @override
  String goalsTargetDate(String date) {
    return 'Fecha objetivo: $date';
  }

  @override
  String get goalsContributions => 'Aportes';

  @override
  String get recurringDeleteTitle => 'Borrar regla';

  @override
  String get recurringDeleteConfirm =>
      '¿Eliminar esta regla recurrente? Las transacciones ya generadas se conservan.';

  @override
  String get recurringDelete => 'Borrar';

  @override
  String get recurringRule => 'Regla';

  @override
  String recurringCopyLabel(String name) {
    return '$name (copia)';
  }

  @override
  String get recurringTitle => 'Recurrentes';

  @override
  String get recurringNewRule => 'Nueva regla';

  @override
  String get recurringCommittedPerMonth => 'Comprometido por mes';

  @override
  String get recurringSearchHint => 'Buscar regla por nombre o categoría…';

  @override
  String get recurringLoadError => 'No pudimos cargar las reglas recurrentes.';

  @override
  String recurringRulesCount(int count) {
    return 'REGLAS ($count)';
  }

  @override
  String get recurringEmptyTitle => 'Sin reglas recurrentes';

  @override
  String get recurringEmptyMessage =>
      'Crea una regla para generar movimientos automáticamente.';

  @override
  String get recurringUpcomingSection => 'PRÓXIMOS PAGOS · vista 90 días';

  @override
  String get recurringNoUpcoming => 'Sin pagos programados.';

  @override
  String recurringFreqMonthly(int day) {
    return 'Mensual · día $day';
  }

  @override
  String recurringFreqBiweekly(int day) {
    return 'Quincenal · día $day';
  }

  @override
  String get recurringNoNextDate => 'Sin próxima fecha';

  @override
  String recurringNextDate(String date) {
    return 'Próx: $date';
  }

  @override
  String get recurringInactive => 'Pausada';

  @override
  String get recurringDuplicate => 'Duplicar';

  @override
  String get recurringSkipNext => 'Omitir siguiente';

  @override
  String get recurringNewCategory => 'Nueva categoría';

  @override
  String get recurringParentCategory => 'Categoría principal';

  @override
  String get recurringNewParentCategory => 'Nueva categoría principal';

  @override
  String recurringSubcategoryOf(String name) {
    return 'Subcategoría de $name';
  }

  @override
  String get recurringCategoryExisting => 'Categoría (existente)';

  @override
  String get recurringSelectCategory => 'Selecciona la categoría';

  @override
  String get recurringNewCategoryEllipsis => '＋ Nueva categoría…';

  @override
  String get recurringPeriodManual => 'Manual';

  @override
  String get recurringPeriodBiweekly => 'Por quincena';

  @override
  String get recurringPeriodRecurring => 'Recurrente';

  @override
  String get recurringNewSubscription => 'Nueva suscripción';

  @override
  String get recurringEditSubscription => 'Editar suscripción';

  @override
  String get recurringSubscriptionLabel => 'Suscripción (nueva subcategoría)';

  @override
  String get recurringSubscriptionHint => 'Ej. Netflix, Spotify, Seguro';

  @override
  String get recurringPeriodicity => 'Periodicidad';

  @override
  String get recurringActivationDay => 'Día de activación';

  @override
  String recurringDayN(int day) {
    return 'Día $day';
  }

  @override
  String get recurringSaving => 'Guardando…';

  @override
  String get recurringNewRuleRecurring => 'Nueva regla recurrente';

  @override
  String get recurringEditRule => 'Editar regla';

  @override
  String get recurringLabelOptional => 'Etiqueta (opcional)';

  @override
  String get recurringLabelHint => 'Ej. Netflix, Renta, Seguro';

  @override
  String get recurringHasEndDate => 'Tiene fecha de fin';

  @override
  String quincenalYearLabel(int year) {
    return 'Año $year';
  }

  @override
  String get quincenalCategories => 'Categorías';

  @override
  String quincenalCategoriesCount(int count) {
    return 'Categorías ($count)';
  }

  @override
  String get quincenalAmountRange => 'Rango de importe';

  @override
  String get quincenalMin => 'Mínimo';

  @override
  String get quincenalMax => 'Máximo';

  @override
  String get quincenalLoadError => 'No pudimos cargar el consumo.';

  @override
  String get quincenalViewQuincena => 'Quincena';

  @override
  String get quincenalViewMonth => 'Mes';

  @override
  String get quincenalViewYear => 'Año';

  @override
  String get quincenalIncomeByCategory => 'INGRESOS POR CATEGORÍA';

  @override
  String get quincenalExpenseByCategory => 'GASTOS POR CATEGORÍA';

  @override
  String get quincenalNoDataInPeriod => 'Sin datos en el periodo';

  @override
  String get quincenalVsPrevious => 'VS PERÍODO ANTERIOR';

  @override
  String quincenalExpensesCompare(String cur, String prev, String pct) {
    return 'Gastos $cur vs $prev ($pct)';
  }

  @override
  String get quincenalNoIncreases => 'Sin aumentos vs el periodo anterior';

  @override
  String get quincenalDates => 'Fechas';

  @override
  String get quincenalAmount => 'Importe';

  @override
  String quincenalMovementsCount(int count) {
    return 'MOVIMIENTOS ($count)';
  }

  @override
  String get quincenalSelectHint =>
      'Mantén presionado un movimiento para seleccionar varios.';

  @override
  String quincenalSelectedCount(Object count) {
    return '$count seleccionados';
  }

  @override
  String get quincenalDeleteSelectedTitle => 'Eliminar movimientos';

  @override
  String quincenalDeleteSelectedBody(Object count) {
    return '¿Eliminar $count movimientos? Esta acción no se puede deshacer.';
  }

  @override
  String get quincenalOnlyRecurring => 'Solo recurrentes';

  @override
  String get quincenalNoMovements => 'Sin movimientos con estos filtros';

  @override
  String quincenalNet(String amount) {
    return 'Neto $amount';
  }

  @override
  String get quincenalNoCategory => 'Sin categoría';

  @override
  String invNavDialogTitle(String name) {
    return 'Valor de la cuota · $name';
  }

  @override
  String get invFieldNavValue => 'Valor de la cuota';

  @override
  String invFieldDate(String date) {
    return 'Fecha: $date';
  }

  @override
  String invManualDialogTitle(String name) {
    return 'Valor actual · $name';
  }

  @override
  String get invFieldCurrentValue => 'Valor actual';

  @override
  String invContributionDialogTitle(String name) {
    return 'Registrar aporte · $name';
  }

  @override
  String get invFieldContributionAmount => 'Monto del aporte';

  @override
  String get invFieldMonthNavValue => 'Valor de la cuota del mes';

  @override
  String get invContributionCashTitle => 'Descontar del efectivo';

  @override
  String get invContributionCashSub => 'Registra transferencia (no es gasto)';

  @override
  String get invContributionSubmit => 'Aportar';

  @override
  String get invModeMarket => 'Mercado (ticker)';

  @override
  String get invModeNav => 'Fondo (valor de cuota)';

  @override
  String get invModeManual => 'Manual (valor fijo)';

  @override
  String get invAddAsset => 'Agregar activo';

  @override
  String get invEditAsset => 'Editar activo';

  @override
  String get invDeleteAsset => 'Eliminar activo';

  @override
  String invDeleteConfirm(String name) {
    return '¿Eliminar $name? No borra los aportes ya registrados.';
  }

  @override
  String get invFieldValuationType => 'Tipo de valoración';

  @override
  String get invSaving => 'Guardando…';

  @override
  String get invRegisterContribution => 'Registrar aporte';

  @override
  String get invUpdateNavValue => 'Actualizar valor de la cuota';

  @override
  String get invUpdateValue => 'Actualizar valor';

  @override
  String get invFieldTicker => 'Ticker';

  @override
  String get invFieldAssetClass => 'Clase de activo';

  @override
  String get invFieldCurrency => 'Moneda';

  @override
  String get invFieldBrokerOptional => 'Broker (opcional)';

  @override
  String get invFieldNameFundHint => 'Nombre (ej. Fondo Progreso)';

  @override
  String get invFieldNameManualHint => 'Nombre (ej. CD / Renta fija)';

  @override
  String get invFieldUnits => 'Nº de cuotas';

  @override
  String get invFieldInvestedCapital => 'Capital aportado';

  @override
  String invDateNavRow(String date) {
    return 'Cuota: $date';
  }

  @override
  String invDateValueRow(String date) {
    return 'Valor: $date';
  }

  @override
  String get invTitle => 'Inversiones y Portafolio';

  @override
  String get invMovementsTooltip => 'Movimientos';

  @override
  String get invRegisterDividend => 'Registrar dividendo';

  @override
  String get invRegisterSale => 'Registrar venta';

  @override
  String get invRefreshPrices => 'Refrescar precios';

  @override
  String get invNotifTitle => 'Actualizar valor de cuotas';

  @override
  String invNotifBody(String name) {
    return 'Actualiza la cuota de $name';
  }

  @override
  String get invPricesNotConfigured =>
      'Precios no configurados (FINNHUB_API_KEY).';

  @override
  String get invPricesFetchFailed =>
      'No se pudo obtener precios (revisa conexión o la API key).';

  @override
  String invPricesUpdated(int ok, int total) {
    return 'Precios actualizados: $ok de $total.';
  }

  @override
  String get invLoadError => 'No pudimos cargar tu portafolio.';

  @override
  String get invEmptyTitle => 'Aún no tienes inversiones';

  @override
  String get invEmptyMessage =>
      'Agrega tu primer activo para ver su valor y rentabilidad.';

  @override
  String get invPortfolioValue => 'Valor del portafolio';

  @override
  String invPortfolioToday(String value, String pct) {
    return 'Hoy $value ($pct%)';
  }

  @override
  String invUpdatedAgo(String ago) {
    return 'Actualizado $ago';
  }

  @override
  String invOverdueNav(String name) {
    return 'Actualiza la cuota de 「$name」';
  }

  @override
  String invOverdueLastDays(int days) {
    return '(última hace $days días)';
  }

  @override
  String get invDistributionTitle => 'Distribución y rentabilidad';

  @override
  String invPnlCost(String pnl, String cost) {
    return 'P&L $pnl · Costo $cost';
  }

  @override
  String invPositionsHeader(int count) {
    return 'POSICIONES ($count)';
  }

  @override
  String invSubtitleNav(String units, String nav, String weight) {
    return '$units cuotas · cuota $nav · peso $weight%';
  }

  @override
  String invSubtitleManual(String weight) {
    return 'Valor manual · peso $weight%';
  }

  @override
  String get invUpdateNavShort => 'Actualizar cuota';

  @override
  String get invFieldAsset => 'Activo';

  @override
  String get invFieldTickerOptional => 'Ticker (opcional)';

  @override
  String get invDividendRecurringTitle => 'Recurrente (mensual)';

  @override
  String get invDividendRecurringSub => 'Se registra solo cada mes';

  @override
  String get invDividendSavedRecurring =>
      'Dividendo recurrente registrado (mensual)';

  @override
  String get invDividendSaved => 'Dividendo registrado como ingreso';

  @override
  String get invFieldQtyToSell => 'Cantidad a vender';

  @override
  String get invFieldSalePrice => 'Precio de venta';

  @override
  String get invSell => 'Vender';

  @override
  String get invSaleRegistered => 'Venta registrada';

  @override
  String invSaleRegisteredWith(String kind, String amount) {
    return 'Venta registrada · $kind $amount';
  }

  @override
  String get invGain => 'plusvalía';

  @override
  String get invLoss => 'pérdida';

  @override
  String get invAgoMoments => 'hace instantes';

  @override
  String invAgoMins(int mins) {
    return 'hace $mins min';
  }

  @override
  String invAgoHours(int hours) {
    return 'hace $hours h';
  }

  @override
  String invAgoDays(int days) {
    return 'hace $days día(s)';
  }

  @override
  String get invHistoryTitle => 'Histórico de valor';

  @override
  String get invHistoryEmpty =>
      'Aún no hay suficientes datos de precio. Refresca precios para empezar el histórico.';

  @override
  String get invPeriodAll => 'Todo';

  @override
  String get dashInsightPositiveTitle => 'Vas en positivo';

  @override
  String dashInsightPositiveSub(String amount) {
    return 'Utilidad del año (incluye metas): $amount';
  }

  @override
  String get dashInsightDeficitTitle => 'Gastos por encima de ingresos';

  @override
  String dashInsightDeficitSub(String amount) {
    return 'Déficit del año (incluye metas): $amount';
  }

  @override
  String dashInsightTopSpendTitle(String name) {
    return 'Mayor gasto: $name';
  }

  @override
  String dashInsightTopSpendSub(String amount) {
    return '$amount esta quincena';
  }

  @override
  String dashInsightCompareUpTitle(String pct) {
    return 'Gastos $pct% sobre el periodo anterior';
  }

  @override
  String dashInsightCompareDownTitle(String pct) {
    return 'Gastos $pct% bajo el periodo anterior';
  }

  @override
  String dashInsightCompareSub(String current, String previous) {
    return '$current vs $previous';
  }

  @override
  String dashInsightOverTitle(String name) {
    return '$name excedió el presupuesto';
  }

  @override
  String dashInsightNearTitle(String name) {
    return '$name cerca del límite';
  }

  @override
  String dashInsightBudgetSub(int pct) {
    return '$pct% del presupuesto';
  }

  @override
  String get notifPaymentScheduled => 'Pago programado';

  @override
  String get notifRecurring => 'Recurrente';

  @override
  String get notifCharge => 'Cargo';

  @override
  String get notifIncome => 'Ingreso';

  @override
  String notifBillBody(String label, String kind) {
    return '$label · $kind';
  }

  @override
  String get notifBudgetExceededTitle => 'Presupuesto excedido';

  @override
  String get notifBudgetAlertTitle => 'Alerta de presupuesto';

  @override
  String notifBudgetBody(String name, int pct) {
    return '$name: $pct% del presupuesto quincenal usado.';
  }

  @override
  String get notifChannelBudgetDesc => 'Alertas de presupuesto y recordatorios';

  @override
  String get notifDailyChannelName => 'Recordatorio diario';

  @override
  String get notifDailyChannelDesc =>
      'Aviso diario para registrar transacciones';

  @override
  String get notifDailyBody => '¿Registraste tus transacciones de hoy?';

  @override
  String get notifMonthlyChannelName => 'Actualizar valor de cuotas';

  @override
  String get notifMonthlyChannelDesc =>
      'Recordatorio mensual de cuotas de fondos';

  @override
  String get notifBillsChannelName => 'Recordatorios de pago';

  @override
  String get notifBillsChannelDesc => 'Avisos de cobros y suscripciones';

  @override
  String get pdfReportTitle => 'Reporte Noova Finance';

  @override
  String pdfPeriod(String start, String end) {
    return 'Periodo: $start - $end';
  }

  @override
  String get pdfSummary => 'Resumen';

  @override
  String get pdfComparative => 'Comparativo vs mes anterior';

  @override
  String get pdfTopAnalysis => 'Análisis: top categorías de gasto';

  @override
  String get pdfDistribution => 'Distribución de gastos por categoría';

  @override
  String get pdfSuggestions => 'Sugerencias para mejorar tus finanzas';

  @override
  String pdfMovements(int count) {
    return 'Movimientos ($count)';
  }

  @override
  String get pdfSuggestionOver =>
      'Tus gastos superan tus ingresos este periodo. Revisa las categorías con mayor gasto y define presupuestos.';

  @override
  String get pdfSuggestionPositive =>
      'Vas en positivo: podrías destinar parte de la utilidad a una meta de ahorro para fortalecer tu fondo.';

  @override
  String pdfSuggestionTop(String name, int pct) {
    return '\"$name\" concentra el $pct% de tus gastos. Es la categoría con mayor oportunidad de optimización.';
  }

  @override
  String pdfSuggestionUp(int pct) {
    return 'Tu gasto subió $pct% frente al mes anterior. Identifica qué cambió para controlarlo.';
  }

  @override
  String pdfSuggestionDown(int pct) {
    return '¡Bien! Tu gasto bajó $pct% frente al mes anterior.';
  }

  @override
  String get loansTitle => 'Préstamos y Deudas';

  @override
  String get loansNew => 'Nuevo préstamo';

  @override
  String get loansEmptyTitle => 'Aún no tienes préstamos';

  @override
  String get loansEmptyMessage =>
      'Agrega tu primer préstamo para ver su plan de amortización.';

  @override
  String get loansLoadError => 'No se pudieron cargar los préstamos.';

  @override
  String get loansDebtTotal => 'Deuda consolidada';

  @override
  String get loansBadgeReal => 'Conciliado';

  @override
  String get loansBadgeCalc => 'Calculado';

  @override
  String get loansSaldoActual => 'Saldo actual';

  @override
  String get loansCuotaVigente => 'Cuota vigente';

  @override
  String loansPctPagado(int pct) {
    return '$pct% pagado';
  }

  @override
  String get loansOpenLoan => 'Abrir préstamo';

  @override
  String get loansNewTitle => 'Nuevo préstamo';

  @override
  String get loansEditTitle => 'Editar préstamo';

  @override
  String get loansFieldNombre => 'Nombre';

  @override
  String get loansFieldBanco => 'Banco';

  @override
  String get loansFieldMonto => 'Monto';

  @override
  String get loansFieldEmision => 'Fecha de emisión';

  @override
  String get loansFieldDiaPago => 'Día de pago';

  @override
  String get loansFieldBase => 'Base anual';

  @override
  String get loansFieldConvencion => 'Convención';

  @override
  String get loansFieldModo => 'Modo';

  @override
  String get loansFieldSaldoInicial => 'Saldo inicial';

  @override
  String get loansFieldAjuste => 'Ajuste inicial';

  @override
  String get loansFieldFeci => 'FECI';

  @override
  String get loansFieldTasa => 'Tasa %';

  @override
  String get loansFieldCuota => 'Cuota';

  @override
  String get loansFieldSeguro => 'Seguro';

  @override
  String get loansFieldComision => 'Comisión';

  @override
  String get loansFieldDesde => 'Desde';

  @override
  String get loansFieldHasta => 'Hasta';

  @override
  String get loansSectionDatos => 'Datos del préstamo';

  @override
  String get loansSectionCondiciones => 'Condiciones';

  @override
  String get loansSectionCondicionesSub =>
      'Los tramos definen tasa, cuota y cargos por período.';

  @override
  String get loansAddCondition => '+ Agregar condición';

  @override
  String get loansRemoveCondition => 'Quitar condición';

  @override
  String get loansConvencion30360 => '30/360';

  @override
  String get loansConvencionActual360 => 'Actual/360';

  @override
  String get loansConvencionActual365 => 'Actual/365';

  @override
  String get loansModoReal => 'Real (banco)';

  @override
  String get loansModoCalc => 'Calculado';

  @override
  String get loansErrorNombre => 'Ingresa un nombre.';

  @override
  String get loansErrorMonto => 'Ingresa un monto válido.';

  @override
  String get loansErrorCondicion =>
      'Agrega al menos una condición con tasa y cuota.';

  @override
  String get loansErrorCuota => 'La cuota debe ser mayor que cero.';

  @override
  String get loansTabResumen => 'Resumen';

  @override
  String get loansTabPlan => 'Plan';

  @override
  String get loansTabCondiciones => 'Condiciones';

  @override
  String get loansTabEstrategias => 'Estrategias';

  @override
  String get loansKpiCuota => 'Cuota';

  @override
  String get loansKpiSaldoActual => 'Saldo actual';

  @override
  String get loansKpiInteresTotal => 'Interés total';

  @override
  String get loansKpiTotalPagado => 'Total pagado';

  @override
  String get loansSplitTitle => 'Reparto interés / capital';

  @override
  String get loansSplitInteres => 'Interés';

  @override
  String get loansSplitCapital => 'Capital';

  @override
  String get loansSaldoChartTitle => 'Saldo en el tiempo';

  @override
  String get loansProximoPago => 'Próximo pago';

  @override
  String get loansFechaLiquidacion => 'Fecha de liquidación';

  @override
  String get loansSinLiquidacion => 'No se liquida';

  @override
  String get loansNegAmortWarning =>
      'Amortización negativa: la cuota no cubre los intereses.';

  @override
  String get loansLimitWarning =>
      'Se alcanzó el límite de períodos proyectados.';

  @override
  String get loansColNum => '#';

  @override
  String get loansColFecha => 'Fecha';

  @override
  String get loansColDias => 'Días';

  @override
  String get loansColTasa => 'Tasa';

  @override
  String get loansColInteres => 'Interés';

  @override
  String get loansColSegCom => 'Seg+Com';

  @override
  String get loansColFeci => 'FECI';

  @override
  String get loansColCapital => 'Capital';

  @override
  String get loansColTotalPagado => 'Total Pagado';

  @override
  String get loansColSaldo => 'Saldo';

  @override
  String get loansColAbonoCapital => 'Abono a capital';

  @override
  String get loansCapitalPayment => 'Pago a capital';

  @override
  String get loansCapitalPaymentTitle => 'Pago a capital';

  @override
  String get loansCapitalPaymentSub =>
      'Abono extraordinario directo al capital del préstamo.';

  @override
  String get loansCapitalAmount => 'Monto del abono';

  @override
  String get loansCapitalDate => 'Fecha del abono';

  @override
  String get loansCapitalSaved => 'Pago a capital registrado';

  @override
  String get loansExport => 'Exportar';

  @override
  String get loansExportDone => 'Plan exportado';

  @override
  String get loansExportError => 'No se pudo exportar el plan.';

  @override
  String get loansPlanEditableHint =>
      'Toca el interés de un pago real para ajustarlo.';

  @override
  String get loansEditInteresTitle => 'Editar interés';

  @override
  String get loansEditInteresLabel => 'Interés';

  @override
  String get loansInteresUpdated => 'Interés actualizado; plan recalculado.';

  @override
  String get loansTotalRow => 'Totales';

  @override
  String get loansCondicionesIntro =>
      'Edita los tramos. El fin de cada tramo se calcula automáticamente.';

  @override
  String get loansCondicionApplied => 'Condiciones actualizadas.';

  @override
  String get loansEstrategiasEmpty =>
      'Crea una estrategia para comparar su impacto.';

  @override
  String get loansAddStrategy => '+ Agregar estrategia';

  @override
  String get loansNewStrategyTitle => 'Nueva estrategia';

  @override
  String get loansColEstrategia => 'Estrategia';

  @override
  String get loansColLiquida => 'Liquida';

  @override
  String get loansColTiempoGanado => 'Tiempo ganado';

  @override
  String get loansColInteresAhorrado => 'Interés ahorrado';

  @override
  String get loansColEstado => 'Estado';

  @override
  String get loansStrategyBest => 'Mejor';

  @override
  String get loansStrategyTypeLabel => 'Tipo';

  @override
  String get loansStrategyNameLabel => 'Nombre';

  @override
  String get loansStrategyMontoLabel => 'Monto';

  @override
  String get loansStrategyPctLabel => 'Porcentaje de la cuota';

  @override
  String get loansStrategyMesLabel => 'Mes';

  @override
  String get loansStrategyFechaLabel => 'Fecha';

  @override
  String get loansStrategyAbonoMensual => 'Abono mensual';

  @override
  String get loansStrategyCuotaPct => '% de la cuota';

  @override
  String get loansStrategyPagoUnico => 'Pago único';

  @override
  String get loansStrategyAbonoAnual => 'Abono anual';

  @override
  String get loansMetaFechaTitle => 'Meta de fecha';

  @override
  String get loansMetaFechaHelp =>
      'Calcula el abono mensual necesario para liquidar en esa fecha.';

  @override
  String loansRequiredExtra(String monto) {
    return 'Abono mensual requerido: $monto';
  }

  @override
  String get loansMetaUnreachable => 'No alcanzable con abonos mensuales.';

  @override
  String get loansApplyStrategy => 'Aplicar estrategia';

  @override
  String get loansStrategyApplied => 'Estrategia aplicada.';

  @override
  String get loansErrorStrategyMonto => 'Ingresa un monto válido.';

  @override
  String get loansNoImpact => 'Sin ahorro';

  @override
  String get loansMonthsUnit => 'meses';

  @override
  String get loansSinResultados => 'Sin resultados';
}
