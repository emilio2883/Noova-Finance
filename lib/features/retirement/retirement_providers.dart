import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_flags.dart';
import '../../data/models/retirement_holding.dart';
import '../../data/models/retirement_product.dart';
import '../../data/models/retirement_profile.dart';
import '../../data/providers.dart';
import '../../data/repositories/retirement_repos.dart';
import '../../data/seed/retirement_products_seed.dart';
import '../../data/services/retirement_calculator.dart';

final retirementEnabledProvider =
    StateProvider<bool>((ref) => AppFlags.retirementEnabled);

final retirementProfileRepoProvider =
    FutureProvider<RetirementProfileRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return RetirementProfileRepository(isar);
});

final retirementProductRepoProvider =
    FutureProvider<RetirementProductRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final repo = RetirementProductRepository(isar);
  if (await repo.count() == 0) {
    // Safety net if the migration has not run yet (e.g. older DB).
    final seed = buildRetirementSeed();
    await repo.putAll(seed);
  }
  return repo;
});

final retirementScenarioRepoProvider =
    FutureProvider<RetirementScenarioRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return RetirementScenarioRepository(isar);
});

final retirementHoldingRepoProvider =
    FutureProvider<RetirementHoldingRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return RetirementHoldingRepository(isar);
});

final retirementProfileProvider =
    FutureProvider<RetirementProfile?>((ref) async {
  final repo = await ref.watch(retirementProfileRepoProvider.future);
  return repo.getActive();
});

final retirementProductsProvider =
    FutureProvider<List<RetirementProduct>>((ref) async {
  final repo = await ref.watch(retirementProductRepoProvider.future);
  return repo.getAll();
});

RetirementInputs inputsFromProfile(RetirementProfile p) => RetirementInputs(
      edadActual: p.edadActual,
      edadRetiro: p.edadRetiro,
      ingresoMensualBps: p.ingresoMensualBps,
      ahorroActualBps: p.ahorroActualBps,
      aporteMensualBps: p.aporteMensualBps,
      rendimientoBps: p.rendimientoBps,
      comisionBps: p.comisionBps,
      inflacionBps: p.inflacionBps,
      ingresoDeseadoBps: p.ingresoDeseadoBps,
      tasaRetiroBps: p.tasaRetiroBps,
    );

final retirementResultProvider =
    FutureProvider<RetirementResult?>((ref) async {
  final profile = await ref.watch(retirementProfileProvider.future);
  if (profile == null) return null;
  return RetirementCalculator.calculate(inputsFromProfile(profile));
});

final retirementHoldingsProvider =
    FutureProvider<List<RetirementHolding>>((ref) async {
  final profile = await ref.watch(retirementProfileProvider.future);
  if (profile == null) return [];
  final repo = await ref.watch(retirementHoldingRepoProvider.future);
  return repo.byProfile(profile.id);
});
