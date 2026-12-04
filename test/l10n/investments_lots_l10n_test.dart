import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/services/investment_cost_calculator.dart';
import 'package:noova_finance/features/investments/investment_lots_section.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

import '../support/l10n.dart';

/// US5 / SC-005 — new lots strings come from AppLocalizations (es/en), and the
/// lots UI source files contain no new hardcoded Spanish visible text.
void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('Lots catalog loads in es/en', () {
    test('editor + section labels differ es/en', () {
      expect(es.invLotAdd, 'Agregar lote');
      expect(en.invLotAdd, 'Add lot');
      expect(es.invLotEdit, 'Editar lote');
      expect(en.invLotEdit, 'Edit lot');
      expect(es.invLotDelete, 'Borrar lote');
      expect(en.invLotDelete, 'Delete lot');
      expect(es.invLotEmpty, 'Aún no hay lotes. Agrega la primera compra.');
      expect(en.invLotEmpty, 'No lots yet. Add your first purchase.');
      expect(es.invLotSummaryTotalCost, 'Costo total');
      expect(en.invLotSummaryTotalCost, 'Total cost');
      expect(es.invLotSummaryShares, 'Acciones');
      expect(en.invLotSummaryShares, 'Shares');
      expect(es.invLotSummaryAvgPrice, 'Precio promedio');
      expect(en.invLotSummaryAvgPrice, 'Average price');
      expect(es.invLotManage, 'Gestionar lotes');
      expect(en.invLotManage, 'Manage lots');
    });

    test('placeholder invLotCount renders in both languages', () {
      expect(es.invLotCount(3), contains('3 lotes'));
      expect(en.invLotCount(3), contains('3 lots'));
    });

    test('error messages differ es/en', () {
      expect(es.invLotErrorQuantity, isNot(en.invLotErrorQuantity));
      expect(es.invLotErrorPrice, isNot(en.invLotErrorPrice));
      expect(es.invLotErrorCommission, isNot(en.invLotErrorCommission));
    });
  });

  testWidgets('lots UI renders in es and en from the catalog', (tester) async {
    Widget build(Locale locale) => wrapL10n(
          Scaffold(
            body: LotsView(
              lots: const [],
              cost: InvestmentCostCalculator.compute(const []),
              holdingTicker: 'AAPL',
              onAdd: () {},
              onEdit: (_) {},
              onDelete: (_) {},
            ),
          ),
          locale: locale,
        );

    await tester.pumpWidget(build(const Locale('es')));
    expect(find.text('Agregar lote'), findsOneWidget);
    expect(find.text('Aún no hay lotes. Agrega la primera compra.'),
        findsOneWidget);

    await tester.pumpWidget(build(const Locale('en')));
    expect(find.text('Add lot'), findsOneWidget);
    expect(find.text('No lots yet. Add your first purchase.'), findsOneWidget);
  });

  group('Guardian — no new hardcoded Spanish in lots UI files', () {
    const files = [
      'lib/features/investments/investment_lots_section.dart',
      'lib/features/investments/investment_lot_editor_sheet.dart',
    ];

    String stripComments(String src) {
      var s = src.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
      s = s.replaceAll(RegExp(r'//[^\n]*'), '');
      return s;
    }

    bool looksLikeVisibleProse(String value) {
      final v = value.trim();
      if (v.isEmpty) return false;
      if (v.startsWith(r'$')) return false; // pure interpolation
      if (v.startsWith('/')) return false; // route
      if (!RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').hasMatch(v)) return false;
      return true;
    }

    final textLiteral =
        RegExp(r"""Text\(\s*(?:const\s+)?['"]([^'"\n]*?)['"]""");
    final namedLiteral = RegExp(
        r"""(?:hintText|labelText|tooltip|prefixText|helpText|label|title|subtitle)\s*:\s*(?:const\s+)?['"]([^'"\n]*?)['"]""");

    for (final path in files) {
      test('sin strings visibles hardcodeados: ${path.split('/').last}', () {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'no existe $path');
        final src = stripComments(file.readAsStringSync());
        expect(src.contains('AppLocalizations'), isTrue,
            reason: '$path no referencia AppLocalizations');

        final violations = <String>[];
        for (final re in [textLiteral, namedLiteral]) {
          for (final m in re.allMatches(src)) {
            final value = m.group(1) ?? '';
            if (looksLikeVisibleProse(value)) {
              violations.add(m.group(0)!.trim());
            }
          }
        }
        expect(violations, isEmpty,
            reason: '$path tiene texto visible hardcodeado:\n'
                '${violations.join('\n')}');
      });
    }
  });
}
