import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// FR-002 / SC-002 — guardián AMPLIADO de "cero strings de interfaz
/// hardcodeados en `lib/`" (fase b).
///
/// Recorre TODO `lib/features/**` y `lib/shared/**` (salvo `*.g.dart` y los
/// archivos de la frontera de localización: `voice_parser.dart` —léxico NLU— y
/// `reminder_config.dart` —widget latente, no montado—). Falla ante cualquier
/// literal en español en POSICIÓN de texto (`Text('…')` y propiedades textuales
/// con nombre). Los literales de interpolación pura, rutas, `ValueKey`, marca,
/// códigos de moneda y valores de datos persistidos (clases de activo) no
/// producen falso positivo.
void main() {
  const allowlistFiles = <String>{
    'lib/features/voice/voice_parser.dart', // léxico NLU (dictado ES)
    'lib/features/settings/widgets/reminder_config.dart', // latente, no montado
    // Frontera de localización (ADR-010): datos y formatos de intercambio.
    'lib/data/seed/default_categories.dart', // nombres de categoría semilla
    'lib/data/services/csv_exporter.dart', // cabeceras CSV
    'lib/data/services/excel_exporter.dart', // etiquetas Excel
    'lib/data/services/excel_importer.dart', // palabras de detección
    'lib/data/services/recurring_generator.dart', // descripción persistida
    'lib/data/services/backup_service.dart', // mensajes técnicos (UI los mapea)
  };

  const allowlistLiterals = <String>{
    'Noova Finance',
    'Noova',
    'USD',
    'PAB',
    '0.00',
    r'$ ',
    'Acciones',
    'ETFs',
    'Bonos',
    'Cripto',
    'Fondos',
    'Otros',
  };

  String stripComments(String src) {
    var s = src.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
    s = s.replaceAll(RegExp(r'//[^\n]*'), '');
    return s;
  }

  final accents = RegExp(r'[áéíóúÁÉÍÓÚñÑüÜ¿¡]');
  const stopwords = {
    'de',
    'la',
    'el',
    'los',
    'las',
    'un',
    'una',
    'que',
    'con',
    'por',
    'para',
    'del',
    'al',
    'se',
    'su',
    'en',
    'no',
    'sin',
    'guardar',
    'cancelar',
    'eliminar',
    'borrar',
    'crear',
    'buscar',
    'aplicar',
    'quitar',
    'cambiar',
    'editar',
    'cerrar',
    'limpiar',
    'volver',
    'nuevo',
    'nueva',
    'agregar',
    'importar',
    'exportar',
    'respaldar',
    'restaurar',
    'idioma',
    'ajustes',
    'ingreso',
    'gasto',
    'gastos',
    'ingresos',
    'categoria',
    'categoría',
    'presupuesto',
    'presupuestos',
    'meta',
    'metas',
    'ahorro',
    'cuenta',
    'total',
    'saldo',
    'disponible',
    'mes',
    'quincena',
    'periodo',
    'fecha',
    'monto',
    'cantidad',
    'precio',
    'accion',
    'acción',
    'acciones',
    'lote',
    'lotes',
    'compra',
    'venta',
    'dividendo',
    'portafolio',
    'inversion',
    'inversión',
    'inversiones',
    'hoy',
    'ayer',
    'semana',
    'año',
    'día',
    'movimiento',
    'movimientos',
    'datos',
    'error',
    'cargar',
    'guardado',
    'alcanzada',
    'superada',
    'proximo',
    'próximo',
    'proxima',
    'próxima',
    'pago',
    'pagos',
    'suscripcion',
    'suscripción',
    'descripcion',
    'descripción',
    'nota',
    'nombre',
    'tipo',
    'valor',
    'acerca',
    'ayuda',
    'selecciona',
    'continuar',
    'bienvenido',
    'empezar',
    'siguiente',
    'atras',
    'atrás',
    'listo',
    'voz',
    'opcional',
    'mensual',
    'quincenal',
    'activa',
    'todos',
    'subcategoria',
    'subcategoría',
    'categorias',
    'categorías',
  };

  bool looksLikeVisibleProse(String raw) {
    var v = raw.trim();
    if (v.startsWith('r')) v = v.substring(1).trimLeft();
    if (v.length >= 2 &&
        (v.startsWith("'") || v.startsWith('"')) &&
        (v.endsWith("'") || v.endsWith('"'))) {
      v = v.substring(1, v.length - 1);
    }
    // Quita interpolaciones (`${...}` y `$ident`): no son prosa.
    v = v
        .replaceAll(RegExp(r'\$\{[^}]*\}'), ' ')
        .replaceAll(RegExp(r'\$[A-Za-z_][A-Za-z0-9_]*'), ' ')
        .trim();
    if (v.isEmpty) return false;
    if (v.startsWith('/')) return false;
    if (allowlistLiterals.contains(v)) return false;
    if (!RegExp(r'[A-Za-záéíóúÁÉÍÓÚñÑüÜ]').hasMatch(v)) return false;
    if (accents.hasMatch(v)) return true;
    final words = RegExp(r"[A-Za-záéíóúÁÉÍÓÚñÑüÜ]+")
        .allMatches(v.toLowerCase())
        .map((m) => m.group(0)!)
        .toList();
    final hits = words.where(stopwords.contains).length;
    return hits >= 1 && words.length <= 12;
  }

  final textLit = RegExp(
      r"""Text\(\s*(?:const\s+)?((?:r)?'(?:[^'\\\n]|\\.)*'|(?:r)?"(?:[^"\\\n]|\\.)*")""");
  final namedLit = RegExp(
      r"""(?:channelDescription|hintText|labelText|helperText|errorText|prefixText|suffixText|tooltip|semanticLabel|label|title|subtitle|message|content|helpText)\s*:\s*(?:const\s+)?((?:r)?'(?:[^'\\\n]|\\.)*'|(?:r)?"(?:[^"\\\n]|\\.)*")""");

  int lineOf(String src, int index) =>
      '\n'.allMatches(src.substring(0, index)).length + 1;

  /// Índice del delimitador de cierre que casa con el de apertura en
  /// [openIndex] (saltando literales de cadena). Devuelve -1 si no casa.
  int matchClosing(String src, int openIndex, String open, String close) {
    var depth = 0;
    var inSingle = false, inDouble = false;
    for (var i = openIndex; i < src.length; i++) {
      final ch = src[i];
      if (inSingle) {
        if (ch == '\\') {
          i++;
          continue;
        }
        if (ch == "'") inSingle = false;
        continue;
      }
      if (inDouble) {
        if (ch == '\\') {
          i++;
          continue;
        }
        if (ch == '"') inDouble = false;
        continue;
      }
      if (ch == "'") {
        inSingle = true;
        continue;
      }
      if (ch == '"') {
        inDouble = true;
        continue;
      }
      if (ch == open) {
        depth++;
        continue;
      }
      if (ch == close) {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  /// Literales de cadena pasados POSICIONALMENTE a una API de notificación
  /// (p. ej. `AndroidNotificationDetails('id', 'Canal', …)` o
  /// `zonedSchedule(id, 'Título', 'Cuerpo', …)`). Devuelve (literal, índice).
  List<(String, int)> positionalStringArgs(String src, String api) {
    final out = <(String, int)>[];
    final callRe = RegExp('\\b${RegExp.escape(api)}\\s*\\(');
    final pure = RegExp(
        r"""^(?:const\s+)?(?:r)?('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")$""");
    for (final m in callRe.allMatches(src)) {
      final open = m.end - 1;
      final close = matchClosing(src, open, '(', ')');
      if (close < 0) continue;
      // Divide los argumentos de nivel superior por comas.
      final spans = <(int, int)>[];
      var depth = 0;
      var argStart = open + 1;
      var inSingle = false, inDouble = false;
      for (var i = open + 1; i < close; i++) {
        final ch = src[i];
        if (inSingle) {
          if (ch == '\\') {
            i++;
            continue;
          }
          if (ch == "'") inSingle = false;
          continue;
        }
        if (inDouble) {
          if (ch == '\\') {
            i++;
            continue;
          }
          if (ch == '"') inDouble = false;
          continue;
        }
        if (ch == "'") {
          inSingle = true;
          continue;
        }
        if (ch == '"') {
          inDouble = true;
          continue;
        }
        if (ch == '(' || ch == '[' || ch == '{') {
          depth++;
          continue;
        }
        if (ch == ')' || ch == ']' || ch == '}') {
          depth--;
          continue;
        }
        if (ch == ',' && depth == 0) {
          spans.add((argStart, i));
          argStart = i + 1;
        }
      }
      spans.add((argStart, close));
      for (final s in spans) {
        final raw = src.substring(s.$1, s.$2).trim();
        final mm = pure.firstMatch(raw);
        if (mm != null) out.add((mm.group(1)!, s.$1));
      }
    }
    return out;
  }

  /// Literales devueltos por métodos/getters cuyo nombre contiene `label`
  /// (p. ej. el antiguo `label()` de `period_selector`, que devolvía `'Año…'`
  /// y meses en español). Devuelve (literal, índice).
  List<(String, int)> labelReturnLiterals(String src) {
    final out = <(String, int)>[];
    final sigRe = RegExp(
        r"String\s+(?:get\s+)?[A-Za-z0-9_]*[lL]abel[A-Za-z0-9_]*\s*(?:\([^)]*\))?\s*(\{|=>)");
    final retRe = RegExp(
        r"""(?:return|=>)\s*(?:const\s+)?((?:r)?'(?:[^'\\\n]|\\.)*'|(?:r)?"(?:[^"\\\n]|\\.)*")""");
    for (final m in sigRe.allMatches(src)) {
      String body;
      int bodyStart;
      if (m.group(1) == '=>') {
        final semi = src.indexOf(';', m.end);
        if (semi < 0) continue;
        body = src.substring(m.end, semi);
        bodyStart = m.end;
      } else {
        final open = m.end - 1;
        final close = matchClosing(src, open, '{', '}');
        if (close < 0) continue;
        body = src.substring(open + 1, close);
        bodyStart = open + 1;
      }
      for (final r in retRe.allMatches(body)) {
        out.add((r.group(1)!, bodyStart + r.start));
      }
    }
    return out;
  }

  // Regresión: el guardián endurecido DEBE fallar con el código viejo de F1/F2.
  test('detecta el código viejo de F1/F2 (regresión del guardián)', () {
    const oldLabel = r"""
  String label(DateTime anchor) {
    switch (this) {
      case PeriodView.mes:
        return 'Año ${anchor.year}';
      case PeriodView.anio:
        return 'Año ${anchor.year}';
    }
  }
""";
    final f1 = labelReturnLiterals(oldLabel)
        .where((e) => looksLikeVisibleProse(e.$1))
        .toList();
    expect(f1, isNotEmpty,
        reason: 'Debe detectar "Año …" devuelto por label() (F1)');

    const oldNotif = r"""
    const androidDetails = AndroidNotificationDetails(
      'noova_reminder', 'Recordatorio diario',
      channelDescription: 'Aviso diario para registrar transacciones',
    );
    await _plugin.zonedSchedule(
        1000, 'Noova Finance', '¿Registraste tus transacciones de hoy?', when, details);
""";
    final positional = <String>[
      for (final api in const ['AndroidNotificationDetails', 'zonedSchedule'])
        for (final e in positionalStringArgs(oldNotif, api))
          if (looksLikeVisibleProse(e.$1)) e.$1,
    ];
    expect(positional, isNotEmpty,
        reason: 'Debe detectar canal/cuerpo posicional en español (F2)');

    // channelDescription: (named) también debe detectarse (F2).
    final namedChannel = <String>[
      for (final m in namedLit.allMatches(oldNotif))
        if (looksLikeVisibleProse(m.group(1) ?? '')) m.group(1)!,
    ];
    expect(namedChannel, isNotEmpty,
        reason: 'Debe detectar channelDescription: en español (F2)');
  });

  final files = <File>[];
  for (final root in ['lib']) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final f in dir.listSync(recursive: true)) {
      if (f is File &&
          f.path.endsWith('.dart') &&
          !f.path.endsWith('.g.dart')) {
        final rel = f.path.replaceAll('\\', '/');
        if (rel.contains('lib/l10n/')) continue;
        if (allowlistFiles.contains(rel)) continue;
        files.add(f);
      }
    }
  }

  test('el guardián cubre TODO lib/ (>= 100 archivos)', () {
    expect(files.length, greaterThanOrEqualTo(100));
    // Compara el basename exacto: `qr_invoice_parser.dart` también termina en
    // "voice_parser.dart" y no debe confundirse con el léxico NLU allowlisted.
    expect(
        files.any((f) =>
            f.path.split(RegExp(r'[\\/]')).last == 'voice_parser.dart'),
        isFalse);
  });

  for (final file in files) {
    final rel = file.path.replaceAll('\\', '/');
    test('sin literales de interfaz en español: ${rel.split('/').last}', () {
      final src = stripComments(file.readAsStringSync());
      final violations = <String>[];
      for (final re in [textLit, namedLit]) {
        for (final m in re.allMatches(src)) {
          final value = m.group(1) ?? '';
          if (looksLikeVisibleProse(value)) {
            final line = lineOf(src, m.start);
            violations.add('$rel:$line  ${m.group(0)!.trim()}');
          }
        }
      }
      // Literales pasados POSICIONALMENTE a APIs de notificación
      // (canal/nombre/cuerpo): antes quedaban en español sin detectarse.
      for (final api in const ['AndroidNotificationDetails', 'zonedSchedule']) {
        for (final (literal, idx) in positionalStringArgs(src, api)) {
          if (looksLikeVisibleProse(literal)) {
            final line = lineOf(src, idx);
            violations.add('$rel:$line  $api(arg posicional) $literal');
          }
        }
      }
      // Literales devueltos por métodos tipo `label()`: prosa española que se
      // pinta fuera de `Text('…')` y se escapaba del guardián posicional.
      for (final (literal, idx) in labelReturnLiterals(src)) {
        if (looksLikeVisibleProse(literal)) {
          final line = lineOf(src, idx);
          violations.add('$rel:$line  return $literal');
        }
      }
      expect(violations, isEmpty,
          reason: 'Texto de interfaz en español hardcodeado '
              '(debe venir del catálogo AppLocalizations):\n'
              '${violations.join('\n')}');
    });
  }
}
