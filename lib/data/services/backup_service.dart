import 'dart:convert';
import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/app_settings.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/condition_segment.dart';
import '../models/holding.dart';
import '../models/holding_contribution.dart';
import '../models/import_record.dart';
import '../models/investment_lot.dart';
import '../models/loan.dart';
import '../models/loan_payment.dart';
import '../models/price_snapshot.dart';
import '../models/recurring_rule.dart';
import '../models/savings_contribution.dart';
import '../models/savings_goal.dart';
import '../models/strategy.dart';
import '../models/retirement_profile.dart';
import '../models/retirement_product.dart';
import '../models/retirement_scenario.dart';
import '../models/retirement_holding.dart';
import '../models/transaction.dart';
import 'backup_crypto.dart';

/// Full local snapshot backup/restore (offline, versioned JSON).
///
/// v2 covers **every** Isar collection of user data: the 12 v2 collections
/// (including investments + import history) **plus** the Préstamos feature-013
/// collections (`Loan`, `ConditionSegment`, `LoanPayment`, `Strategy`), and
/// persists the complete [AppSettings]. Money is always copied as exact
/// `int *Bps` — never `double` (Constitution Art. V). Backward compatible with
/// older snapshots (missing keys are treated as empty collections / default
/// settings). The database schema version bump to 3 is handled by
/// `LoansMigration`; this service only extends the exported **collections**.
class BackupService {
  final Isar _isar;
  BackupService(this._isar);

  static const int schemaVersion = 2;
  static const List<String> collections = [
    'transactions',
    'categories',
    'budgets',
    'recurringRules',
    'savingsGoals',
    'savingsContributions',
    'holdings',
    'holdingContributions',
    'priceSnapshots',
    'investmentLots',
    'importRecords',
    'loans',
    'conditionSegments',
    'loanPayments',
    'strategies',
    'retirementProfiles',
    'retirementProducts',
    'retirementScenarios',
    'retirementHoldings',
    'settings',
  ];

  String _d(DateTime? d) => d?.toIso8601String() ?? '';
  DateTime? _pd(dynamic s) =>
      (s is String && s.isNotEmpty) ? DateTime.tryParse(s) : null;

  Future<Map<String, dynamic>> _snapshot() async {
    final txns = await _isar.transactions.where().findAll();
    final cats = await _isar.categorys.where().findAll();
    final budgets = await _isar.budgets.where().findAll();
    final rules = await _isar.recurringRules.where().findAll();
    final goals = await _isar.savingsGoals.where().findAll();
    final contribs = await _isar.savingsContributions.where().findAll();
    final holdings = await _isar.holdings.where().findAll();
    final holdingContribs = await _isar.holdingContributions.where().findAll();
    final snapshots = await _isar.priceSnapshots.where().findAll();
    final lots = await _isar.investmentLots.where().findAll();
    final imports = await _isar.importRecords.where().findAll();
    final loanList = await _isar.loans.where().findAll();
    final segments = await _isar.conditionSegments.where().findAll();
    final payments = await _isar.loanPayments.where().findAll();
    final strategies = await _isar.strategys.where().findAll();
    final retProfiles = await _isar.retirementProfiles.where().findAll();
    final retProducts = await _isar.retirementProducts.where().findAll();
    final retScenarios = await _isar.retirementScenarios.where().findAll();
    final retHoldings = await _isar.retirementHoldings.where().findAll();
    final settings = await _isar.appSettings.get(0);

    return {
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'transactions': [
        for (final t in txns)
          {
            'id': t.id,
            'date': _d(t.date),
            'amountBps': t.amountBps,
            'type': t.type.name,
            'categoryId': t.categoryId,
            'description': t.description,
            'isRecurring': t.isRecurring,
            'isTransfer': t.isTransfer,
            'holdingId': t.holdingId,
            'isTaxDeductible': t.isTaxDeductible,
            'cufe': t.cufe,
            'taxDocumentType': t.taxDocumentType,
            'recurringRuleId': t.recurringRuleId,
            'importHash': t.importHash,
            'createdAt': _d(t.createdAt),
          },
      ],
      'categories': [
        for (final c in cats)
          {
            'id': c.id,
            'name': c.name,
            'type': c.type.name,
            'isVariable': c.isVariable,
            'isRecurring': c.isRecurring,
            'isActive': c.isActive,
            'order': c.order,
            'importKey': c.importKey,
            'parentId': c.parentId,
            'isGroup': c.isGroup,
          },
      ],
      'budgets': [
        for (final b in budgets)
          {
            'id': b.id,
            'categoryId': b.categoryId,
            'amountPerQuincenaBps': b.amountPerQuincenaBps,
            'alertThreshold': b.alertThreshold,
            'period': b.period.name,
            'isActive': b.isActive,
            'createdAt': _d(b.createdAt),
          },
      ],
      'recurringRules': [
        for (final r in rules)
          {
            'id': r.id,
            'categoryId': r.categoryId,
            'amountBps': r.amountBps,
            'frequency': r.frequency.name,
            'type': r.type.name,
            'activationDay': r.activationDay,
            'isActive': r.isActive,
            'startDate': _d(r.startDate),
            'endDate': _d(r.endDate),
            'lastGenerated': _d(r.lastGenerated),
            'label': r.label,
            'isSubscription': r.isSubscription,
            'reminderDaysBefore': r.reminderDaysBefore,
          },
      ],
      'savingsGoals': [
        for (final g in goals)
          {
            'id': g.id,
            'name': g.name,
            'targetBps': g.targetBps,
            'savedBps': g.savedBps,
            'periodMonths': g.periodMonths,
            'colorArgb': g.colorArgb,
            'iconName': g.iconName,
            'deadline': _d(g.deadline),
            'isActive': g.isActive,
            'isRecurring': g.isRecurring,
            'period': g.period.name,
            'lastAutoMonth': g.lastAutoMonth,
            'createdAt': _d(g.createdAt),
          },
      ],
      'savingsContributions': [
        for (final c in contribs)
          {
            'id': c.id,
            'goalId': c.goalId,
            'amountBps': c.amountBps,
            'date': _d(c.date),
            'createdAt': _d(c.createdAt),
          },
      ],
      'holdings': [
        for (final h in holdings)
          {
            'id': h.id,
            'ticker': h.ticker,
            'name': h.name,
            'assetClass': h.assetClass,
            'quantityBps': h.quantityBps,
            'avgCostBps': h.avgCostBps,
            'currency': h.currency,
            'broker': h.broker,
            'createdAt': _d(h.createdAt),
            'valuationMode': h.valuationMode,
            'navBps': h.navBps,
            'navUpdatedAt': _d(h.navUpdatedAt),
            'manualValueBps': h.manualValueBps,
            'manualUpdatedAt': _d(h.manualUpdatedAt),
            'investedBps': h.investedBps,
          },
      ],
      'holdingContributions': [
        for (final c in holdingContribs)
          {
            'id': c.id,
            'holdingId': c.holdingId,
            'date': _d(c.date),
            'amountBps': c.amountBps,
            'unitsBps': c.unitsBps,
            'navBps': c.navBps,
          },
      ],
      'priceSnapshots': [
        for (final p in snapshots)
          {
            'id': p.id,
            'ticker': p.ticker,
            'priceBps': p.priceBps,
            'changePctBps': p.changePctBps,
            'currency': p.currency,
            'asOf': _d(p.asOf),
          },
      ],
      'investmentLots': [
        for (final l in lots)
          {
            'id': l.id,
            'holdingId': l.holdingId,
            'ticker': l.ticker,
            'purchaseDate': _d(l.purchaseDate),
            'quantityBps': l.quantityBps,
            'pricePerShareBps': l.pricePerShareBps,
            'commissionBps': l.commissionBps,
            'currency': l.currency,
            'origin': l.origin,
            'createdAt': _d(l.createdAt),
            'remainingQtyBps': l.remainingQtyBps,
          },
      ],
      'importRecords': [
        for (final r in imports)
          {
            'id': r.id,
            'fileName': r.fileName,
            'importedAt': _d(r.importedAt),
            'imported': r.imported,
            'skipped': r.skipped,
          },
      ],
      'loans': [
        for (final l in loanList)
          {
            'id': l.id,
            'nombre': l.nombre,
            'banco': l.banco,
            'principalBps': l.principalBps,
            'fechaEmision': _d(l.fechaEmision),
            'fechaCulminacion': _d(l.fechaCulminacion),
            'saldoBancoBps': l.saldoBancoBps,
            'saldoBancoFecha': _d(l.saldoBancoFecha),
            'diaPago': l.diaPago,
            'baseAnual': l.baseAnual,
            'convencion': l.convencion.name,
            'modo': l.modo.name,
            'saldoInicialBps': l.saldoInicialBps,
            'ajusteInicialBps': l.ajusteInicialBps,
            'feciBps': l.feciBps,
            'moneda': l.moneda,
            'estado': l.estado.name,
            'notas': l.notas,
            'createdAt': _d(l.createdAt),
          },
      ],
      'conditionSegments': [
        for (final s in segments)
          {
            'id': s.id,
            'loanId': s.loanId,
            'fechaInicio': _d(s.fechaInicio),
            'fechaFin': _d(s.fechaFin),
            'tasaBps': s.tasaBps,
            'cuotaBps': s.cuotaBps,
            'seguroBps': s.seguroBps,
            'comisionBps': s.comisionBps,
            'feciBps': s.feciBps,
          },
      ],
      'loanPayments': [
        for (final p in payments)
          {
            'id': p.id,
            'loanId': p.loanId,
            'fecha': _d(p.fecha),
            'cuotaBps': p.cuotaBps,
            'interesRealBps': p.interesRealBps,
            'feciBps': p.feciBps,
            'seguroBps': p.seguroBps,
            'comisionBps': p.comisionBps,
            'abonoCapitalBps': p.abonoCapitalBps,
            'origen': p.origen.name,
            'recurringRuleId': p.recurringRuleId,
            'importHash': p.importHash,
          },
      ],
      'strategies': [
        for (final s in strategies)
          {
            'id': s.id,
            'loanId': s.loanId,
            'nombre': s.nombre,
            'tipo': s.tipo.name,
            'paramsJson': s.paramsJson,
            'impactoResumen': s.impactoResumen,
            'createdAt': _d(s.createdAt),
          },
      ],
      'retirementProfiles': [
        for (final p in retProfiles)
          {
            'id': p.id,
            'nombre': p.nombre,
            'edadActual': p.edadActual,
            'edadRetiro': p.edadRetiro,
            'ingresoMensualBps': p.ingresoMensualBps,
            'ahorroActualBps': p.ahorroActualBps,
            'aporteMensualBps': p.aporteMensualBps,
            'rendimientoBps': p.rendimientoBps,
            'comisionBps': p.comisionBps,
            'inflacionBps': p.inflacionBps,
            'ingresoDeseadoBps': p.ingresoDeseadoBps,
            'tasaRetiroBps': p.tasaRetiroBps,
            'esperanzaVida': p.esperanzaVida,
            'isActive': p.isActive,
            'createdAt': _d(p.createdAt),
            'updatedAt': _d(p.updatedAt),
          },
      ],
      'retirementProducts': [
        for (final p in retProducts)
          {
            'id': p.id,
            'nombre': p.nombre,
            'tipo': p.tipo.name,
            'proveedores': p.proveedores,
            'retornoMinBps': p.retornoMinBps,
            'retornoMaxBps': p.retornoMaxBps,
            'retornoTexto': p.retornoTexto,
            'comisionTexto': p.comisionTexto,
            'comisionBps': p.comisionBps,
            'riesgo': p.riesgo,
            'liquidez': p.liquidez.name,
            'beneficioFiscal': p.beneficioFiscal,
            'beneficioFiscalTexto': p.beneficioFiscalTexto,
            'minimoTexto': p.minimoTexto,
            'supervisor': p.supervisor,
            'nota': p.nota,
            'fuenteUrl': p.fuenteUrl,
            'actualizadoEl': _d(p.actualizadoEl),
            'activo': p.activo,
          },
      ],
      'retirementScenarios': [
        for (final s in retScenarios)
          {
            'id': s.id,
            'profileId': s.profileId,
            'nombre': s.nombre.name,
            'rendimientoBps': s.rendimientoBps,
            'capitalProyectadoBps': s.capitalProyectadoBps,
            'capitalNecesarioBps': s.capitalNecesarioBps,
            'brechaBps': s.brechaBps,
            'aporteRequeridoBps': s.aporteRequeridoBps,
            'ingresoEstimadoBps': s.ingresoEstimadoBps,
            'replacementBps': s.replacementBps,
            'readiness': s.readiness,
            'createdAt': _d(s.createdAt),
          },
      ],
      'retirementHoldings': [
        for (final h in retHoldings)
          {
            'id': h.id,
            'profileId': h.profileId,
            'productId': h.productId,
            'investmentHoldingId': h.investmentHoldingId,
            'saldoBps': h.saldoBps,
            'fechaInicio': _d(h.fechaInicio),
            'aporteRecurrenteBps': h.aporteRecurrenteBps,
            'notas': h.notas,
          },
      ],
      'settings': settings == null
          ? null
          : {
              'id': settings.id,
              'biometricEnabled': settings.biometricEnabled,
              'reminderEnabled': settings.reminderEnabled,
              'reminderHour': settings.reminderHour,
              'reminderMinute': settings.reminderMinute,
              'defaultCurrency': settings.defaultCurrency,
              'themeMode': settings.themeMode,
              'localeMode': settings.localeMode,
              'themeChoiceMade': settings.themeChoiceMade,
              'userName': settings.userName,
              'isImported': settings.isImported,
              'onboardingDone': settings.onboardingDone,
              'investmentsEnabled': settings.investmentsEnabled,
              'navReminderEnabled': settings.navReminderEnabled,
              'voiceEntryEnabled': settings.voiceEntryEnabled,
              'loansEnabled': settings.loansEnabled,
              'retirementEnabled': settings.retirementEnabled,
              'sampleDataLoaded': settings.sampleDataLoaded,
              'walletCaptureEnabled': settings.walletCaptureEnabled,
              'loanPaymentsToConsumo': settings.loanPaymentsToConsumo,
              'lastExportDate': _d(settings.lastExportDate),
              'lastBackupDate': _d(settings.lastBackupDate),
              'avatarPath': settings.avatarPath,
              'fabFracX': settings.fabFracX,
              'fabFracY': settings.fabFracY,
              'dbSchemaVersion': settings.dbSchemaVersion,
            },
    };
  }

  Future<String> exportJson() async => jsonEncode(await _snapshot());

  Future<File> exportAndShare({String? password}) async {
    final json = await exportJson();
    final content = password == null
        ? json
        : await BackupCrypto.encrypt(json, password);
    final dir = await getApplicationDocumentsDirectory();
    final now = DateTime.now();
    final name =
        'noova_backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.noova';
    final f = File('${dir.path}/$name');
    await f.writeAsString(content);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(f.path)], text: 'Respaldo Noova Finance'),
    );
    return f;
  }

  TransactionType _type(String s) =>
      s == 'income' ? TransactionType.income : TransactionType.expense;
  GoalPeriod _goalPeriod(String? s) {
    switch (s) {
      case 'manual':
        return GoalPeriod.manual;
      case 'quincena':
        return GoalPeriod.quincena;
      case 'recurrente':
        return GoalPeriod.recurrente;
      default:
        return GoalPeriod.mes;
    }
  }

  BudgetPeriod _budgetPeriod(String? s) {
    switch (s) {
      case 'mes':
        return BudgetPeriod.mes;
      case 'recurrente':
        return BudgetPeriod.recurrente;
      default:
        return BudgetPeriod.quincena;
    }
  }

  RecurringFrequency _freq(String s) => s == 'quincenal'
      ? RecurringFrequency.quincenal
      : RecurringFrequency.monthly;

  Convencion _convencion(String? s) {
    switch (s) {
      case 'actual360':
        return Convencion.actual360;
      case 'actual365':
        return Convencion.actual365;
      default:
        return Convencion.conv30360;
    }
  }

  ModoPrestamo _modo(String? s) =>
      s == 'real' ? ModoPrestamo.real : ModoPrestamo.calc;

  EstadoPrestamo _estadoPrestamo(String? s) =>
      s == 'liquidado' ? EstadoPrestamo.liquidado : EstadoPrestamo.activo;

  OrigenPago _origenPago(String? s) {
    switch (s) {
      case 'importado':
        return OrigenPago.importado;
      case 'recurrente':
        return OrigenPago.recurrente;
      default:
        return OrigenPago.manual;
    }
  }

  TipoEstrategia _tipoEstrategia(String? s) {
    switch (s) {
      case 'cuotaPct':
        return TipoEstrategia.cuotaPct;
      case 'abonoAnual':
        return TipoEstrategia.abonoAnual;
      case 'pagoUnico':
        return TipoEstrategia.pagoUnico;
      case 'metaFecha':
        return TipoEstrategia.metaFecha;
      case 'refinanciar':
        return TipoEstrategia.refinanciar;
      default:
        return TipoEstrategia.abonoMensual;
    }
  }

  RetirementProductType _retProductType(String? s) =>
      RetirementProductType.values.byName(s ?? 'pjp');
  RetirementLiquidity _retLiquidity(String? s) =>
      RetirementLiquidity.values.byName(s ?? 'media');
  RetirementScenarioName _retScenarioName(String? s) =>
      RetirementScenarioName.values.byName(s ?? 'base');

  /// Restore from a JSON snapshot. Validates version and replaces data.
  ///
  /// Full-replace, atomic (single `writeTxn`), parent→child order. Collections
  /// absent from the JSON (e.g. a v1 backup) are restored as empty; settings
  /// fields absent take their [AppSettings] defaults. Money stays exact `int`.
  Future<void> restoreJson(String json, {String? password}) async {
    var payload = json;
    if (BackupCrypto.isEncrypted(json)) {
      if (password == null || password.isEmpty) {
        throw const FormatException('Respaldo cifrado: se requiere contraseña');
      }
      payload = await BackupCrypto.decrypt(json, password);
    }
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final version = data['schemaVersion'];
    if (version is! int || version < 1) {
      throw const FormatException('Respaldo inválido: schemaVersion ausente');
    }
    if (version > schemaVersion) {
      throw const FormatException('Respaldo de una versión más nueva');
    }

    // --- Parse everything BEFORE opening the transaction (FR-017) ---
    final txns = <Transaction>[
      for (final m in (data['transactions'] as List? ?? []))
        (Transaction(
          date: _pd(m['date']) ?? DateTime.now(),
          amountBps: m['amountBps'] as int,
          type: _type(m['type'] as String? ?? 'expense'),
          categoryId: m['categoryId'] as int,
          description: m['description'] as String?,
          isRecurring: m['isRecurring'] as bool? ?? false,
          isTransfer: m['isTransfer'] as bool? ?? false,
          holdingId: m['holdingId'] as int?,
          isTaxDeductible: m['isTaxDeductible'] as bool? ?? false,
          cufe: m['cufe'] as String?,
          taxDocumentType: m['taxDocumentType'] as String?,
          recurringRuleId: m['recurringRuleId'] as int?,
          importHash: m['importHash'] as String?,
        ))..id = m['id'] as int,
    ];
    final cats = <Category>[
      for (final m in (data['categories'] as List? ?? []))
        (Category(
            name: m['name'] as String,
            type: _type(m['type'] as String? ?? 'expense'),
          )
          ..id = m['id'] as int
          ..isVariable = m['isVariable'] as bool? ?? false
          ..isRecurring = m['isRecurring'] as bool? ?? false
          ..isActive = m['isActive'] as bool? ?? true
          ..order = m['order'] as int? ?? 0
          ..importKey = m['importKey'] as String?
          ..parentId = m['parentId'] as int?
          ..isGroup = m['isGroup'] as bool? ?? false),
    ];
    final budgets = <Budget>[
      for (final m in (data['budgets'] as List? ?? []))
        (Budget(
          categoryId: m['categoryId'] as int,
          amountPerQuincenaBps: m['amountPerQuincenaBps'] as int,
          alertThreshold: m['alertThreshold'] as int? ?? 80,
          period: _budgetPeriod(m['period'] as String?),
          isActive: m['isActive'] as bool? ?? true,
        ))..id = m['id'] as int,
    ];
    final rules = <RecurringRule>[
      for (final m in (data['recurringRules'] as List? ?? []))
        (RecurringRule(
          categoryId: m['categoryId'] as int,
          amountBps: m['amountBps'] as int,
          frequency: _freq(m['frequency'] as String? ?? 'monthly'),
          type: _type(m['type'] as String? ?? 'expense'),
          activationDay: m['activationDay'] as int? ?? 1,
          isActive: m['isActive'] as bool? ?? true,
          startDate: _pd(m['startDate']) ?? DateTime.now(),
          endDate: _pd(m['endDate']),
          lastGenerated: _pd(m['lastGenerated']) ?? DateTime.now(),
          label: m['label'] as String?,
          isSubscription: m['isSubscription'] as bool? ?? false,
          reminderDaysBefore: m['reminderDaysBefore'] as int? ?? 0,
        ))..id = m['id'] as int,
    ];
    final goals = <SavingsGoal>[
      for (final m in (data['savingsGoals'] as List? ?? []))
        (SavingsGoal(
          name: m['name'] as String,
          targetBps: m['targetBps'] as int,
          savedBps: m['savedBps'] as int? ?? 0,
          periodMonths: m['periodMonths'] as int? ?? 0,
          colorArgb: m['colorArgb'] as int? ?? 0xFF22A06B,
          iconName: m['iconName'] as String? ?? 'savings',
          deadline: _pd(m['deadline']),
          isActive: m['isActive'] as bool? ?? true,
          isRecurring: m['isRecurring'] as bool? ?? false,
          period: _goalPeriod(m['period'] as String?),
          lastAutoMonth: m['lastAutoMonth'] as int? ?? 0,
        ))..id = m['id'] as int,
    ];
    final contribs = <SavingsContribution>[
      for (final m in (data['savingsContributions'] as List? ?? []))
        (SavingsContribution(
          goalId: m['goalId'] as int,
          amountBps: m['amountBps'] as int,
          date: _pd(m['date']) ?? DateTime.now(),
        ))..id = m['id'] as int,
    ];
    final holdings = <Holding>[
      for (final m in (data['holdings'] as List? ?? []))
        (Holding(
            ticker: m['ticker'] as String? ?? '',
            name: m['name'] as String? ?? '',
            assetClass: m['assetClass'] as String? ?? 'Acciones',
            quantityBps: m['quantityBps'] as int? ?? 0,
            avgCostBps: m['avgCostBps'] as int? ?? 0,
            currency: m['currency'] as String? ?? 'USD',
            broker: m['broker'] as String?,
            valuationMode: m['valuationMode'] as String? ?? 'market',
            navBps: m['navBps'] as int? ?? 0,
            navUpdatedAt: _pd(m['navUpdatedAt']),
            manualValueBps: m['manualValueBps'] as int? ?? 0,
            manualUpdatedAt: _pd(m['manualUpdatedAt']),
            investedBps: m['investedBps'] as int? ?? 0,
          ))
          ..id = m['id'] as int
          ..createdAt = _pd(m['createdAt']) ?? DateTime.now(),
    ];
    final holdingContribs = <HoldingContribution>[
      for (final m in (data['holdingContributions'] as List? ?? []))
        (HoldingContribution(
            holdingId: m['holdingId'] as int? ?? 0,
            amountBps: m['amountBps'] as int? ?? 0,
            unitsBps: m['unitsBps'] as int? ?? 0,
            navBps: m['navBps'] as int? ?? 0,
          ))
          ..id = m['id'] as int
          ..date = _pd(m['date']) ?? DateTime.now(),
    ];
    final lots = <InvestmentLot>[
      for (final m in (data['investmentLots'] as List? ?? []))
        (InvestmentLot(
            holdingId: m['holdingId'] as int? ?? 0,
            ticker: m['ticker'] as String? ?? '',
            quantityBps: m['quantityBps'] as int? ?? 0,
            pricePerShareBps: m['pricePerShareBps'] as int? ?? 0,
            commissionBps: m['commissionBps'] as int? ?? 0,
            currency: m['currency'] as String? ?? 'USD',
            origin: m['origin'] as String? ?? 'manual',
            remainingQtyBps: m['remainingQtyBps'] as int? ?? 0,
          ))
          ..id = m['id'] as int
          ..purchaseDate = _pd(m['purchaseDate']) ?? DateTime.now()
          ..createdAt = _pd(m['createdAt']) ?? DateTime.now(),
    ];
    final snapshots = <PriceSnapshot>[
      for (final m in (data['priceSnapshots'] as List? ?? []))
        (PriceSnapshot(
            ticker: m['ticker'] as String? ?? '',
            priceBps: m['priceBps'] as int? ?? 0,
            changePctBps: m['changePctBps'] as int? ?? 0,
            currency: m['currency'] as String? ?? 'USD',
          ))
          ..id = m['id'] as int
          ..asOf = _pd(m['asOf']) ?? DateTime.now(),
    ];
    final imports = <ImportRecord>[
      for (final m in (data['importRecords'] as List? ?? []))
        (ImportRecord(
          fileName: m['fileName'] as String? ?? '',
          importedAt: _pd(m['importedAt']) ?? DateTime.now(),
          imported: m['imported'] as int? ?? 0,
          skipped: m['skipped'] as int? ?? 0,
        ))..id = m['id'] as int,
    ];
    final loans = <Loan>[
      for (final m in (data['loans'] as List? ?? []))
        (Loan(
            nombre: m['nombre'] as String? ?? '',
            banco: m['banco'] as String?,
            principalBps: m['principalBps'] as int? ?? 0,
            diaPago: m['diaPago'] as int? ?? 1,
            baseAnual: m['baseAnual'] as int? ?? 360,
            convencion: _convencion(m['convencion'] as String?),
            modo: _modo(m['modo'] as String?),
            saldoInicialBps: m['saldoInicialBps'] as int?,
            ajusteInicialBps: m['ajusteInicialBps'] as int? ?? 0,
            feciBps: m['feciBps'] as int? ?? 0,
            moneda: m['moneda'] as String? ?? 'USD',
            estado: _estadoPrestamo(m['estado'] as String?),
            notas: m['notas'] as String?,
          ))
          ..id = m['id'] as int
          ..fechaEmision = _pd(m['fechaEmision']) ?? DateTime.now()
          ..fechaCulminacion = _pd(m['fechaCulminacion'])
          ..saldoBancoBps = m['saldoBancoBps'] as int?
          ..saldoBancoFecha = _pd(m['saldoBancoFecha'])
          ..createdAt = _pd(m['createdAt']) ?? DateTime.now(),
    ];
    final segments = <ConditionSegment>[
      for (final m in (data['conditionSegments'] as List? ?? []))
        (ConditionSegment(
          loanId: m['loanId'] as int? ?? 0,
          fechaInicio: _pd(m['fechaInicio']) ?? DateTime.now(),
          fechaFin: _pd(m['fechaFin']),
          tasaBps: m['tasaBps'] as int? ?? 0,
          cuotaBps: m['cuotaBps'] as int? ?? 0,
          seguroBps: m['seguroBps'] as int? ?? 0,
          comisionBps: m['comisionBps'] as int? ?? 0,
          feciBps: m['feciBps'] as int? ?? 0,
        ))..id = m['id'] as int,
    ];
    final payments = <LoanPayment>[
      for (final m in (data['loanPayments'] as List? ?? []))
        (LoanPayment(
          loanId: m['loanId'] as int? ?? 0,
          fecha: _pd(m['fecha']) ?? DateTime.now(),
          cuotaBps: m['cuotaBps'] as int? ?? 0,
          interesRealBps: m['interesRealBps'] as int? ?? 0,
          feciBps: m['feciBps'] as int? ?? 0,
          seguroBps: m['seguroBps'] as int? ?? 0,
          comisionBps: m['comisionBps'] as int? ?? 0,
          zAbonoCapitalBps: m['abonoCapitalBps'] as int? ?? 0,
          origen: _origenPago(m['origen'] as String?),
          recurringRuleId: m['recurringRuleId'] as int?,
          importHash: m['importHash'] as String?,
        ))..id = m['id'] as int,
    ];
    final strategies = <Strategy>[
      for (final m in (data['strategies'] as List? ?? []))
        (Strategy(
            loanId: m['loanId'] as int? ?? 0,
            nombre: m['nombre'] as String? ?? '',
            tipo: _tipoEstrategia(m['tipo'] as String?),
            paramsJson: m['paramsJson'] as String? ?? '{}',
            impactoResumen: m['impactoResumen'] as String?,
          ))
          ..id = m['id'] as int
          ..createdAt = _pd(m['createdAt']) ?? DateTime.now(),
    ];
    final retProfiles = <RetirementProfile>[
      for (final m in (data['retirementProfiles'] as List? ?? []))
        (RetirementProfile(
            nombre: m['nombre'] as String?,
            edadActual: m['edadActual'] as int? ?? 35,
            edadRetiro: m['edadRetiro'] as int? ?? 65,
            ingresoMensualBps: m['ingresoMensualBps'] as int? ?? 0,
            ahorroActualBps: m['ahorroActualBps'] as int? ?? 0,
            aporteMensualBps: m['aporteMensualBps'] as int? ?? 0,
            rendimientoBps: m['rendimientoBps'] as int? ?? 650,
            comisionBps: m['comisionBps'] as int? ?? 100,
            inflacionBps: m['inflacionBps'] as int? ?? 250,
            ingresoDeseadoBps: m['ingresoDeseadoBps'] as int? ?? 0,
            tasaRetiroBps: m['tasaRetiroBps'] as int? ?? 400,
            esperanzaVida: m['esperanzaVida'] as int?,
            isActive: m['isActive'] as bool? ?? true,
          ))
          ..id = m['id'] as int
          ..createdAt = _pd(m['createdAt']) ?? DateTime.now()
          ..updatedAt = _pd(m['updatedAt']) ?? DateTime.now(),
    ];
    final retProducts = <RetirementProduct>[
      for (final m in (data['retirementProducts'] as List? ?? []))
        (RetirementProduct(
            nombre: m['nombre'] as String? ?? '',
            tipo: _retProductType(m['tipo'] as String?),
            proveedores: m['proveedores'] as String? ?? '',
            retornoMinBps: m['retornoMinBps'] as int? ?? 0,
            retornoMaxBps: m['retornoMaxBps'] as int? ?? 0,
            retornoTexto: m['retornoTexto'] as String? ?? '',
            comisionTexto: m['comisionTexto'] as String? ?? '',
            comisionBps: m['comisionBps'] as int?,
            riesgo: m['riesgo'] as int? ?? 3,
            liquidez: _retLiquidity(m['liquidez'] as String?),
            beneficioFiscal: m['beneficioFiscal'] as bool? ?? false,
            beneficioFiscalTexto: m['beneficioFiscalTexto'] as String? ?? '',
            minimoTexto: m['minimoTexto'] as String? ?? '',
            supervisor: m['supervisor'] as String? ?? '',
            nota: m['nota'] as String? ?? '',
            fuenteUrl: m['fuenteUrl'] as String?,
            activo: m['activo'] as bool? ?? true,
          ))
          ..id = m['id'] as int
          ..actualizadoEl = _pd(m['actualizadoEl']) ?? DateTime.now(),
    ];
    final retScenarios = <RetirementScenario>[
      for (final m in (data['retirementScenarios'] as List? ?? []))
        (RetirementScenario(
            profileId: m['profileId'] as int? ?? 0,
            nombre: _retScenarioName(m['nombre'] as String?),
            rendimientoBps: m['rendimientoBps'] as int? ?? 0,
            capitalProyectadoBps: m['capitalProyectadoBps'] as int? ?? 0,
            capitalNecesarioBps: m['capitalNecesarioBps'] as int? ?? 0,
            brechaBps: m['brechaBps'] as int? ?? 0,
            aporteRequeridoBps: m['aporteRequeridoBps'] as int? ?? 0,
            ingresoEstimadoBps: m['ingresoEstimadoBps'] as int? ?? 0,
            replacementBps: m['replacementBps'] as int? ?? 0,
            readiness: m['readiness'] as int? ?? 0,
          ))
          ..id = m['id'] as int
          ..createdAt = _pd(m['createdAt']) ?? DateTime.now(),
    ];
    final retHoldings = <RetirementHolding>[
      for (final m in (data['retirementHoldings'] as List? ?? []))
        (RetirementHolding(
            profileId: m['profileId'] as int? ?? 0,
            productId: m['productId'] as int? ?? 0,
            investmentHoldingId: m['investmentHoldingId'] as int?,
            saldoBps: m['saldoBps'] as int? ?? 0,
            aporteRecurrenteBps: m['aporteRecurrenteBps'] as int?,
            notas: m['notas'] as String?,
          ))
          ..id = m['id'] as int
          ..fechaInicio = _pd(m['fechaInicio']) ?? DateTime.now(),
    ];

    await _isar.writeTxn(() async {
      // Full-replace: clear every managed collection.
      await _isar.transactions.clear();
      await _isar.categorys.clear();
      await _isar.budgets.clear();
      await _isar.recurringRules.clear();
      await _isar.savingsGoals.clear();
      await _isar.savingsContributions.clear();
      await _isar.holdings.clear();
      await _isar.holdingContributions.clear();
      await _isar.priceSnapshots.clear();
      await _isar.investmentLots.clear();
      await _isar.importRecords.clear();
      await _isar.loans.clear();
      await _isar.conditionSegments.clear();
      await _isar.loanPayments.clear();
      await _isar.strategys.clear();
      await _isar.retirementProfiles.clear();
      await _isar.retirementProducts.clear();
      await _isar.retirementScenarios.clear();
      await _isar.retirementHoldings.clear();

      // Insert parents before children (logical FK order, FR-011).
      await _isar.categorys.putAll(cats);
      await _isar.recurringRules.putAll(rules);
      await _isar.budgets.putAll(budgets);
      await _isar.savingsGoals.putAll(goals);
      await _isar.savingsContributions.putAll(contribs);
      await _isar.transactions.putAll(txns);
      await _isar.holdings.putAll(holdings);
      await _isar.holdingContributions.putAll(holdingContribs);
      await _isar.investmentLots.putAll(lots);
      await _isar.priceSnapshots.putAll(snapshots);
      await _isar.importRecords.putAll(imports);
      await _isar.loans.putAll(loans);
      await _isar.conditionSegments.putAll(segments);
      await _isar.loanPayments.putAll(payments);
      await _isar.strategys.putAll(strategies);
      await _isar.retirementProfiles.putAll(retProfiles);
      await _isar.retirementProducts.putAll(retProducts);
      await _isar.retirementScenarios.putAll(retScenarios);
      await _isar.retirementHoldings.putAll(retHoldings);

      final s = data['settings'];
      if (s is Map<String, dynamic>) {
        final settings = AppSettings(
          pinHash: null, // PIN is local to the device: never restored (FR-014)
          biometricEnabled: s['biometricEnabled'] as bool? ?? false,
          reminderEnabled: s['reminderEnabled'] as bool? ?? false,
          reminderHour: s['reminderHour'] as int? ?? 20,
          reminderMinute: s['reminderMinute'] as int? ?? 0,
          defaultCurrency: s['defaultCurrency'] as String? ?? 'USD',
          themeMode: s['themeMode'] as String? ?? 'light',
          localeMode: s['localeMode'] as String? ?? 'es',
          themeChoiceMade: s['themeChoiceMade'] as bool? ?? false,
          userName: s['userName'] as String?,
          isImported: s['isImported'] as bool? ?? false,
          onboardingDone: s['onboardingDone'] as bool? ?? false,
          investmentsEnabled: s['investmentsEnabled'] as bool? ?? false,
          navReminderEnabled: s['navReminderEnabled'] as bool? ?? true,
          voiceEntryEnabled: s['voiceEntryEnabled'] as bool? ?? false,
          loansEnabled: s['loansEnabled'] as bool? ?? false,
          retirementEnabled: s['retirementEnabled'] as bool? ?? false,
          sampleDataLoaded: s['sampleDataLoaded'] as bool? ?? false,
          walletCaptureEnabled: s['walletCaptureEnabled'] as bool? ?? false,
          loanPaymentsToConsumo: s['loanPaymentsToConsumo'] as bool?,
          lastExportDate: _pd(s['lastExportDate']),
          lastBackupDate: _pd(s['lastBackupDate']),
          avatarPath: s['avatarPath'] as String?,
          fabFracX: (s['fabFracX'] as num?)?.toDouble() ?? 0.85,
          fabFracY: (s['fabFracY'] as num?)?.toDouble() ?? 0.78,
          dbSchemaVersion: s['dbSchemaVersion'] as int? ?? 0,
        )..id = 0;
        await _isar.appSettings.put(settings);
      }
    });
  }

  Future<void> restoreFile(File file, {String? password}) async =>
      restoreJson(await file.readAsString(), password: password);
}
