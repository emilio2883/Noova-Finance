import 'package:isar_community/isar.dart';

part 'strategy.g.dart';

/// Kind of payoff strategy. `refinanciar` is reserved for schema stability but
/// NOT implemented in v1 (hidden in the UI).
enum TipoEstrategia {
  abonoMensual,
  cuotaPct,
  abonoAnual,
  pagoUnico,
  metaFecha,
  refinanciar,
}

/// A saved payoff scenario for a [Loan] (Préstamos, feature 013).
///
/// Persists only the strategy inputs and a presentation cache; the actual plan
/// is always recomputed by `loan_calculator`. Parameter values are `int` bps.
@collection
class Strategy {
  Id id = Isar.autoIncrement;

  /// Logical FK to `Loan.id`.
  @Index()
  int loanId;

  /// Scenario name.
  String nombre;

  /// Strategy kind.
  @Enumerated(EnumType.name)
  TipoEstrategia tipo;

  /// Serialized parameters (e.g. `{"montoBps":30000}`), money in `int` bps.
  String paramsJson;

  /// Presentational cache of the impact (e.g. "Abonar $300/mes…").
  String? impactoResumen;

  /// Creation audit timestamp.
  DateTime createdAt = DateTime.now();

  Strategy({
    this.loanId = 0,
    this.nombre = '',
    this.tipo = TipoEstrategia.abonoMensual,
    this.paramsJson = '{}',
    this.impactoResumen,
  });
}
