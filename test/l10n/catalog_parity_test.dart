import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// FR-009 / SC-003 — paridad de catálogo es↔en (100%): mismo conjunto de claves
/// reales (ignorando metadatos `@`), todos los valores no vacíos y placeholders
/// consistentes. Se leen los ARB directamente (offline, determinista).
void main() {
  Map<String, dynamic> load(String p) =>
      jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

  final es = load('lib/l10n/app_es.arb');
  final en = load('lib/l10n/app_en.arb');

  Set<String> realKeys(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@')).toSet();

  test('mismo conjunto de claves reales es/en (sin huérfanas)', () {
    final esK = realKeys(es);
    final enK = realKeys(en);
    expect(esK.difference(enK), isEmpty,
        reason: 'Claves en es sin contraparte en: ${esK.difference(enK)}');
    expect(enK.difference(esK), isEmpty,
        reason: 'Claves en en sin contraparte es: ${enK.difference(esK)}');
    expect(esK.length, greaterThan(400));
  });

  test('todos los valores es/en no vacíos', () {
    for (final k in realKeys(es)) {
      expect((es[k] as String).trim(), isNotEmpty, reason: 'es.$k vacío');
      expect((en[k] as String).trim(), isNotEmpty, reason: 'en.$k vacío');
    }
  });

  test('cada @meta de placeholders tiene su clave de mensaje', () {
    for (final k
        in es.keys.where((k) => k.startsWith('@') && !k.startsWith('@@'))) {
      expect(es.containsKey(k.substring(1)), isTrue,
          reason: '@meta huérfano: $k');
    }
  });

  test('plurales ICU traen forma "other" en ambos idiomas', () {
    for (final k in realKeys(es)) {
      final v = es[k] as String;
      if (v.contains(', plural,')) {
        expect(v.contains('other'), isTrue, reason: 'es.$k sin other');
        expect((en[k] as String).contains('other'), isTrue,
            reason: 'en.$k sin other');
      }
    }
  });

  test('muestras clave difieren es/en (no copia accidental)', () {
    expect(es['goalsTitle'], isNot(equals(en['goalsTitle'])));
    expect(es['budgetTitle'], isNot(equals(en['budgetTitle'])));
    expect(es['categoriesTitle'], isNot(equals(en['categoriesTitle'])));
    expect(es['settingsGeneralTitle'], 'General');
    expect(en['settingsGeneralTitle'], 'General');
  });
}
