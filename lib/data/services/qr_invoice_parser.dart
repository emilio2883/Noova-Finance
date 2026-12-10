import 'dart:convert';

import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';

class QrInvoiceData {
  final String raw;
  final String? cufe;
  final int? amountBps;
  final DateTime? date;
  final String? merchant;
  final String? ruc;
  const QrInvoiceData({
    required this.raw,
    this.cufe,
    this.amountBps,
    this.date,
    this.merchant,
    this.ruc,
  });

  bool get hasCufe => (cufe ?? '').isNotEmpty;
}

/// Parses the payload embedded in a Panamanian electronic-invoice QR (DGI).
/// It accepts URLs/query strings, JSON and plain "key=value;key=value" text.
/// No network is used: the QR only identifies the document (CUFE) and, when
/// present, provides amount/issuer/date hints.
class QrInvoiceParser {
  const QrInvoiceParser._();

  static QrInvoiceData parse(String raw) {
    final text = Uri.decodeFull(raw).trim();

    Map<String, String> data = {};
    if (text.startsWith('{')) {
      try {
        final json = jsonDecode(text);
        if (json is Map) {
          data = json.map((k, v) => MapEntry(k.toString().toLowerCase(), v.toString()));
        }
      } catch (_) {}
    }
    // URL query parameters + key/value text.
    final uri = Uri.tryParse(text);
    if (uri != null) {
      for (final e in uri.queryParameters.entries) {
        data[e.key.toLowerCase()] = e.value;
      }
    }
    for (final m in RegExp(r'([a-zA-Z][a-zA-Z0-9_]*)\s*[=:]\s*([^&;\n]+)').allMatches(text)) {
      data.putIfAbsent(m.group(1)!.toLowerCase(), () => m.group(2)!.trim());
    }

    String? pick(List<String> keys) {
      for (final k in keys) {
        final v = data[k];
        if (v != null && v.trim().isNotEmpty) return v.trim();
      }
      return null;
    }

    String? cufe = pick(['cufe', 'chfe', 'codigoqr', 'codigo_qr', 'hash', 'uuid']);
    if (cufe == null) {
      final hex = RegExp(r'\b([a-fA-F0-9]{32,64})\b').firstMatch(text);
      cufe = hex?.group(1);
    }

    int? amount;
    final amountRaw = pick(['total', 'monto', 'importe', 'valor', 'amount', 'totalpagar']);
    if (amountRaw != null) amount = _money(amountRaw);

    DateTime? date;
    final dateRaw = pick(['fecha', 'fechaemision', 'date', 'fecha_emision']);
    if (dateRaw != null) date = _date(dateRaw);
    if (date == null) {
      final d = RegExp(r'\b(\d{4})-(\d{1,2})-(\d{1,2})\b').firstMatch(text) ??
          RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})\b').firstMatch(text);
      if (d != null) date = _date(d.group(0)!);
    }

    final merchant = pick(['nombre', 'razonsocial', 'razon_social', 'emisor', 'comercio', 'merchant']);
    final ruc = pick(['ruc', 'documento', 'rucEmisor'.toLowerCase()]);

    return QrInvoiceData(
      raw: raw,
      cufe: cufe,
      amountBps: amount,
      date: date,
      merchant: merchant,
      ruc: ruc,
    );
  }

  static int? _money(String raw) {
    var s = raw.replaceAll(RegExp(r'[^0-9.,]'), '');
    if (s.isEmpty) return null;
    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    if (lastComma > lastDot) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '');
    }
    final d = Decimal.tryParse(s);
    if (d == null || d <= Decimal.zero) return null;
    return DecimalUtils.toBps(d);
  }

  static DateTime? _date(String raw) {
    final iso = RegExp(r'(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(raw);
    if (iso != null) {
      return DateTime(int.parse(iso.group(1)!), int.parse(iso.group(2)!),
          int.parse(iso.group(3)!));
    }
    final dm = RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})').firstMatch(raw);
    if (dm != null) {
      var y = int.parse(dm.group(3)!);
      if (y < 100) y += 2000;
      var a = int.parse(dm.group(1)!);
      var b = int.parse(dm.group(2)!);
      var d = a, m = b;
      if (m > 12 && d <= 12) {
        d = b;
        m = a;
      }
      if (m >= 1 && m <= 12 && d >= 1 && d <= 31) return DateTime(y, m, d);
    }
    return null;
  }
}
