import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';

/// Result of a local parse. Any field may be null if uncertain.
class VoiceDraft {
  final TransactionType? type;
  final int? amountBps;
  final int? categoryId;
  final String? description;
  final DateTime date;
  final String raw;
  const VoiceDraft({
    required this.type,
    required this.amountBps,
    required this.categoryId,
    required this.description,
    required this.date,
    required this.raw,
  });
}

const _accentMap = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

String _norm(String s) {
  var out = s.toLowerCase();
  _accentMap.forEach((k, v) => out = out.replaceAll(k, v));
  out = out.replaceAll(RegExp(r'[^a-z0-9., ]'), ' ');
  return out.replaceAll(RegExp(r'\s+'), ' ').trim();
}

const _incomeWords = [
  'ingreso',
  'ingrese',
  'recibi',
  'cobre',
  'deposito',
  'salario',
  'sueldo',
  'pago de',
  'me pagaron',
  'gane',
];
const _expenseWords = [
  'gaste',
  'gasto',
  'pague',
  'pago',
  'compre',
  'compra',
  'saque',
  'retire',
  'abone',
  'cuota',
  'costo',
];

TransactionType? _parseType(String n) {
  for (final w in _incomeWords) {
    if (n.contains(w)) return TransactionType.income;
  }
  for (final w in _expenseWords) {
    if (n.contains(w)) return TransactionType.expense;
  }
  return null;
}

DateTime _parseDate(String n) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (n.contains('anteayer')) return today.subtract(const Duration(days: 2));
  if (n.contains('ayer')) return today.subtract(const Duration(days: 1));
  return today;
}

int? _toBps(Decimal d) => d.shift(4).toBigInt().toInt();
final Decimal _zero = Decimal.zero;

/// Normalizes a numeric token, choosing the decimal vs thousands separator.
/// "1.250,75"→"1250.75", "1,250.75"→"1250.75", "20,50"→"20.50",
/// "20,5"→"20.5", "1,250"→"1250".
String? _normalizeNumToken(String raw) {
  if (raw.contains(',') && raw.contains('.')) {
    if (raw.lastIndexOf(',') > raw.lastIndexOf('.')) {
      return raw.replaceAll('.', '').replaceAll(',', '.'); // 1.250,75
    }
    return raw.replaceAll(',', ''); // 1,250.75
  }
  if (raw.contains(',')) {
    final parts = raw.split(',');
    if (parts.length == 2 && parts[1].isNotEmpty && parts[1].length <= 2) {
      return '${parts[0]}.${parts[1]}'; // decimal comma (1–2 digits)
    }
    return raw.replaceAll(',', ''); // thousands (e.g. 1,250)
  }
  return raw; // only dot or plain digits
}

Decimal? _tryAmount(String token) {
  final norm = _normalizeNumToken(token);
  if (norm == null) return null;
  final d = DecimalUtils.tryParse(norm);
  return (d != null && d > _zero) ? d : null;
}

// --- Spoken Spanish number words (0..999,999, plus "mil"/"millon") ---
const _u = {
  'cero': 0,
  'un': 1,
  'uno': 1,
  'una': 1,
  'dos': 2,
  'tres': 3,
  'cuatro': 4,
  'cinco': 5,
  'seis': 6,
  'siete': 7,
  'ocho': 8,
  'nueve': 9,
  'diez': 10,
  'once': 11,
  'doce': 12,
  'trece': 13,
  'catorce': 14,
  'quince': 15,
  'dieciseis': 16,
  'diecisiete': 17,
  'dieciocho': 18,
  'diecinueve': 19,
  'veinte': 20,
  'veintiuno': 21,
  'veintiun': 21,
  'veintiuna': 21,
  'veintidos': 22,
  'veintitres': 23,
  'veinticuatro': 24,
  'veinticinco': 25,
  'veintiseis': 26,
  'veintisiete': 27,
  'veintiocho': 28,
  'veintinueve': 29,
  'treinta': 30,
  'cuarenta': 40,
  'cincuenta': 50,
  'sesenta': 60,
  'setenta': 70,
  'ochenta': 80,
  'noventa': 90,
};
const _h = {
  'cien': 100,
  'ciento': 100,
  'doscientos': 200,
  'doscientas': 200,
  'trescientos': 300,
  'trescientas': 300,
  'cuatrocientos': 400,
  'cuatrocientas': 400,
  'quinientos': 500,
  'quinientas': 500,
  'seiscientos': 600,
  'seiscientas': 600,
  'setecientos': 700,
  'setecientas': 700,
  'ochocientos': 800,
  'ochocientas': 800,
  'novecientos': 900,
  'novecientas': 900,
};
const _numFillers = {
  'dolares',
  'dolar',
  'pesos',
  'peso',
  'balboas',
  'balboa',
  'usd',
  'centavos',
  'centavo',
  'centimos',
  'centimo',
  'cents',
  'y',
  'de',
  'son',
};

/// Parses a phrase made only of number words + fillers into an int, or null if
/// it contains any non-numeric word. Additive model ("cuarenta y cinco"→45,
/// "mil doscientos"→1200).
int? _wordsToNumber(String phrase) {
  final toks = phrase
      .split(' ')
      .where((w) => w.isNotEmpty && !_numFillers.contains(w))
      .toList();
  if (toks.isEmpty) return null;
  var total = 0;
  var current = 0;
  var any = false;
  for (final w in toks) {
    if (w == 'mil') {
      current = current == 0 ? 1 : current;
      total += current * 1000;
      current = 0;
      any = true;
    } else if (w == 'millon' || w == 'millones') {
      current = current == 0 ? 1 : current;
      total += current * 1000000;
      current = 0;
      any = true;
    } else if (_u.containsKey(w)) {
      current += _u[w]!;
      any = true;
    } else if (_h.containsKey(w)) {
      current += _h[w]!;
      any = true;
    } else {
      return null; // unknown word → not a pure number phrase
    }
  }
  return any ? total + current : null;
}

Decimal? _parseWordsAmount(String n) {
  final toks = n.split(' ').where((w) => w.isNotEmpty).toList();
  bool isNumWord(String w) =>
      _u.containsKey(w) ||
      _h.containsKey(w) ||
      w == 'mil' ||
      w == 'millon' ||
      w == 'millones';
  final runs = <List<int>>[]; // [start, end) token index ranges of number runs
  var i = 0;
  while (i < toks.length) {
    if (isNumWord(toks[i])) {
      var j = i;
      while (j < toks.length) {
        final w = toks[j];
        final isConnY =
            w == 'y' &&
            j > i &&
            j + 1 < toks.length &&
            _u.containsKey(toks[j - 1]) &&
            _u[toks[j - 1]]! >= 30 &&
            _u[toks[j - 1]]! % 10 == 0 &&
            _u.containsKey(toks[j + 1]);
        if (isNumWord(w) || isConnY) {
          j++;
        } else {
          break;
        }
      }
      runs.add([i, j]);
      i = j;
    } else {
      i++;
    }
  }
  if (runs.length < 2) return null;
  // Decimal only when a spoken connector joins two number runs:
  // "veinte con cincuenta" / "mil doscientos con cincuenta".
  for (var k = 0; k < runs.length - 1; k++) {
    final between = toks.sublist(runs[k][1], runs[k + 1][0]);
    if (between.length == 1 &&
        (between[0] == 'con' ||
            between[0] == 'coma' ||
            between[0] == 'punto')) {
      final a = _wordsToNumber(toks.sublist(runs[k][0], runs[k][1]).join(' '));
      final b = _wordsToNumber(
        toks.sublist(runs[k + 1][0], runs[k + 1][1]).join(' '),
      );
      if (a != null && b != null && a > 0) {
        return DecimalUtils.tryParse('$a.${b.toString().padLeft(2, '0')}');
      }
    }
  }
  return null;
}

int? _parseAmountBps(String n) {
  // 1) Spoken decimal with a connector: "20 con 50", "20 punto 50",
  //    "20 coma 50", "20 y 50 centavos", "20 dólares con 50".
  final withConn = [
    RegExp(
      r'(\d[\d.,]*)\s*(?:dolares?|pesos?|balboas?|usd)?\s*(?:con|punto\s*coma|punto|coma)\s*(\d{1,2})\b',
    ),
    RegExp(
      r'(\d[\d.,]*)\s*(?:dolares?|pesos?|balboas?)?\s*y\s*(\d{1,2})\s*(?:centavos?|centimos?|cents?)\b',
    ),
  ];
  for (final re in withConn) {
    final m = re.firstMatch(n);
    if (m != null) {
      final whole = _tryAmount(m.group(1)!);
      if (whole != null) {
        final cents = m.group(2)!.padLeft(2, '0');
        final d = DecimalUtils.tryParse('${whole.toString()}.$cents');
        if (d != null && d > _zero) return _toBps(d);
      }
    }
  }
  // 2) "<int> <cents> centavos" (space separated).
  final cm = RegExp(
    r'(\d[\d.,]*)\s+(\d{1,2})\s*(?:centavos?|centimos?|cents?)\b',
  ).firstMatch(n);
  if (cm != null) {
    final whole = _tryAmount(cm.group(1)!);
    if (whole != null) {
      final d = DecimalUtils.tryParse(
        '${whole.toString()}.${cm.group(2)!.padLeft(2, '0')}',
      );
      if (d != null && d > _zero) return _toBps(d);
    }
  }
  // 3) Plain numeric tokens (first positive).
  for (final m in RegExp(r'\d[\d.,]*').allMatches(n)) {
    final d = _tryAmount(m.group(0)!);
    if (d != null) return _toBps(d);
  }
  // 4) Spoken number words ("veinte con cincuenta", "doscientos").
  final words = _parseWordsAmount(n);
  if (words != null && words > _zero) return _toBps(words);
  return null;
}

int? _matchCategory(String n, List<Category> cats) {
  const rules = [
    (['panapass'], ['panapass']),
    (['supermercado', 'mercado', 'super'], ['supermercado']),
    (['gasolina', 'combustible'], ['gasolina', 'combustible']),
    (
      ['restaurante', 'cafe', 'comida', 'almuerzo', 'cena'],
      ['restaurante', 'cafe'],
    ),
    (
      ['farmacia', 'medico', 'doctor', 'salud'],
      ['medico', 'farmacia', 'salud', 'medic'],
    ),
    (['salario', 'sueldo', 'nomina'], ['salario', 'sueldo', 'nomina']),
    (['freelance', 'freelancer'], ['otros ingresos', 'freelance']),
  ];
  for (final r in rules) {
    final hit = r.$1.any((k) => n.contains(k));
    if (!hit) continue;
    for (final c in cats) {
      final cn = _norm(c.name);
      if (r.$2.any((h) => cn.contains(h)) || r.$1.any((k) => cn.contains(k))) {
        return c.id;
      }
    }
  }
  // Fallback: direct full category name appearance.
  for (final c in cats) {
    if (c.name.trim().isNotEmpty && n.contains(_norm(c.name))) return c.id;
  }
  return null;
}

String? _description(String n) {
  final stop = {
    'en',
    'de',
    'por',
    'para',
    'a',
    'el',
    'la',
    'los',
    'las',
    'un',
    'una',
    'gaste',
    'gasto',
    'pague',
    'pago',
    'compre',
    'compra',
    'recibi',
    'ingreso',
    'ingrese',
    'cobre',
    'saque',
    'retire',
    'abone',
    'cuota',
    'hoy',
    'ayer',
    'anteayer',
    'me',
    'ganaron',
    'gane',
    'costo',
    'deposito',
  };
  final words = n
      .split(' ')
      .where(
        (w) =>
            w.isNotEmpty &&
            !stop.contains(w) &&
            !RegExp(r'^[\d.,]+$').hasMatch(w),
      )
      .toList();
  if (words.isEmpty) return null;
  return words.join(' ');
}

/// Parse a Spanish transcript into a VoiceDraft. Returns null when there is no
/// recognizable amount (the caller should ask to retry).
VoiceDraft? parseVoice(String transcript, List<Category> categories) {
  final n = _norm(transcript);
  if (n.isEmpty) return null;
  final amount = _parseAmountBps(n);
  if (amount == null) return null;
  return VoiceDraft(
    type: _parseType(n),
    amountBps: amount,
    categoryId: _matchCategory(n, categories),
    description: _description(n),
    date: _parseDate(n),
    raw: transcript.trim(),
  );
}

enum VoiceIntent {
  transaction,
  category,
  subcategory,
  budget,
  goal,
  subscription,
}

class VoiceCommand {
  final VoiceIntent intent;
  final String raw;
  final String? name;
  final int? amountBps;
  final String period; // quincena | mensual | anual
  final TransactionType? type;
  const VoiceCommand({
    required this.intent,
    required this.raw,
    this.name,
    this.amountBps,
    this.period = 'mensual',
    this.type,
  });
}

String _parsePeriod(String n) {
  if (n.contains('quincena') || n.contains('quincenal')) return 'quincena';
  if (n.contains('anual') || n.contains('al ano') || n.contains('por ano')) {
    return 'anual';
  }
  return 'mensual';
}

const _intentStop = {
  'categoria',
  'subcategoria',
  'presupuesto',
  'meta',
  'ahorro',
  'objetivo',
  'suscripcion',
  'crear',
  'crea',
  'nueva',
  'nuevo',
  'agregar',
  'registrar',
  'un',
  'una',
  'de',
  'por',
  'para',
  'en',
  'el',
  'la',
  'con',
  'mi',
  'mio',
  'dolar',
  'dolares',
  'mensual',
  'quincenal',
  'quincena',
  'anual',
  'mes',
};

String? _extractName(String n) {
  final words = n
      .split(' ')
      .where(
        (w) =>
            w.isNotEmpty &&
            !_intentStop.contains(w) &&
            !RegExp(r'^[\d.,]+$').hasMatch(w),
      )
      .toList();
  if (words.isEmpty) return null;
  final joined = words.join(' ').trim();
  return joined.isEmpty ? null : joined;
}

/// Parse a spoken command into an intent (transaction by default).
VoiceCommand? parseVoiceCommand(String transcript, List<Category> categories) {
  final n = _norm(transcript);
  if (n.isEmpty) return null;
  VoiceIntent intent = VoiceIntent.transaction;
  if (n.contains('subcategoria')) {
    intent = VoiceIntent.subcategory;
  } else if (n.contains('categoria')) {
    intent = VoiceIntent.category;
  } else if (n.contains('presupuesto')) {
    intent = VoiceIntent.budget;
  } else if (n.contains('meta') ||
      n.contains('ahorro') ||
      n.contains('objetivo')) {
    intent = VoiceIntent.goal;
  } else if (n.contains('suscripcion')) {
    intent = VoiceIntent.subscription;
  }
  final amount = _parseAmountBps(n);
  if (intent == VoiceIntent.transaction && amount == null) return null;
  return VoiceCommand(
    intent: intent,
    raw: transcript.trim(),
    name: intent == VoiceIntent.transaction ? null : _extractName(n),
    amountBps: amount,
    period: _parsePeriod(n),
    type: _parseType(n),
  );
}

class VoiceResult {
  final VoiceCommand command;
  final VoiceDraft? draft;
  const VoiceResult(this.command, this.draft);
}
