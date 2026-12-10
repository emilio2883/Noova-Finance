import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';

class ParsedReceipt {
  final int? amountBps;
  final DateTime? date;
  final String? merchant;
  final String rawText;
  const ParsedReceipt({this.amountBps, this.date, this.merchant, required this.rawText});

  bool get hasAmount => (amountBps ?? 0) > 0;
}

/// Parses OCR text from a receipt/invoice. Pure, offline and deterministic.
/// Amount selection prefers a line containing TOTAL and, otherwise, the
/// largest monetary value (receipts usually show subtotal/tax/total).
class ReceiptParser {
  const ReceiptParser._();

  static final RegExp _dateDmy = RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})\b');
  static final RegExp _dateIso = RegExp(r'\b(\d{4})-(\d{1,2})-(\d{1,2})\b');

  static ParsedReceipt parse(String text) {
    final lines = text.split(RegExp(r'\r?\n')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    int? amount;
    // Prefer an explicit TOTAL line.
    for (final line in lines) {
      final l = line.toLowerCase();
      if (l.contains('total') && !l.contains('subtotal')) {
        final v = _extractMoney(line);
        if (v != null) {
          amount = v;
          break;
        }
      }
    }
    if (amount == null) {
      for (final line in lines) {
        final v = _extractMoney(line);
        if (v != null && (amount == null || v > amount)) amount = v;
      }
    }

    final date = _parseDate(text);

    String? merchant;
    const skip = ['total', 'subtotal', 'itbms', 'impuesto', 'tax', 'fecha', 'date',
      'factura', 'invoice', 'caja', 'cajero', 'recibo', 'gracias', 'tel', 'ruc',
      'monto', 'pago', 'visa', 'mastercard', 'efectivo'];
    for (final line in lines) {
      final l = line.toLowerCase();
      if (l.length < 2 || l.length > 80) continue;
      if (!RegExp(r'[a-zA-ZáéíóúñÁÉÍÓÚÑ]').hasMatch(line)) continue;
      if (skip.any(l.contains)) continue;
      if (_extractMoney(line) != null) continue;
      if (_dateDmy.hasMatch(line) || _dateIso.hasMatch(line)) continue;
      merchant = line.replaceAll(RegExp(r'\s+'), ' ').trim();
      break;
    }

    // A secondary hint: "Comercio: X" / "Merchant: X".
    final m = RegExp(r'(?:comercio|merchant|establecimiento)\s*[:#]?\s*([^\n]{2,60})',
            caseSensitive: false)
        .firstMatch(text);
    if (m != null && m.group(1)!.trim().isNotEmpty) merchant = m.group(1)!.trim();

    return ParsedReceipt(
      amountBps: amount,
      date: date,
      merchant: merchant,
      rawText: text,
    );
  }

  static DateTime? _parseDate(String text) {
    final iso = _dateIso.firstMatch(text);
    if (iso != null) {
      final y = int.parse(iso.group(1)!);
      final m = int.parse(iso.group(2)!);
      final d = int.parse(iso.group(3)!);
      if (_valid(y, m, d)) return DateTime(y, m, d);
    }
    final dm = _dateDmy.firstMatch(text);
    if (dm != null) {
      var a = int.parse(dm.group(1)!);
      var b = int.parse(dm.group(2)!);
      var y = int.parse(dm.group(3)!);
      if (y < 100) y += 2000;
      // Prefer DD/MM unless impossible; Panama uses D/M/Y.
      var d = a, m = b;
      if (m > 12 && d <= 12) {
        d = b;
        m = a;
      }
      if (_valid(y, m, d)) return DateTime(y, m, d);
    }
    return null;
  }

  static bool _valid(int y, int m, int d) =>
      y >= 2000 && y <= 2200 && m >= 1 && m <= 12 && d >= 1 && d <= 31;

  static int? _extractMoney(String line) {
    // Currency-marked values first, then any decimal value on the line.
    final marked = RegExp(r'(?:US\$|USD|PAB|\$)\s*([0-9][0-9.,]*)',
            caseSensitive: false)
        .allMatches(line);
    final candidates = <String>[];
    for (final m in marked) {
      candidates.add(m.group(1)!);
    }
    if (candidates.isEmpty) {
      final plain = RegExp(r'\b([0-9]{1,3}(?:[.,][0-9]{3})*(?:[.,][0-9]{2}))\b').allMatches(line);
      for (final m in plain) {
        candidates.add(m.group(1)!);
      }
    }
    int? best;
    for (final raw in candidates) {
      final value = _toDecimal(raw);
      if (value == null || value <= Decimal.zero) continue;
      final bps = DecimalUtils.toBps(value);
      if (best == null || bps > best) best = bps;
    }
    return best;
  }

  static Decimal? _toDecimal(String raw) {
    var s = raw.replaceAll(RegExp(r'[^0-9.,]'), '');
    if (s.isEmpty) return null;
    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    if (lastComma > lastDot) {
      // comma decimal separator
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '');
    }
    return Decimal.tryParse(s);
  }
}
