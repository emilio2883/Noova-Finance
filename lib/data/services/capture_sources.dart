/// Catalog of known payment/wallet/bank apps (LATAM-first). This is only a SEED
/// for friendly labels and the default capture scope — the engine is generic
/// and the design intends users to add their own sources ("aprender fuente").
///
/// Package names verified against Google Play listings (2026-12).
class CaptureSourceInfo {
  final String packageName;
  final String label;
  final String country; // ISO-2 or 'LATAM'/'GLOBAL'
  const CaptureSourceInfo(this.packageName, this.label, this.country);
}

const List<CaptureSourceInfo> kCaptureSources = [
  CaptureSourceInfo(
    'com.google.android.apps.walletnfcrel',
    'Google Wallet',
    'GLOBAL',
  ),
  CaptureSourceInfo('com.yappy', 'Yappy', 'PA'),
  CaptureSourceInfo('com.bgeneral', 'Banco General', 'PA'),
  CaptureSourceInfo('com.nequi.MobileApp', 'Nequi', 'CO'),
  CaptureSourceInfo('com.davivienda.daviplataapp', 'Daviplata', 'CO'),
  CaptureSourceInfo('com.mercadopago.wallet', 'Mercado Pago', 'LATAM'),
  CaptureSourceInfo('ar.com.bancar.uala', 'Ualá', 'AR'),
];

/// Default set of package names the notification listener should watch.
List<String> get defaultCapturePackages =>
    kCaptureSources.map((e) => e.packageName).toList();

/// Friendly label for a captured notification's source package. Falls back to a
/// prettified tail of the package name so unknown apps still read sensibly.
String sourceLabelFor(String packageName) {
  for (final s in kCaptureSources) {
    if (s.packageName == packageName) return s.label;
  }
  if (packageName.isEmpty) return 'Notificación';
  final seg = packageName.split('.').where((e) => e.isNotEmpty).toList();
  if (seg.length >= 2) return '${seg[seg.length - 2]}.${seg.last}';
  return packageName;
}
