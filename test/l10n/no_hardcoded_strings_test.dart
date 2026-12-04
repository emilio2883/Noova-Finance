import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// SC-005 / FR-007 — guardián "sin strings hardcodeados" de la fase (a).
///
/// Inspecciona el CÓDIGO FUENTE de las 10 superficies cubiertas y falla si
/// encuentra un literal de texto visible pasado directamente a un widget de
/// texto (`Text('…')`) o a una propiedad textual (`labelText: '…'`,
/// `hintText:`, `tooltip:`, `prefixText:`, `label:`, `title:`, `subtitle:`,
/// `helpText:`). Los literales de interpolación pura (`'${…}'`), las rutas
/// (`'/settings/…'`) y los textos de formato no traducibles se permiten.
///
/// Excepciones admitidas (documentadas en el plan §5.7/§8.5): endónimos y
/// formatos como '0.00' o el prefijo de moneda — que además viven en el ARB.
void main() {
  // Las 10 superficies de fase (a) (spec §"Alcance de la fase (a)").
  const files = <String>[
    'lib/shared/widgets/main_nav_bar.dart',
    'lib/features/settings/settings_screen.dart',
    'lib/features/settings/screens/settings_language_screen.dart',
    'lib/features/dashboard/dashboard_screen.dart',
    'lib/features/dashboard/widgets/saldo_card.dart',
    'lib/features/dashboard/widgets/utilidad_card.dart',
    'lib/features/transaction/quick_add_modal.dart',
    'lib/shared/widgets/amount_input.dart',
    'lib/shared/widgets/category_selector.dart',
    'lib/shared/widgets/date_picker_field.dart',
  ];

  String stripComments(String src) {
    var s = src.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
    s = s.replaceAll(RegExp(r'//[^\n]*'), '');
    return s;
  }

  bool looksLikeVisibleProse(String value) {
    final v = value.trim();
    if (v.isEmpty) return false;
    if (v.startsWith(r'$')) return false; // interpolación pura
    if (v.startsWith('/')) return false; // ruta
    if (!RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').hasMatch(v)) {
      return false; // símbolos
    }
    return true;
  }

  // Literales pasados a Text('…').
  final textLiteral = RegExp(r"""Text\(\s*(?:const\s+)?['"]([^'"\n]*?)['"]""");
  // Literales pasados a propiedades textuales con nombre.
  final namedLiteral = RegExp(
      r"""(?:hintText|labelText|tooltip|prefixText|helpText|label|title|subtitle)\s*:\s*(?:const\s+)?['"]([^'"\n]*?)['"]""");

  for (final path in files) {
    test('sin strings visibles hardcodeados: ${path.split('/').last}', () {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: 'no existe $path');
      final src = stripComments(file.readAsStringSync());

      // Debe usar el catálogo (sanity).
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
      expect(
        violations,
        isEmpty,
        reason:
            '$path tiene texto visible hardcodeado (debe venir del catálogo):\n'
            '${violations.join('\n')}',
      );
    });
  }

  test('cada superficie de fase (a) está en la lista (10 archivos)', () {
    expect(files.length, 10);
    for (final p in files) {
      expect(File(p).existsSync(), isTrue, reason: 'falta $p');
    }
  });
}
