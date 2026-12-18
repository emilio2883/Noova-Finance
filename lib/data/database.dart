import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'models/app_settings.dart';
import 'models/budget.dart';
import 'models/category.dart';
import 'models/import_record.dart';
import 'models/recurring_rule.dart';
import 'models/savings_contribution.dart';
import 'models/savings_goal.dart';
import 'models/transaction.dart';
import 'models/holding.dart';
import 'models/price_snapshot.dart';
import 'models/holding_contribution.dart';
import 'models/investment_lot.dart';
import 'models/loan.dart';
import 'models/condition_segment.dart';
import 'models/loan_payment.dart';
import 'models/strategy.dart';
import 'models/pending_capture.dart';
import 'models/merchant_rule.dart';
import 'models/card_account.dart';
import 'models/loan_collateral.dart';
import 'models/loan_valuation.dart';
import 'models/retirement_profile.dart';
import 'models/retirement_product.dart';
import 'models/retirement_scenario.dart';
import 'models/retirement_holding.dart';

/// Isar database setup. Offline-first: all data lives on device.
class AppDatabase {
  static Isar? _instance;

  static Future<Isar> get instance async {
    if (_instance != null) return _instance!;
    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        RecurringRuleSchema,
        BudgetSchema,
        AppSettingsSchema,
        ImportRecordSchema,
        SavingsGoalSchema,
        SavingsContributionSchema,
        HoldingSchema,
        PriceSnapshotSchema,
        HoldingContributionSchema,
        InvestmentLotSchema,
        LoanSchema,
        ConditionSegmentSchema,
        LoanPaymentSchema,
        StrategySchema,
        PendingCaptureSchema,
        MerchantRuleSchema,
        CardAccountSchema,
        RetirementProfileSchema,
        RetirementProductSchema,
        RetirementScenarioSchema,
        RetirementHoldingSchema,
        LoanCollateralSchema,
        LoanValuationSchema,
      ],
      directory: dir.path,
      name: 'noova_finance',
    );
    return _instance!;
  }

  /// For tests: inject a mock/test instance.
  static void setInstanceForTesting(Isar isar) {
    _instance = isar;
  }

  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
  }
}
