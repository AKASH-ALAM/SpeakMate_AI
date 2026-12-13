import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speakmate_ai/app/router/app_shell.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/features/ai_tutor/presentation/ai_tutor_placeholder_screen.dart';
import 'package:speakmate_ai/features/learning_path/presentation/course_path_screen.dart';
import 'package:speakmate_ai/features/lessons/presentation/daily_lesson_placeholder_screen.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';
import 'package:speakmate_ai/features/onboarding/presentation/onboarding_screen.dart';
import 'package:speakmate_ai/features/progress/presentation/progress_placeholder_screen.dart';

abstract final class AppRoutes {
  static const String loading = '/loading';
  static const String onboarding = '/onboarding';
  static const String course = '/course';
  static const String lesson = '/lesson';
  static const String tutor = '/tutor';
  static const String progress = '/progress';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class AppStartupScreen extends ConsumerWidget {
  const AppStartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsState = ref.watch(learnerPreferencesProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: prefsState.hasError && !prefsState.hasValue
                  ? Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                Icons.error_outline,
                                size: 36,
                                color: colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Semantics(
                              header: true,
                              child: Text(
                                'Could not load your study preferences.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Please try again to continue to SpeakMate.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            SmPrimaryButton(
                              label: 'Try Again',
                              icon: Icons.refresh,
                              onPressed: () =>
                                  ref.invalidate(learnerPreferencesProvider),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          label: 'Loading SpeakMate',
                          child: const CircularProgressIndicator(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Preparing SpeakMate...',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<AsyncValue<LearnerPreferences>>(
    learnerPreferencesProvider,
    (_, _) => refreshNotifier.notify(),
  );

  final router = GoRouter(
    initialLocation: AppRoutes.course,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final prefsState = ref.read(learnerPreferencesProvider);
      final location = state.matchedLocation;

      if ((prefsState.isLoading || prefsState.hasError) &&
          !prefsState.hasValue) {
        return location == AppRoutes.loading ? null : AppRoutes.loading;
      }

      final prefs = prefsState.asData?.value ?? LearnerPreferences.defaults;
      if (!prefs.onboardingCompleted) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (location == AppRoutes.loading ||
          location == AppRoutes.onboarding ||
          location == '/') {
        return AppRoutes.course;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.course),
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const AppStartupScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.course,
                builder: (context, state) => const CoursePathScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.lesson,
                builder: (context, state) =>
                    const DailyLessonPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.tutor,
                builder: (context, state) => const AiTutorPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressPlaceholderScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
