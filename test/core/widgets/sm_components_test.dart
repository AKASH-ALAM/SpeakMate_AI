import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/app/theme/app_theme.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/core/widgets/sm_progress_bar.dart';
import 'package:speakmate_ai/core/widgets/sm_selection_card.dart';
import 'package:speakmate_ai/core/widgets/sm_status_chip.dart';

void main() {
  testWidgets(
    'SmPrimaryButton and SmSecondaryButton meet 48dp height and handle loading state',
    (WidgetTester tester) async {
      var primaryTaps = 0;
      var secondaryTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  SmPrimaryButton(
                    label: 'Continue',
                    icon: Icons.arrow_forward,
                    onPressed: () => primaryTaps++,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SmSecondaryButton(
                    label: 'Back',
                    onPressed: () => secondaryTaps++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final primarySize = tester.getSize(find.byType(SmPrimaryButton));
      final secondarySize = tester.getSize(find.byType(SmSecondaryButton));
      expect(
        primarySize.height,
        greaterThanOrEqualTo(AppSpacing.minTouchTarget),
      );
      expect(
        secondarySize.height,
        greaterThanOrEqualTo(AppSpacing.minTouchTarget),
      );

      await tester.tap(find.text('Continue'));
      await tester.tap(find.text('Back'));
      expect(primaryTaps, 1);
      expect(secondaryTaps, 1);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SmPrimaryButton(
              label: 'Saving',
              isLoading: true,
              onPressed: () => primaryTaps++,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Saving'));
      expect(primaryTaps, 1);
    },
  );

  testWidgets(
    'SmSelectionCard exposes selected semantics and distinct check/radio icons',
    (WidgetTester tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        var selected = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: SmSelectionCard(
                    title: 'Everyday Conversation',
                    subtitle: 'দৈনন্দিন ইংরেজি কথোপকথন ও আত্মবিশ্বাস বাড়ানো।',
                    badgeText: 'Recommended',
                    leadingIcon: Icons.chat_bubble_outline,
                    isSelected: selected,
                    onTap: () => setState(() => selected = !selected),
                  ),
                );
              },
            ),
          ),
        );

        expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsNothing);

        final semanticsFinder = find.descendant(
          of: find.byType(SmSelectionCard),
          matching: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.button == true,
          ),
        );
        expect(
          tester.widget<Semantics>(semanticsFinder).properties.selected,
          isFalse,
        );

        await tester.tap(find.byType(SmSelectionCard));
        await tester.pump();

        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
        expect(
          tester.widget<Semantics>(semanticsFinder).properties.selected,
          isTrue,
        );
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'SmLabeledProgressBar clamps progress values and renders labels',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Column(
              children: [
                SmLabeledProgressBar(
                  label: 'Low clamp',
                  progress: -0.5,
                  trailingLabel: '0%',
                ),
                SmLabeledProgressBar(
                  label: 'High clamp',
                  progress: 1.8,
                  trailingLabel: '100%',
                ),
                SmLabeledProgressBar(
                  label: 'Week 1 Progress',
                  progress: 0.5,
                  trailingLabel: '3 / 7 days',
                ),
              ],
            ),
          ),
        ),
      );

      final indicators = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .toList();
      expect(indicators[0].value, 0.0);
      expect(indicators[1].value, 1.0);
      expect(indicators[2].value, 0.5);
      expect(find.text('Week 1 Progress'), findsOneWidget);
      expect(find.text('3 / 7 days'), findsOneWidget);
    },
  );

  testWidgets(
    'SmStatusChip renders distinct icons for all variants in light and dark themes',
    (WidgetTester tester) async {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  SmStatusChip(
                    label: 'Current',
                    variant: SmStatusVariant.current,
                  ),
                  SmStatusChip(
                    label: 'Completed',
                    variant: SmStatusVariant.completed,
                  ),
                  SmStatusChip(
                    label: 'Locked',
                    variant: SmStatusVariant.locked,
                  ),
                  SmStatusChip(
                    label: 'Weekly Exam',
                    variant: SmStatusVariant.exam,
                  ),
                  SmStatusChip(
                    label: '5-Day Streak',
                    variant: SmStatusVariant.streak,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);
        expect(find.byIcon(Icons.assignment_outlined), findsOneWidget);
        expect(
          find.byIcon(Icons.local_fire_department_outlined),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets(
    'all core primitives render without overflow at 320x568 with 1.8x text scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SmLabeledProgressBar(
                    label: 'Step 2 of 4: Starting Level',
                    progress: 0.5,
                    trailingLabel: '50%',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      SmStatusChip(
                        label: 'Current Lesson',
                        variant: SmStatusVariant.current,
                      ),
                      SmStatusChip(
                        label: 'Weekly Exam',
                        variant: SmStatusVariant.exam,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SmSelectionCard(
                    title: 'A1 Beginner Starter Course',
                    subtitle:
                        'দৈনন্দিন সহজ ইংরেজি কথা বলা ও শোনার জন্য ২৮ দিনের গাইডেড কোর্স।',
                    badgeText: 'Recommended',
                    leadingIcon: Icons.school_outlined,
                    isSelected: true,
                    onTap: () {},
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SmPrimaryButton(
                    label: 'Continue to Next Step',
                    icon: Icons.arrow_forward,
                    onPressed: () {},
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SmSecondaryButton(label: 'Go Back', onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    },
  );
}
