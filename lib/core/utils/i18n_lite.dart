import 'package:flutter/widgets.dart';

/// Minimal ES/EN localization for literals added outside the ARB pipeline.
/// Returns [en] when the active locale is English, otherwise [es].
String tr(BuildContext context, String es, String en) =>
    Localizations.localeOf(context).languageCode == 'en' ? en : es;
