import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import '../../core/utils/decimal_utils.dart';
import '../models/category.dart';
import '../models/merchant_rule.dart';
import '../models/pending_capture.dart';
import '../models/transaction.dart';
import '../repositories/category_repo.dart';
import '../repositories/merchant_rule_repo.dart';
import '../repositories/pending_capture_repo.dart';
import '../repositories/transaction_repo.dart';
import '../seed/default_merchant_rules.dart';
import '../../features/transaction/providers/transaction_provider.dart';
import 'merchant_categorizer.dart';
import 'capture_sources.dart';

class WalletParsed {
  final int? amountBps;
  final String? merchant;
  final String? last4;
  final String currency;
  final double confidence;
  const WalletParsed(
    this.amountBps,
    this.merchant,
    this.last4,
    this.currency,
    this.confidence,
  );
}

class NotificationCaptureService {
  static const MethodChannel _channel = MethodChannel('noova/wallet_capture');

  final PendingCaptureRepository _pending;
  final MerchantRuleRepository _rules;
  final CategoryRepository _cats;
  final TransactionRepository _txns;
  final TransactionService _txnService;
  final MerchantCategorizer _categorizer;

  NotificationCaptureService(
    this._pending,
    this._rules,
    this._cats,
    this._txns,
    this._txnService,
    this._categorizer,
  );

  Future<bool> isPermissionGranted() async {
    try {
      return await _channel.invokeMethod<bool>('isPermissionGranted') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openSettings() async {
    try {
      await _channel.invokeMethod('openSettings');
    } catch (_) {}
  }

  /// Detects income vs expense from a notification body. LATAM banks/wallets
  /// notify both ("Recibiste/Abono/Te transfirió…" vs "Pagaste/Compra…").
  /// Defaults to expense when unsure.
  static TransactionType parseType(String title, String text) {
    final s = '$title\n$text'.toLowerCase();
    final income = RegExp(
      r'(recibiste|recib[ií][oó]|recibidos?|recibidas?|abonos?|abonad[oa]|'
      r'ingreso|dep[oó]sitos?|pago\s+recibido|cobro\s+recibido|entrada\s+de|'
      r'te\s+(transfiri[oó]|envi[oó]|deposit[oó])|'
      r'recebid[oa]s?|recebi|recebeu)',
      caseSensitive: false,
    ).hasMatch(s);
    if (income) return TransactionType.income;
    return TransactionType.expense;
  }

  /// Pushes the watch-list (catalog + user custom sources) to the native
  /// listener so it captures notifications from the configured apps.
  Future<void> syncSources([List<String>? packages]) async {
    try {
      var list = packages;
      if (list == null) {
        final custom = await getCustomSources();
        list = <String>{
          ...defaultCapturePackages,
          ...custom.map((e) => e['package'] ?? '').where((p) => p.isNotEmpty),
        }.toList();
      }
      await _channel.invokeMethod('setSourcePackages', {'packages': list});
    } catch (_) {}
  }

  /// Opens a native "learn" window (seconds) during which notifications from
  /// ANY app are captured, so the user can teach a source not in the catalog.
  Future<void> startLearning([int seconds = 60]) async {
    try {
      await _channel.invokeMethod('startLearn', {'seconds': seconds});
    } catch (_) {}
  }

  Future<void> stopLearning() async {
    try {
      await _channel.invokeMethod('stopLearn');
    } catch (_) {}
  }

  /// User-defined sources (package + friendly label), persisted natively.
  Future<List<Map<String, String>>> getCustomSources() async {
    try {
      final raw = await _channel.invokeMethod<String>('getCustomSources');
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map(
            (e) => {
              'package': (e['package'] ?? '').toString(),
              'label': (e['label'] ?? '').toString(),
            },
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setCustomSources(List<Map<String, String>> sources) async {
    try {
      await _channel.invokeMethod('setCustomSources', {'sources': sources});
    } catch (_) {}
  }

  Future<void> addCustomSource(String package, String label) async {
    if (package.isEmpty) return;
    final cur = await getCustomSources();
    cur.removeWhere((e) => e['package'] == package);
    cur.add({
      'package': package,
      'label': label.trim().isEmpty ? package : label.trim(),
    });
    await setCustomSources(cur);
    await syncSources();
  }

  Future<void> removeCustomSource(String package) async {
    final cur = await getCustomSources();
    cur.removeWhere((e) => e['package'] == package);
    await setCustomSources(cur);
    await syncSources();
  }

  /// Parse a Google Wallet notification into structured fields.
  static WalletParsed parseWalletNotification(String title, String text) {
    final all = '$title\n$text';
    final amountBps = _parseMoneyBps(all);
    final merchant = _parseMerchant(title, text);
    String? last4;
    final l = RegExp(
      r'(?:••|\.\.|ending in|terminad[ao] en)\s*(\d{4})',
      caseSensitive: false,
    ).firstMatch(all);
    if (l != null) last4 = l.group(1);
    final up = all.toUpperCase();
    final currency = (up.contains('PAB') || all.contains('B/.'))
        ? 'PAB'
        : all.contains('R\$')
        ? 'BRL'
        : all.contains('S/')
        ? 'PEN'
        : 'USD';
    var conf = 0.0;
    if (amountBps != null) conf += 0.6;
    if (merchant != null && merchant.isNotEmpty) conf += 0.3;
    if (last4 != null) conf += 0.1;
    return WalletParsed(amountBps, merchant, last4, currency, conf);
  }

  /// Extracts the merchant name from a Wallet notification across common
  /// formats: "… at Starbucks", "… en Starbucks", "… to Starbucks",
  /// "… para Starbucks", and "Starbucks · ••1234". Strips trailing card/amount
  /// noise so the capture arrives pre-filled with the store name (spec 043).
  static String? _parseMerchant(String title, String text) {
    // Work on the richest line; Wallet usually puts the merchant in EXTRA_TEXT.
    final sources = <String>[text, title];
    for (final raw in sources) {
      var s = raw.replaceAll('\n', ' ').trim();
      if (s.isEmpty) continue;
      // Cut off card tail ("· ••1234", "with Visa ••4321", "Tarjeta ••1234").
      s = s.split('·').first.trim();
      s = s.replaceAll(
        RegExp(
          r'\s+(?:with|con)\s+(?:visa|mastercard|amex|tarjeta|card|d[ée]bito|cr[ée]dito).*$',
          caseSensitive: false,
        ),
        '',
      );
      s = s.replaceAll(RegExp(r'\s*[•.]{2,}\s*\d{4}.*$'), '').trim();
      // A line that is only a card label ("Visa •• 1234") is not a merchant.
      if (RegExp(
        r'^(?:visa|mastercard|amex|tarjeta|card|d[ée]bito|cr[ée]dito)\b',
        caseSensitive: false,
      ).hasMatch(s)) {
        continue;
      }

      // "… at|en|to|para <merchant>"
      final m = RegExp(
        r'\b(?:at|en|to|para)\s+(.+)$',
        caseSensitive: false,
      ).firstMatch(s);
      String? cand = m?.group(1)?.trim();
      // Fallback: a line that is just the merchant (no amount/verb), e.g. the
      // notification title when it is the store name.
      if ((cand == null || cand.isEmpty) &&
          !RegExp(r'\d').hasMatch(s) &&
          !RegExp(
            r'\b(?:paid|pago|payment|aprobad|approved|compra|purchase|realizad)\b',
            caseSensitive: false,
          ).hasMatch(s)) {
        cand = s;
      }
      if (cand == null) continue;
      cand = cand
          .replaceAll(RegExp(r'[.,;:]+$'), '')
          .replaceAll(RegExp(r'\s{2,}'), ' ')
          .trim();
      if (cand.isNotEmpty && cand.length <= 60) return cand;
    }
    return null;
  }

  static int? _parseMoneyBps(String s) {
    final m = RegExp(r'(?:US\$|USD|PAB|B/\.|R\$|S/|\$)\s?([0-9][0-9.,]*)')
        .firstMatch(s);
    if (m == null) return null;
    var raw = m.group(1) ?? '';
    raw = raw.replaceAll(' ', '');
    final lastDot = raw.lastIndexOf('.');
    final lastComma = raw.lastIndexOf(',');
    String normalized;
    if (lastDot >= 0 && lastComma >= 0) {
      // The right-most separator is the decimal separator.
      if (lastComma > lastDot) {
        normalized = raw.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = raw.replaceAll(',', '');
      }
    } else if (lastComma >= 0) {
      final digitsAfter = raw.length - lastComma - 1;
      normalized = digitsAfter == 3
          ? raw.replaceAll(',', '')
          : raw.replaceAll(',', '.');
    } else {
      normalized = raw;
    }
    final d = DecimalUtils.tryParse(normalized);
    if (d == null) return null;
    return DecimalUtils.toBps(d);
  }

  static String walletDedupeHash({
    required String packageName,
    String? merchant,
    int? amountBps,
    String? cardLast4,
    required DateTime capturedAt,
  }) {
    final minute = DateTime(
      capturedAt.year,
      capturedAt.month,
      capturedAt.day,
      capturedAt.hour,
      capturedAt.minute,
    );
    final key =
        '$packageName|${normalizeMerchant(merchant ?? '')}|${amountBps ?? 0}'
        '|${minute.toIso8601String()}|${cardLast4 ?? ''}';
    return sha256.convert(utf8.encode(key)).toString();
  }

  /// Stable content hash used as the transaction's `importHash` and for
  /// cross-drain dedup. It EXCLUDES the notification timestamp/minute AND the
  /// card last4, because Google Wallet re-posts the same payment with a new
  /// postTime and sometimes omits the card line — a key that changed would make
  /// the already-approved capture reappear (spec 043).
  static String walletContentHash({
    required String packageName,
    String? merchant,
    int? amountBps,
    String? cardLast4,
  }) {
    final key =
        '$packageName|${normalizeMerchant(merchant ?? '')}|${amountBps ?? 0}';
    return sha256.convert(utf8.encode(key)).toString();
  }

  Future<void> _seedRulesIfEmpty() async {
    if (await _rules.count() > 0) return;
    final cats = await _cats.getAll();
    final byName = <String, int>{};
    for (final Category c in cats) {
      byName.putIfAbsent(c.name.toLowerCase(), () => c.id);
    }
    for (final e in kDefaultMerchantRules) {
      final catName = (e['category'] as String).toLowerCase();
      final id = byName[catName];
      if (id == null) continue;
      await _rules.insert(
        MerchantRule(
          pattern: e['pattern'] as String,
          categoryId: id,
          priority: e['priority'] as int,
        ),
      );
    }
  }

  /// True if an approved transaction with [contentHash] exists within
  /// [windowMin] minutes of [when] (i.e. the same payment being re-posted),
  /// NOT merely at any time. A genuinely new payment with the same
  /// merchant+amount on a later occasion must still be recorded (spec 045).
  Future<bool> _approvedWithin(
    String contentHash,
    DateTime when, {
    int windowMin = 30,
  }) async {
    for (final t in await _txns.getAll()) {
      if (t.importHash != contentHash) continue;
      if (t.date.difference(when).inMinutes.abs() <= windowMin) return true;
    }
    return false;
  }

  Future<int> drain() async {
    await syncSources();
    List<dynamic> events;
    try {
      events = await _channel.invokeListMethod<dynamic>('drainQueue') ?? [];
    } catch (_) {
      return 0;
    }
    if (events.isEmpty) return 0;
    await _seedRulesIfEmpty();
    // Dedup is TIME-BOUNDED (spec 045): a re-post of the same payment arrives
    // within seconds/minutes, so we only skip an approved/pending capture when
    // its content matches AND it is close in time. This keeps suppressing
    // re-posts while still capturing a genuinely new payment that happens to
    // share merchant+amount with an older one (otherwise it never appears).
    const windowMin = 30;
    final approvedLatest = <String, DateTime>{};
    for (final t in await _txns.getAll()) {
      final h = t.importHash;
      if (h == null || h.isEmpty) continue;
      final when = t.date;
      final prev = approvedLatest[h];
      if (prev == null || when.isAfter(prev)) approvedLatest[h] = when;
    }
    final existing = await _pending.getAll();
    var added = 0;
    for (final raw in events) {
      if (raw is! Map) continue;
      final title = (raw['title'] ?? '').toString();
      final text = (raw['text'] ?? '').toString();
      final ts = raw['timestamp'];
      final at = ts is int
          ? DateTime.fromMillisecondsSinceEpoch(ts)
          : DateTime.now();
      final pkg = (raw['package'] ?? 'com.google.android.apps.walletnfcrel')
          .toString();
      final parsed = parseWalletNotification(title, text);
      final contentHash = walletContentHash(
        packageName: pkg,
        merchant: parsed.merchant,
        amountBps: parsed.amountBps,
        cardLast4: parsed.last4,
      );
      // Already approved recently (same content within the window) → skip.
      final ap = approvedLatest[contentHash];
      if (ap != null && ap.difference(at).inMinutes.abs() <= windowMin) {
        continue;
      }
      // Same content still pending, or an amount+card match, close in time.
      final dup = existing.any((p) {
        final d = p.capturedAt.difference(at).inMinutes.abs();
        final sameHash = p.dedupeHash == contentHash && d <= windowMin;
        final sameAmtCard =
            p.amountBps != null &&
            p.amountBps == parsed.amountBps &&
            p.cardLast4 == parsed.last4 &&
            d <= windowMin;
        return sameHash || sameAmtCard;
      });
      if (dup) continue;
      final cat = await _categorizer.categorize(parsed.merchant);
      final pending = PendingCapture(
        packageName: pkg,
        rawTitle: title,
        rawText: text,
        merchant: parsed.merchant,
        amountBps: parsed.amountBps,
        currency: parsed.currency,
        cardLast4: parsed.last4,
        confidence: parsed.confidence,
        dedupeHash: contentHash,
        suggestedCategoryId: cat.categoryId,
        matchedRuleId: cat.ruleId,
        note: parsed.amountBps == null || parsed.merchant == null
            ? 'Revisar: datos incompletos'
            : null,
      )..capturedAt = at;
      await _pending.insert(pending);
      existing.add(pending);
      added++;
    }
    return added;
  }

  Future<bool> approve(
    PendingCapture c, {
    required int amountBps,
    required int categoryId,
    String? description,
    DateTime? date,
  }) async {
    if (amountBps <= 0) return false;
    // Stable content hash (independent of the notification timestamp) so the
    // transaction is recognised on any future re-post of the same payment.
    final contentHash = walletContentHash(
      packageName: c.packageName.isEmpty
          ? 'com.google.android.apps.walletnfcrel'
          : c.packageName,
      merchant: c.merchant,
      amountBps: c.amountBps,
      cardLast4: c.cardLast4,
    );
    // Only treat it as a duplicate if an approved transaction with the SAME
    // content exists CLOSE in time (re-post / double-tap). A legitimate new
    // payment with the same merchant+amount on a later date must still be
    // recorded (spec 045).
    if (await _approvedWithin(contentHash, c.capturedAt)) {
      await _pending.delete(c.id);
      return false;
    }
    await _txnService.insert(
      date: date ?? c.capturedAt,
      amount: DecimalUtils.fromBps(amountBps),
      type: parseType(c.rawTitle, c.rawText),
      categoryId: categoryId,
      description: (description == null || description.trim().isEmpty)
          ? (c.merchant ?? sourceLabelFor(c.packageName))
          : description.trim(),
      importHash: contentHash,
    );
    // Learn a merchant → category rule when the user assigns the category
    // manually (spec 044), so future captures of that merchant auto-categorize.
    final manual =
        c.suggestedCategoryId == null || c.suggestedCategoryId != categoryId;
    if (manual) {
      await _learnMerchantRule(c.merchant, categoryId);
    }
    await _pending.delete(c.id);
    return true;
  }

  /// Upserts a merchant rule (pattern = merchant) for the chosen [categoryId].
  Future<void> _learnMerchantRule(String? merchant, int categoryId) async {
    final m = (merchant ?? '').trim();
    final norm = normalizeMerchant(m);
    if (norm.isEmpty) return;
    try {
      final rules = await _rules.getAll();
      for (final r in rules) {
        if (normalizeMerchant(r.pattern) == norm) {
          if (r.categoryId != categoryId) {
            r.categoryId = categoryId;
            await _rules.update(r);
          }
          return;
        }
      }
      await _rules.insert(
        MerchantRule(pattern: m, categoryId: categoryId, priority: 10),
      );
    } catch (_) {}
  }

  Future<void> discard(PendingCapture c) async {
    // Keep the row as a tombstone (status=discarded) instead of deleting it, so
    // the drain() dedup still recognises a re-posted notification and does not
    // re-add a discarded capture.
    c.status = CaptureStatus.discarded;
    await _pending.update(c);
  }
}
