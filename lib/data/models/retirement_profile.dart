import 'package:isar_community/isar.dart';

part 'retirement_profile.g.dart';

/// Private retirement plan assumptions. All money is stored in int BPS
/// (ten-thousandths of USD); rates are percentage basis points (6.25% = 625).
@collection
class RetirementProfile {
  Id id = Isar.autoIncrement;
  String? nombre;

  int edadActual = 35;
  int edadRetiro = 65;
  int ingresoMensualBps = 0;
  int ahorroActualBps = 0;
  int aporteMensualBps = 0;
  int rendimientoBps = 650;
  int comisionBps = 100;
  int inflacionBps = 250;
  int ingresoDeseadoBps = 0;
  int tasaRetiroBps = 400;

  /// Only educational/reference in this phase; does not change the engine.
  int? esperanzaVida;

  bool isActive = true;
  DateTime createdAt = DateTime.now();
  DateTime updatedAt = DateTime.now();

  RetirementProfile({
    this.nombre,
    this.edadActual = 35,
    this.edadRetiro = 65,
    this.ingresoMensualBps = 0,
    this.ahorroActualBps = 0,
    this.aporteMensualBps = 0,
    this.rendimientoBps = 650,
    this.comisionBps = 100,
    this.inflacionBps = 250,
    this.ingresoDeseadoBps = 0,
    this.tasaRetiroBps = 400,
    this.esperanzaVida,
    this.isActive = true,
  });
}
