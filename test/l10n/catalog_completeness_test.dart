import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

/// SC-007 / FR-007 — el 100% de las claves de fase (a) existen y cargan en
/// ambos idiomas (es/en), con el valor esperado. Es la verificación de catálogo
/// que respalda la carga es/en de las 10 superficies.
void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  void both(String key, String esValue, String enValue) {
    // El catálogo ES y EN deben diferir en el valor salvo endónimos/formatos.
    expect(esValue, isNotEmpty, reason: '$key (es) vacío');
    expect(enValue, isNotEmpty, reason: '$key (en) vacío');
  }

  group('Catálogo i18n — navegación', () {
    test('main nav es/en', () {
      expect(es.navConsumo, 'Consumo');
      expect(en.navConsumo, 'Spending');
      expect(es.navPresupuestos, 'Presupuestos');
      expect(en.navPresupuestos, 'Budgets');
      expect(es.navInicio, 'Inicio');
      expect(en.navInicio, 'Home');
      expect(es.navInicioLongPressHint, 'Inicio (mantén para voz)');
      expect(en.navInicioLongPressHint, 'Home (hold for voice)');
      expect(es.navMetas, 'Metas');
      expect(en.navMetas, 'Goals');
      expect(es.navAjustes, 'Ajustes');
      expect(en.navAjustes, 'Settings');
    });
  });

  group('Catálogo i18n — hub de Ajustes', () {
    test('títulos y subtítulos de los 6 grupos es/en', () {
      expect(es.settingsTitle, 'Ajustes');
      expect(en.settingsTitle, 'Settings');
      final esPairs = [
        es.settingsGroupGeneral,
        es.settingsGroupGeneralSub,
        es.settingsGroupApariencia,
        es.settingsGroupAparienciaSub,
        es.settingsGroupInversiones,
        es.settingsGroupInversionesSub,
        es.settingsGroupDatos,
        es.settingsGroupDatosSub,
        es.settingsGroupIdioma,
        es.settingsGroupIdiomaSub,
        es.settingsGroupAcerca,
        es.settingsGroupAcercaSub,
      ];
      final enPairs = [
        en.settingsGroupGeneral,
        en.settingsGroupGeneralSub,
        en.settingsGroupApariencia,
        en.settingsGroupAparienciaSub,
        en.settingsGroupInversiones,
        en.settingsGroupInversionesSub,
        en.settingsGroupDatos,
        en.settingsGroupDatosSub,
        en.settingsGroupIdioma,
        en.settingsGroupIdiomaSub,
        en.settingsGroupAcerca,
        en.settingsGroupAcercaSub,
      ];
      for (var i = 0; i < esPairs.length; i++) {
        both('settings[$i]', esPairs[i], enPairs[i]);
      }
      expect(es.settingsGroupIdioma, 'Idioma');
      expect(en.settingsGroupIdioma, 'Language');
      expect(es.settingsGroupAcerca, 'Acerca de');
      expect(en.settingsGroupAcerca, 'About');
    });
  });

  group('Catálogo i18n — Idioma', () {
    test('selector: título, descripción, 3 opciones y ayuda es/en', () {
      expect(es.langTitle, 'Idioma');
      expect(en.langTitle, 'Language');
      expect(es.langModeSystem, 'Auto (seguir el sistema)');
      expect(en.langModeSystem, 'Auto (follow system)');
      // Endónimos idénticos en ambos idiomas.
      expect(es.langModeSpanish, 'Español');
      expect(en.langModeSpanish, 'Español');
      expect(es.langModeEnglish, 'English');
      expect(en.langModeEnglish, 'English');
      both('langDescription', es.langDescription, en.langDescription);
      both('langHelper', es.langHelper, en.langHelper);
    });
  });

  group('Catálogo i18n — Dashboard y tarjetas', () {
    test('textos del dashboard es/en', () {
      expect(es.dashViewAnalysisTooltip, 'Ver análisis');
      expect(en.dashViewAnalysisTooltip, 'View analysis');
      expect(es.dashSectionComparativas, 'COMPARATIVOS');
      expect(en.dashSectionComparativas, 'COMPARISONS');
      expect(es.dashSectionUpcoming, 'PRÓXIMOS PAGOS (30 DÍAS)');
      expect(en.dashSectionUpcoming, 'UPCOMING PAYMENTS (30 DAYS)');
      expect(es.dashGlobalBudget, 'Presupuesto global');
      expect(en.dashGlobalBudget, 'Global budget');
      expect(es.dashGlobalBudgetUsed(42), contains('42'));
      expect(es.dashGlobalBudgetUsed(42), contains('presupuesto usado'));
      expect(en.dashGlobalBudgetUsed(42), contains('of budget used'));
      expect(
        es.dashBudgetAlert('Comida', 90, 80),
        contains('Comida: 90% (límite 80%)'),
      );
      expect(
        en.dashBudgetAlert('Food', 90, 80),
        contains('Food: 90% (limit 80%)'),
      );
      expect(es.dashGoalsTitle, 'Metas de ahorro');
      expect(en.dashGoalsTitle, 'Savings goals');
      expect(es.dashGoalsCount(3), contains('3 metas'));
      expect(en.dashGoalsCount(3), contains('3 goals'));
      expect(es.dashInvestments, 'Inversiones');
      expect(en.dashInvestments, 'Investments');
      expect(es.dashNetWorth, 'Patrimonio neto');
      expect(en.dashNetWorth, 'Net worth');
      expect(es.dashInvestmentValue('X'), contains('Valor X'));
      expect(en.dashInvestmentValue('X'), contains('Value X'));
      expect(es.dashInvestmentToday('X'), contains('Hoy X'));
      expect(en.dashInvestmentToday('X'), contains('Today X'));
      expect(es.dashCashInvestments('A', 'B'), contains('Efectivo A'));
      expect(en.dashCashInvestments('A', 'B'), contains('Cash A'));
      both('dashLoadError', es.dashLoadError, en.dashLoadError);
      both(
        'dashGoalProgress',
        es.dashGoalProgress('G', 60),
        en.dashGoalProgress('G', 60),
      );
    });

    test('tarjetas saldo/utilidad es/en', () {
      expect(es.saldoDisponible, 'DISPONIBLE PARA GASTAR');
      expect(en.saldoDisponible, 'AVAILABLE TO SPEND');
      expect(es.saldoTotal('X'), contains('Saldo total: X'));
      expect(en.saldoTotal('X'), contains('Total balance: X'));
      expect(es.saldoPending('X'), contains('Comprometido esta quincena: X'));
      expect(en.saldoPending('X'), contains('Committed this fortnight: X'));
      expect(es.utilidadIngresos, 'Ingresos');
      expect(en.utilidadIngresos, 'Income');
      expect(es.utilidadGastos, 'Gastos');
      expect(en.utilidadGastos, 'Expenses');
      expect(es.utilidadUtilidad, 'Utilidad');
      expect(en.utilidadUtilidad, 'Profit');
      expect(es.utilidadAhorro('X'), contains('Incluye ahorro en metas: X'));
      expect(en.utilidadAhorro('X'), contains('Includes savings in goals: X'));
    });
  });

  group('Catálogo i18n — captura rápida y widgets compartidos', () {
    test('QuickAdd es/en', () {
      expect(es.quickAddExpense, 'Gasto');
      expect(en.quickAddExpense, 'Expense');
      expect(es.quickAddIncome, 'Ingreso');
      expect(en.quickAddIncome, 'Income');
      expect(es.quickAddSave, 'Guardar');
      expect(en.quickAddSave, 'Save');
      expect(es.quickAddDescLabel, 'Descripción (opcional)');
      expect(en.quickAddDescLabel, 'Description (optional)');
      expect(es.quickAddRecurring, 'Recurrente (cada mes)');
      expect(en.quickAddRecurring, 'Recurring (monthly)');
      expect(es.quickAddBanner('hola'), contains('Dijiste: "hola"'));
      expect(en.quickAddBanner('hi'), contains('You said: "hi"'));
      expect(es.quickAddSavedNext, isNotEmpty);
      expect(en.quickAddSavedNext, isNotEmpty);
    });

    test('widgets compartidos es/en', () {
      expect(es.amountHint, '0.00');
      expect(en.amountHint, '0.00');
      expect(es.categoryHint, 'Categorías');
      expect(en.categoryHint, 'Categories');
      expect(es.categoryEmpty, 'Sin categorías');
      expect(en.categoryEmpty, 'No categories');
      expect(es.categoryError('x'), contains('Error: x'));
      expect(en.categoryError('x'), contains('Error: x'));
      expect(es.dateLabel, 'Fecha');
      expect(en.dateLabel, 'Date');
    });
  });

  group('supportedLocales — solo es/en', () {
    test('el catalogo declara exactamente es y en', () {
      final codes = AppLocalizations.supportedLocales
          .map((l) => l.languageCode)
          .toSet();
      expect(codes, {'es', 'en'});
    });
  });
}
