import 'package:isar_community/isar.dart';

part 'retirement_scenario.g.dart';

enum RetirementScenarioName { conservador, base, optimista }

@collection
class RetirementScenario {
  Id id = Isar.autoIncrement;

  @Index()
  int profileId = 0;

  @Enumerated(EnumType.name)
  RetirementScenarioName nombre = RetirementScenarioName.base;

  int rendimientoBps = 0;
  int capitalProyectadoBps = 0;
  int capitalNecesarioBps = 0;
  int brechaBps = 0;
  int aporteRequeridoBps = 0;
  int ingresoEstimadoBps = 0;
  int replacementBps = 0;
  int readiness = 0;
  DateTime createdAt = DateTime.now();

  RetirementScenario({
    this.profileId = 0,
    this.nombre = RetirementScenarioName.base,
    this.rendimientoBps = 0,
    this.capitalProyectadoBps = 0,
    this.capitalNecesarioBps = 0,
    this.brechaBps = 0,
    this.aporteRequeridoBps = 0,
    this.ingresoEstimadoBps = 0,
    this.replacementBps = 0,
    this.readiness = 0,
  });
}
