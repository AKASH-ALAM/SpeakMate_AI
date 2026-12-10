import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/app/app.dart';

void main() {
  testWidgets('launches SpeakMate on Course tab with natural Bangla subtitle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SpeakMateApp()));

    expect(find.text('SpeakMate'), findsOneWidget);
    expect(find.text('Structured English Course'), findsOneWidget);
    expect(
      find.text(
        'ধাপে ধাপে ইংরেজি শেখার কোর্স ও ২৮ দিনের A1 স্টার্টার প্ল্যান শীঘ্রই যুক্ত হবে।',
      ),
      findsOneWidget,
    );
    expect(find.text('Daily Lesson Player'), findsNothing);
  });

  testWidgets('switches across all four bottom navigation destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SpeakMateApp()));

    await tester.tap(find.text('Lesson'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Lesson Player'), findsOneWidget);
    expect(find.text('Structured English Course'), findsNothing);

    await tester.tap(find.text('AI Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('AI Speaking Tutor'), findsOneWidget);
    expect(find.text('Daily Lesson Player'), findsNothing);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Progress & Assessments'), findsOneWidget);
    expect(find.text('AI Speaking Tutor'), findsNothing);

    await tester.tap(find.text('Course'));
    await tester.pumpAndSettle();
    expect(find.text('Structured English Course'), findsOneWidget);
  });

  testWidgets(
    'renders all four tabs without overflow at 320x568 with 1.8x text scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const ProviderScope(child: SpeakMateApp()));
      expect(tester.takeException(), isNull);

      for (final label in const ['Lesson', 'AI Tutor', 'Progress', 'Course']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
}
