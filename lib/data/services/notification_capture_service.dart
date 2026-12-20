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

  /// Parse a Google Wallet notification into structured fields.
  static WalletParsed parseWalletNotification(String title, String text) {
    final all = '$title\n$text';
    final amountBps = _parseMoneyBps(all);
    String? merchant;
    final m = RegExp(
      r'(?:at|en)\s+([^·\n]+?)(?:\s+with\b|\s*[·\n]|$)',
      caseSensitive: false,
    ).firstMatch(all);
    if (m != null) merchant = m.group(1)?.trim();
    String? last4;
    final l = RegExp(
      r'(?:••|\.\.|ending in|terminad[ao] en)\s*(\d{4})',
      caseSensitive: false,
    ).firstMatch(all);
    if (l != null) last4 = l.group(1);
    final currency = all.toUpperCase().contains('PAB') ? 'PAB' : 'USD';
    var conf = 0.0;
    if (amountBps != null) conf += 0.6;
    if (merchant != null && merchant.isNotEmpty) conf += 0.3;
    if (last4 != null) conf += 0.1;
    return WalletParsed(amountBps, merchant, last4, currency, conf);
  }

  static int? _parseMoneyBps(String s) {
    final m = RegExp(r'(?:US\$|PAB|USD|\$)\s?([0-9][0-9.,]*)').firstMatch(s);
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

  /// Pulls pending events from the native queue, parses and stores new captures.
  Future<int> drain() async {
    List<dynamic> events;
    try {
      events = await _channel.invokeListMethod<dynamic>('drainQueue') ?? [];
    } catch (_) {
      return 0;
    }
    if (events.isEmpty) return 0;
    await _seedRulesIfEmpty();
    var added = 0;
    for (final raw in events) {
      if (raw is! Map) continue;
      final title = (raw['title'] ?? '').toString();
      final text = (raw['text'] ?? '').toString();
      final ts = raw['timestamp'];
      final at = ts is int
          ? DateTime.fromMillisecondsSinceEpoch(ts)
          : DateTime.now();
      final parsed = parseWalletNotification(title, text);
      final hash = walletDedupeHash(
        packageName: 'com.google.android.apps.walletnfcrel',
        merchant: parsed.merchant,
        amountBps: parsed.amountBps,
        cardLast4: parsed.last4,
        capturedAt: at,
      );
      // Skip notifications already turned into a transaction (approved). The
      // capture row is deleted on approve, so without this check a re-posted /
      // re-drained notification would be re-imported as pending.
      if (await _txns.existsByImportHash(hash)) continue;
      final all = await _pending.getAll();
      final dup = all.any(
        (p) =>
            p.dedupeHash == hash ||
            (p.amountBps == parsed.amountBps &&
                p.merchant == parsed.merchant &&
                p.cardLast4 == parsed.last4 &&
                p.capturedAt.difference(at).inSeconds.abs() <= 90),
      );
      if (dup) continue;
      final cat = await _categorizer.categorize(parsed.merchant);
      final pending = PendingCapture(
        packageName: 'com.google.android.apps.walletnfcrel',
        rawTitle: title,
        rawText: text,
        merchant: parsed.merchant,
        amountBps: parsed.amountBps,
        currency: parsed.currency,
        cardLast4: parsed.last4,
        confidence: parsed.confidence,
        dedupeHash: hash,
        suggestedCategoryId: cat.categoryId,
        matchedRuleId: cat.ruleId,
        note: parsed.amountBps == null || parsed.merchant == null
            ? 'Revisar: datos incompletos'
            : null,
      )..capturedAt = at;
      await _pending.insert(pending);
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
    if (await _txns.existsByImportHash(c.dedupeHash)) {
      await _pending.delete(c.id);
      return false;
    }
    await _txnService.insert(
      date: date ?? c.capturedAt,
      amount: DecimalUtils.fromBps(amountBps),
      type: TransactionType.expense,
      categoryId: categoryId,
      description: (description == null || description.trim().isEmpty)
          ? (c.merchant ?? 'Compra Google Wallet')
          : description.trim(),
      importHash: c.dedupeHash,
    );
    await _pending.delete(c.id);
    return true;
  }

  Future<void> discard(PendingCapture c) async {
    // Keep the row as a tombstone (status=discarded) instead of deleting it, so
    // the drain() dedup still recognises a re-posted notification and does not
    // re-add a discarded capture.
    c.status = CaptureStatus.discarded;
    await _pending.update(c);
  }
}
