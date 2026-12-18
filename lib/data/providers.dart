import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import 'database.dart';
import 'repositories/budget_repo.dart';
import 'repositories/category_repo.dart';
import 'repositories/recurring_repo.dart';
import 'repositories/savings_goal_repo.dart';
import 'repositories/settings_repo.dart';
import 'repositories/transaction_repo.dart';
import 'repositories/holding_repo.dart';
import 'repositories/price_snapshot_repo.dart';
import 'repositories/holding_contribution_repo.dart';
import 'repositories/investment_lot_repo.dart';
import 'repositories/loan_repo.dart';
import 'repositories/condition_segment_repo.dart';
import 'repositories/loan_payment_repo.dart';
import 'services/portfolio_calculator.dart';
import 'services/holding_lots_service.dart';
import 'services/market_data_service.dart';
import 'models/holding.dart';
import 'models/investment_lot.dart';
import 'models/price_snapshot.dart';
import '../core/app_flags.dart';
import 'services/budget_checker.dart';
import 'services/backup_service.dart';
import 'services/csv_exporter.dart';
import 'services/excel_exporter.dart';
import 'services/excel_importer.dart';
import 'services/pdf_exporter.dart';
import 'services/recurring_generator.dart';
import 'services/saldo_calculator.dart';
import 'services/biometric_service.dart';

/// Opens the Isar database lazily.
final isarProvider = FutureProvider<Isar>((ref) async {
  return AppDatabase.instance;
});

/// Repositories
final categoryRepoProvider = FutureProvider<CategoryRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  // No auto-seed: a fresh install / after 'Borrar todos los datos' the app
  // starts truly empty. Categories come from the imported Excel (suggested)
  // or are created manually by the user.
  return CategoryRepository(isar);
});

final transactionRepoProvider =
    FutureProvider<TransactionRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return TransactionRepository(isar);
});

final recurringRepoProvider = FutureProvider<RecurringRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return RecurringRepository(isar);
});

final budgetRepoProvider = FutureProvider<BudgetRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return BudgetRepository(isar);
});

final savingsGoalRepoProvider =
    FutureProvider<SavingsGoalRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return SavingsGoalRepository(isar);
});

final settingsRepoProvider = FutureProvider<SettingsRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return SettingsRepository(isar);
});

/// Services
final saldoCalculatorProvider = Provider<SaldoCalculator>((ref) {
  return SaldoCalculator();
});

final recurringGeneratorProvider =
    FutureProvider<RecurringGenerator>((ref) async {
  final recurringRepo = await ref.watch(recurringRepoProvider.future);
  final transactionRepo = await ref.watch(transactionRepoProvider.future);
  final isar = await ref.watch(isarProvider.future);
  return RecurringGenerator(
    recurringRepo,
    transactionRepo,
    loanRepo: LoanRepository(isar),
    conditionSegmentRepo: ConditionSegmentRepository(isar),
    loanPaymentRepo: LoanPaymentRepository(isar),
  );
});

final budgetCheckerProvider = FutureProvider<BudgetChecker>((ref) async {
  final budgetRepo = await ref.watch(budgetRepoProvider.future);
  final transactionRepo = await ref.watch(transactionRepoProvider.future);
  return BudgetChecker(budgetRepo, transactionRepo);
});

final excelImporterProvider = FutureProvider<ExcelImporter>((ref) async {
  final transactionRepo = await ref.watch(transactionRepoProvider.future);
  final categoryRepo = await ref.watch(categoryRepoProvider.future);
  return ExcelImporter(transactionRepo, categoryRepo);
});

final excelExporterProvider = FutureProvider<ExcelExporter>((ref) async {
  final transactionRepo = await ref.watch(transactionRepoProvider.future);
  final categoryRepo = await ref.watch(categoryRepoProvider.future);
  return ExcelExporter(transactionRepo, categoryRepo);
});

final csvExporterProvider = FutureProvider<CsvExporter>((ref) async {
  final txn = await ref.watch(transactionRepoProvider.future);
  final cat = await ref.watch(categoryRepoProvider.future);
  return CsvExporter(txn, cat);
});

final pdfExporterProvider = FutureProvider<PdfExporter>((ref) async {
  final txn = await ref.watch(transactionRepoProvider.future);
  final cat = await ref.watch(categoryRepoProvider.future);
  final isar = await ref.watch(isarProvider.future);
  return PdfExporter(
    txn,
    cat,
    holdingRepo: HoldingRepository(isar),
    priceRepo: PriceSnapshotRepository(isar),
    loanRepo: LoanRepository(isar),
    condRepo: ConditionSegmentRepository(isar),
    payRepo: LoanPaymentRepository(isar),
  );
});

final backupServiceProvider = FutureProvider<BackupService>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return BackupService(isar);
});

/// Investments
final holdingRepoProvider = FutureProvider<HoldingRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return HoldingRepository(isar);
});

final priceSnapshotRepoProvider =
    FutureProvider<PriceSnapshotRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return PriceSnapshotRepository(isar);
});

final holdingContributionRepoProvider =
    FutureProvider<HoldingContributionRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return HoldingContributionRepository(isar);
});

final quoteProviderProvider = Provider<QuoteProvider>((ref) {
  return FinnhubQuoteProvider();
});

final holdingsProvider = FutureProvider<List<Holding>>((ref) async {
  final repo = await ref.watch(holdingRepoProvider.future);
  return repo.getAll();
});

final investmentLotRepoProvider =
    FutureProvider<InvestmentLotRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return InvestmentLotRepository(isar);
});

final holdingLotsServiceProvider =
    FutureProvider<HoldingLotsService>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return HoldingLotsService(isar);
});

/// Lots of one holding, ordered by purchase date.
final holdingLotsProvider =
    FutureProvider.family<List<InvestmentLot>, int>((ref, holdingId) async {
  final repo = await ref.watch(investmentLotRepoProvider.future);
  return repo.byHolding(holdingId);
});

final latestPricesProvider =
    FutureProvider<Map<String, PriceSnapshot>>((ref) async {
  final repo = await ref.watch(priceSnapshotRepoProvider.future);
  return repo.latestAll();
});

final portfolioProvider = FutureProvider<PortfolioSummary>((ref) async {
  final holdings = await ref.watch(holdingsProvider.future);
  final prices = await ref.watch(latestPricesProvider.future);
  return PortfolioCalculator.compute(holdings, prices);
});

final investmentsEnabledProvider =
    StateProvider<bool>((ref) => AppFlags.investmentsEnabled);

final priceHistoryProvider = FutureProvider<List<PriceSnapshot>>((ref) async {
  final repo = await ref.watch(priceSnapshotRepoProvider.future);
  return repo.getAll();
});

final voiceEntryEnabledProvider =
    StateProvider<bool>((ref) => AppFlags.voiceEntryEnabled);

final loansEnabledProvider =
    StateProvider<bool>((ref) => AppFlags.loansEnabled);

/// Seam biométrico único (ADR-012), compartido por el toggle de Ajustes y el
/// `LockScreen`. Overridable en tests con un fake.
final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});
