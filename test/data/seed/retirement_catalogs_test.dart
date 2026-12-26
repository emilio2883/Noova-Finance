import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/seed/retirement_catalogs.dart';
import 'package:noova_finance/data/seed/retirement_products_seed.dart';

void main() {
  test('PA seed is tagged PA and still has the 7 products', () {
    final pa = buildRetirementSeed();
    expect(pa.length, greaterThanOrEqualTo(7));
    expect(pa.every((p) => p.pais == 'PA'), isTrue);
  });

  test('country packs CO/MX exist with providers and supervisors', () {
    final co = colombiaCatalog();
    final mx = mexicoCatalog();
    expect(co.length, greaterThanOrEqualTo(5));
    expect(mx.length, greaterThanOrEqualTo(5));
    expect(co.every((p) => p.pais == 'CO'), isTrue);
    expect(mx.every((p) => p.pais == 'MX'), isTrue);
    expect(co.any((p) => p.supervisor.contains('Superfinanciera')), isTrue);
    expect(mx.any((p) => p.supervisor.contains('CONSAR')), isTrue);
  });

  test('buildAllRetirementSeed includes PA, CO, MX and generic XX', () {
    final all = buildAllRetirementSeed();
    final countries = all.map((p) => p.pais).toSet();
    expect(countries.containsAll({'PA', 'CO', 'MX', 'XX'}), isTrue);
    expect(all.length, greaterThanOrEqualTo(20));
  });

  test('currency → country mapping', () {
    expect(retirementCountryForCurrency('PAB'), 'PA');
    expect(retirementCountryForCurrency('USD'), 'PA');
    expect(retirementCountryForCurrency('MXN'), 'MX');
    expect(retirementCountryForCurrency('COP'), 'CO');
    expect(retirementCountryForCurrency('CLP'), 'XX');
    expect(retirementCountryForCurrency('ARS'), 'XX');
  });
}
