import 'package:isar_community/isar.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/condition_segment.dart';
import '../models/holding.dart';
import '../models/loan.dart';
import '../models/recurring_rule.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';

/// Loads a realistic demo dataset so a tester can explore the app quickly.
/// All demo transactions are prefixed with "Demo: " so they can be detected.
class SampleDataService {
  final Isar _isar;
  SampleDataService(this._isar);

  static const _tag = 'Demo: ';

  Future<bool> seed() async {
    final existing = await _isar.transactions.where().findAll();
    if (existing.any((t) => (t.description ?? '').startsWith(_tag))) {
      return false; // already seeded
    }

    final now = DateTime.now();
    await _isar.writeTxn(() async {
      final ids = <String, int>{};
      var order = 0;

      Future<int> cat(String name, TransactionType type,
          {int? parent, bool group = false, bool variable = true}) async {
        final c = Category(name: name, type: type, parentId: parent);
        c
          ..isGroup = group
          ..isVariable = variable
          ..isActive = true
          ..order = order++;
        return _isar.categorys.put(c);
      }

      Future<int> principal(String name, TransactionType type) =>
          cat(name, type, group: true, variable: false);

      Future<int> child(int parentId, String name, TransactionType type) =>
          cat(name, type, parent: parentId);

      // Expense tree
      final hogar = await principal('Hogar', TransactionType.expense);
      ids['Alquiler'] = await child(hogar, 'Alquiler', TransactionType.expense);
      ids['IDAAN'] = await child(hogar, 'IDAAN', TransactionType.expense);
      ids['Luz'] = await child(hogar, 'Luz', TransactionType.expense);

      final aliment = await principal('Alimentación', TransactionType.expense);
      ids['Supermercado'] =
          await child(aliment, 'Supermercado', TransactionType.expense);
      ids['Restaurante'] =
          await child(aliment, 'Restaurante', TransactionType.expense);

      final transporte = await principal('Transporte', TransactionType.expense);
      ids['Gasolina'] = await child(transporte, 'Gasolina', TransactionType.expense);
      ids['PANAPASS'] =
          await child(transporte, 'PANAPASS', TransactionType.expense);

      final salud = await principal('Salud', TransactionType.expense);
      ids['Gastos Médicos'] =
          await child(salud, 'Gastos Médicos', TransactionType.expense);

      final entretenimiento =
          await principal('Entretenimiento', TransactionType.expense);
      ids['Streaming'] =
          await child(entretenimiento, 'Streaming', TransactionType.expense);

      // Income tree
      final ingresos = await principal('Ingresos', TransactionType.income);
      ids['Salario'] = await child(ingresos, 'Salario', TransactionType.income);
      ids['Otros Ingresos'] =
          await child(ingresos, 'Otros Ingresos', TransactionType.income);

      // Transactions over the last 3 months (Demo).
      Future<void> txn(DateTime d, int bps, TransactionType type, String catName,
          String desc) async {
        final t = Transaction(
          date: d,
          amountBps: bps,
          type: type,
          categoryId: ids[catName]!,
          description: '$_tag$desc',
        );
        await _isar.transactions.put(t);
      }

      for (var i = 0; i < 3; i++) {
        final y = now.year;
        final m = now.month - i;
        final base = DateTime(y, m, 1);
        final mm = base.month;
        final yy = base.year;
        // Ingresos (quincenal)
        await txn(DateTime(yy, mm, 15), 1200000, TransactionType.income,
            'Salario', 'Salario 1ª quincena');
        await txn(DateTime(yy, mm, 28), 1200000, TransactionType.income,
            'Salario', 'Salario 2ª quincena');
        await txn(DateTime(yy, mm, 20), 150000, TransactionType.income,
            'Otros Ingresos', 'Freelance');
        // Gastos
        await txn(DateTime(yy, mm, 3), 650000, TransactionType.expense,
            'Alquiler', 'Alquiler');
        await txn(DateTime(yy, mm, 5), 210000, TransactionType.expense,
            'Supermercado', 'Supermercado');
        await txn(DateTime(yy, mm, 18), 185000, TransactionType.expense,
            'Supermercado', 'Supermercado');
        await txn(DateTime(yy, mm, 7), 60000, TransactionType.expense,
            'Gasolina', 'Gasolina');
        await txn(DateTime(yy, mm, 22), 65000, TransactionType.expense,
            'Gasolina', 'Gasolina');
        await txn(DateTime(yy, mm, 10), 45000, TransactionType.expense,
            'Restaurante', 'Restaurante');
        await txn(DateTime(yy, mm, 12), 35000, TransactionType.expense,
            'IDAAN', 'Agua IDAAN');
        await txn(DateTime(yy, mm, 14), 82000, TransactionType.expense,
            'Luz', 'Luz');
        await txn(DateTime(yy, mm, 16), 25000, TransactionType.expense,
            'PANAPASS', 'PANAPASS');
        await txn(DateTime(yy, mm, 24), 15990, TransactionType.expense,
            'Streaming', 'Netflix');
        await txn(DateTime(yy, mm, 9), 40000, TransactionType.expense,
            'Gastos Médicos', 'Farmacia');
      }

      // Budgets (monthly)
      Future<void> budget(String catName, int bps) async {
        await _isar.budgets.put(Budget(
          categoryId: ids[catName]!,
          amountPerQuincenaBps: bps,
          alertThreshold: 80,
          period: BudgetPeriod.mes,
        ));
      }

      await budget('Supermercado', 450000);
      await budget('Gasolina', 150000);
      await budget('Restaurante', 80000);

      // Goals
      await _isar.savingsGoals.put(SavingsGoal(
        name: 'Fondo de emergencia',
        targetBps: 30000000, // 3,000.00
        savedBps: 5000000, // 500.00
        iconName: 'savings',
      ));
      await _isar.savingsGoals.put(SavingsGoal(
        name: 'Viaje',
        targetBps: 15000000, // 1,500.00
        savedBps: 3000000, // 300.00
        iconName: 'flight',
      ));

      // Subscriptions (recurring rules)
      Future<void> sub(String label, int bps, int day) async {
        final r = RecurringRule(
          categoryId: ids['Streaming']!,
          amountBps: bps,
          frequency: RecurringFrequency.monthly,
          type: TransactionType.expense,
          activationDay: day,
          isActive: true,
          startDate: DateTime(now.year, now.month, day),
          label: label,
          isSubscription: true,
        );
        await _isar.recurringRules.put(r);
      }

      await sub('Netflix', 15990, 5);
      await sub('Spotify', 10990, 8);

      // Investments: one nav fund + one manual CD
      final progreso = Holding(
        ticker: '',
        name: 'Fondo Progreso',
        assetClass: 'Fondos',
        quantityBps: 100000, // 10 cuotas
        avgCostBps: 0,
        valuationMode: 'nav',
        navBps: 125000, // 12.50 por cuota
        navUpdatedAt: now,
        investedBps: 1000000, // 100 aportado
      );
      await _isar.holdings.put(progreso);
      final cd = Holding(
        ticker: '',
        name: 'CD Banco General',
        assetClass: 'Bonos',
        valuationMode: 'manual',
        manualValueBps: 5000000, // 500.00
        manualUpdatedAt: now,
        investedBps: 4800000,
      );
      await _isar.holdings.put(cd);

      // Loan/Deuda: a consumer loan started ~2 years ago.
      final loan = Loan(
        nombre: 'Préstamo Auto (Demo)',
        banco: 'Banco General',
        principalBps: 50000000, // 5,000.00
        diaPago: 10,
        baseAnual: 360,
        convencion: Convencion.conv30360,
        modo: ModoPrestamo.calc,
        moneda: 'USD',
        estado: EstadoPrestamo.activo,
      )..fechaEmision = DateTime(now.year - 2, now.month, 10);
      await _isar.loans.put(loan);
      await _isar.conditionSegments.put(ConditionSegment(
        loanId: loan.id,
        fechaInicio: loan.fechaEmision,
        tasaBps: 850, // 8.5%
        cuotaBps: 3500000, // 350.00
        seguroBps: 15000,
        comisionBps: 0,
      ));
    });
    return true;
  }
}
