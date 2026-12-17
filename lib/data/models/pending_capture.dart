import 'package:isar_community/isar.dart';

part 'pending_capture.g.dart';

enum CaptureSource { walletNotification }

enum CaptureStatus { pending, approved, discarded }

/// A captured expense awaiting user approval (Google Wallet notification).
@collection
class PendingCapture {
  Id id = Isar.autoIncrement;
  @Enumerated(EnumType.name)
  CaptureSource source = CaptureSource.walletNotification;
  String packageName = '';
  String rawTitle = '';
  String rawText = '';
  String? merchant;
  int? amountBps;
  String currency = 'USD';
  String? cardLast4;
  DateTime capturedAt = DateTime.now();
  double confidence = 0;
  @Enumerated(EnumType.name)
  CaptureStatus status = CaptureStatus.pending;
  @Index(unique: true)
  String dedupeHash = '';
  int? suggestedCategoryId;
  int? matchedRuleId;
  String? note;

  PendingCapture({
    this.source = CaptureSource.walletNotification,
    this.packageName = '',
    this.rawTitle = '',
    this.rawText = '',
    this.merchant,
    this.amountBps,
    this.currency = 'USD',
    this.cardLast4,
    this.confidence = 0,
    this.status = CaptureStatus.pending,
    this.dedupeHash = '',
    this.suggestedCategoryId,
    this.matchedRuleId,
    this.note,
  });
}
