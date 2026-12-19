import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/features/onboarding/onboarding_screen.dart';
import 'package:noova_finance/shared/widgets/noova_fab.dart';
import 'package:noova_finance/shared/widgets/period_selector.dart';

import '../../support/l10n.dart';

// Regression tests for the three cosmetic UX issues found by the QA agent
// (persona "grace", 200% font). Each guards the specific fix so it cannot
// silently regress.

Widget _app(Widget child, {double textScale = 1.0}) {
  return ProviderScope(
    child: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: wrapL10n(child, theme: NoovaTheme.lightTheme),
    ),
  );
}

Future<void> _frames(WidgetTester t, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

void main() {
  group('PeriodSelector labels at 200% font', () {
    testWidgets('segment labels stay on a single line (no mid-word wrap)', (
      t,
    ) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 1.0;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
      });

      await t.pumpWidget(
        _app(
          Scaffold(
            body: PeriodSelector(
              view: PeriodView.quincena,
              anchor: DateTime(2026, 12, 19),
              onViewChanged: (_) {},
              onShift: (_) {},
            ),
          ),
          textScale: 2.0,
        ),
      );
      await _frames(t);

      // Every segment label must be a single-line Text inside a FittedBox,
      // so long labels shrink instead of wrapping ("Fortnig / ht").
      final segmentTexts = t
          .widgetList<Text>(
            find.descendant(
              of: find.byType(SegmentedButton<PeriodView>),
              matching: find.byType(Text),
            ),
          )
          .toList();
      expect(segmentTexts, isNotEmpty);
      for (final text in segmentTexts) {
        expect(
          text.maxLines,
          1,
          reason: 'segment label "${text.data}" must be single-line',
        );
      }
      // And each is wrapped in a FittedBox (scaleDown).
      expect(
        find.descendant(
          of: find.byType(SegmentedButton<PeriodView>),
          matching: find.byType(FittedBox),
        ),
        findsWidgets,
      );
    });
  });

  group('Onboarding feature cards ellipsize long copy', () {
    testWidgets('feature description Text has maxLines + ellipsis', (t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 1.0;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
      });

      await t.pumpWidget(_app(const OnboardingScreen(), textScale: 2.0));
      await _frames(t);

      // Navigate to the features carousel (page 1) via the "Get started" CTA.
      final startBtn = find.byType(FilledButton);
      expect(startBtn, findsWidgets);
      await t.tap(startBtn.first);
      await _frames(t, 20);

      // The feature descriptions (e.g. "Track recurring charges…") must be
      // clamped with an ellipsis rather than truncated mid-sentence.
      final clamped = t
          .widgetList<Text>(find.byType(Text))
          .where((w) => w.overflow == TextOverflow.ellipsis)
          .toList();
      expect(
        clamped,
        isNotEmpty,
        reason: 'onboarding feature copy must use TextOverflow.ellipsis',
      );
      for (final w in clamped) {
        expect(w.maxLines, isNotNull);
      }
    });
  });

  group('NoovaFab visibility toggle', () {
    testWidgets('visible:false renders no floating button', (t) async {
      await t.pumpWidget(
        _app(
          Scaffold(
            body: const SizedBox.expand(),
            floatingActionButton: NoovaFab(onTap: () {}, visible: false),
          ),
        ),
      );
      await _frames(t);

      // The overlay entry exists but renders SizedBox.shrink(), so no
      // tappable "Add transaction" semantics node is present.
      expect(find.bySemanticsLabel('Add transaction'), findsNothing);
    });
  });
}
