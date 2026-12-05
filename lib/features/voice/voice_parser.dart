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

int? _parseAmountBps(String n) {
  final matches = RegExp(r'\d[\d.,]*').allMatches(n);
  for (final m in matches) {
    var raw = m.group(0)!;
    if (raw.contains(',') && raw.contains('.')) {
      raw = raw.replaceAll(',', '');
    } else if (raw.contains(',')) {
      final parts = raw.split(',');
      if (parts.length == 2 && parts[1].length == 2) {
        raw = '${parts[0]}.${parts[1]}';
      } else {
        raw = raw.replaceAll(',', '');
      }
    }
    final d = DecimalUtils.tryParse(raw);
    if (d != null && d > DecimalUtils.tryParse('0')!) {
      return d.shift(4).toBigInt().toInt();
    }
  }
  return null;
}

int? _matchCategory(String n, List<Category> cats) {
  const rules = [
    (['panapass'], ['panapass']),
    (['supermercado', 'mercado', 'super'], ['supermercado']),
    (['gasolina', 'combustible'], ['gasolina', 'combustible']),
    (
      ['restaurante', 'cafe', 'comida', 'almuerzo', 'cena'],
      ['restaurante', 'cafe']
    ),
    (
      ['farmacia', 'medico', 'doctor', 'salud'],
      ['medico', 'farmacia', 'salud', 'medic']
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
      .where((w) =>
          w.isNotEmpty &&
          !stop.contains(w) &&
          !RegExp(r'^[\d.,]+$').hasMatch(w))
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
  subscription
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
      .where((w) =>
          w.isNotEmpty &&
          !_intentStop.contains(w) &&
          !RegExp(r'^[\d.,]+$').hasMatch(w))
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
