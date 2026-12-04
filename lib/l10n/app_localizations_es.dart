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
  String get dashSectionUpcoming => 'PRÓXIMOS PAGOS (7 DÍAS)';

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
}
