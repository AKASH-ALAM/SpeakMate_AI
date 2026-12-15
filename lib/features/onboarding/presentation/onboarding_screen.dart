import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/voice/voice_recording_service.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/core/widgets/sm_progress_bar.dart';
import 'package:speakmate_ai/core/widgets/sm_selection_card.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.onCompleted});

  final VoidCallback? onCompleted;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSteps = 4;

  int _currentStep = 0;
  bool _initializedFromProvider = false;
  bool _isSaving = false;
  String? _saveError;

  LearningGoal _goal = LearnerPreferences.defaults.goal;
  StartingLevelChoice _startingLevel =
      LearnerPreferences.defaults.startingLevel;
  DailyStudyTarget _dailyTarget = LearnerPreferences.defaults.dailyTarget;
  bool _banglaEnabled = LearnerPreferences.defaults.banglaExplanationsEnabled;
  bool _preferNonRecordingMode =
      LearnerPreferences.defaults.preferNonRecordingMode;
  bool _recordVoiceConsent = LearnerPreferences.defaults.recordVoiceConsent;
  bool _leaderboardOptIn = LearnerPreferences.defaults.leaderboardOptIn;

  void _syncInitialDraft(LearnerPreferences? loaded) {
    if (_initializedFromProvider || loaded == null) {
      return;
    }
    _initializedFromProvider = true;
    _goal = loaded.goal;
    _startingLevel = loaded.startingLevel;
    _dailyTarget = loaded.dailyTarget;
    _banglaEnabled = loaded.banglaExplanationsEnabled;
    _preferNonRecordingMode = loaded.preferNonRecordingMode;
    _recordVoiceConsent = loaded.recordVoiceConsent;
    _leaderboardOptIn = loaded.leaderboardOptIn;
  }

  void _goToPreviousStep() {
    if (_currentStep <= 0 || _isSaving) {
      return;
    }
    setState(() {
      _currentStep--;
      _saveError = null;
    });
  }

  Future<void> _onPrimaryAction() async {
    if (_isSaving) {
      return;
    }
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
        _saveError = null;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final draft = LearnerPreferences(
      onboardingCompleted: true,
      goal: _goal,
      startingLevel: _startingLevel,
      dailyTarget: _dailyTarget,
      banglaExplanationsEnabled: _banglaEnabled,
      preferNonRecordingMode: _preferNonRecordingMode,
      recordVoiceConsent: _recordVoiceConsent,
      leaderboardOptIn: _leaderboardOptIn,
    );

    try {
      await ref
          .read(learnerPreferencesProvider.notifier)
          .completeOnboarding(draft);
      if (!mounted) {
        return;
      }
      widget.onCompleted?.call();
    } on VoiceRecordingException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saveError = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saveError = 'Could not save your preferences. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncPrefs = ref.watch(learnerPreferencesProvider);
    _syncInitialDraft(asyncPrefs.asData?.value);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final stepNumber = _currentStep + 1;
    final progress = stepNumber / _totalSteps;

    return Scaffold(
      appBar: AppBar(
        leading: _currentStep > 0
            ? IconButton(
                onPressed: _isSaving ? null : _goToPreviousStep,
                tooltip: 'Previous step',
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: const Text(
          'Welcome to SpeakMate',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: SmLabeledProgressBar(
                    label: 'Step $stepNumber of $_totalSteps',
                    progress: progress,
                    trailingLabel: '${(progress * 100).round()}%',
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: _buildStepBody(theme, colorScheme),
                  ),
                ),
                if (_saveError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                Icons.error_outline,
                                size: 20,
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _saveError!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                _buildBottomActionBar(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody(ThemeData theme, ColorScheme colorScheme) {
    return switch (_currentStep) {
      0 => _buildGoalStep(theme, colorScheme),
      1 => _buildStartingLevelStep(theme, colorScheme),
      2 => _buildPaceAndBanglaStep(theme, colorScheme),
      _ => _buildPrivacyStep(theme, colorScheme),
    };
  }

  Widget _buildStepHeader({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required String titleEn,
    required String subtitleBn,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(titleEn, style: theme.textTheme.headlineSmall),
        ),
        if (_banglaEnabled) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitleBn,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGoalStep(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          theme: theme,
          colorScheme: colorScheme,
          titleEn: 'What would you like to improve first?',
          subtitleBn: 'আপনি কোন লক্ষ্যে ইংরেজি শিখতে চান তা বেছে নিন।',
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < LearningGoal.values.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          SmSelectionCard(
            title: LearningGoal.values[i].titleEn,
            subtitle: _banglaEnabled ? LearningGoal.values[i].subtitleBn : null,
            leadingIcon: LearningGoal.values[i].icon,
            isSelected: _goal == LearningGoal.values[i],
            onTap: _isSaving
                ? null
                : () {
                    setState(() {
                      _goal = LearningGoal.values[i];
                    });
                  },
          ),
        ],
      ],
    );
  }

  Widget _buildStartingLevelStep(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          theme: theme,
          colorScheme: colorScheme,
          titleEn: 'Choose a comfortable starting point',
          subtitleBn: 'আপনার বর্তমান স্বাচ্ছন্দ্য অনুযায়ী শুরুর ধাপ বেছে নিন।',
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < StartingLevelChoice.values.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          SmSelectionCard(
            title: StartingLevelChoice.values[i].titleEn,
            subtitle: _banglaEnabled
                ? StartingLevelChoice.values[i].subtitleBn
                : null,
            badgeText: StartingLevelChoice.values[i].badge,
            isSelected: _startingLevel == StartingLevelChoice.values[i],
            onTap: _isSaving
                ? null
                : () {
                    setState(() {
                      _startingLevel = StartingLevelChoice.values[i];
                    });
                  },
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: ExcludeSemantics(
                    child: Icon(
                      Icons.info_outline,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Levels are CEFR-inspired study guides, not a formal certification. You can adjust your level anytime.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaceAndBanglaStep(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          theme: theme,
          colorScheme: colorScheme,
          titleEn: 'Set your daily practice pace',
          subtitleBn: 'প্রতিদিন কতটুকু সময় অনুশীলন করতে চান?',
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < DailyStudyTarget.values.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          SmSelectionCard(
            title: DailyStudyTarget.values[i].titleEn,
            subtitle: _banglaEnabled
                ? DailyStudyTarget.values[i].subtitleBn
                : null,
            badgeText: DailyStudyTarget.values[i].isRecommended
                ? 'Recommended'
                : null,
            leadingIcon: Icons.schedule_outlined,
            isSelected: _dailyTarget == DailyStudyTarget.values[i],
            onTap: _isSaving
                ? null
                : () {
                    setState(() {
                      _dailyTarget = DailyStudyTarget.values[i];
                    });
                  },
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: SwitchListTile.adaptive(
            value: _banglaEnabled,
            onChanged: _isSaving
                ? null
                : (value) {
                    setState(() {
                      _banglaEnabled = value;
                    });
                  },
            title: const Text('Show Bangla explanations'),
            subtitle: const Text(
              'সহজ বাংলাদেশি বাংলায় অর্থ ও ব্যাকরণ ব্যাখ্যা দেখাবে।',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyStep(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          theme: theme,
          colorScheme: colorScheme,
          titleEn: 'Privacy & accessibility controls',
          subtitleBn: 'আপনার গোপনীয়তা ও অনুশীলনের সুবিধা নিজের মতো সেট করুন।',
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.shield_outlined,
                          size: 22,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Your voice stays private',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Microphone permission is requested only when you tap Start Recording in a speaking activity — never during setup.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Optional temporary recordings are off by default. Clips stay on this device, are never uploaded, and are deleted when you leave the stage or withdraw consent.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Column(
            children: [
              SwitchListTile.adaptive(
                key: const ValueKey<String>('onboarding_record_voice_consent'),
                value: _recordVoiceConsent,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _recordVoiceConsent = value;
                        });
                      },
                title: const Text('Allow optional voice recording'),
                subtitle: const Text(
                  'Off by default. Temporary clips stay on this device, are never uploaded, and are deleted when you leave the stage or withdraw consent.',
                ),
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                key: const ValueKey<String>('onboarding_non_recording_mode'),
                value: _preferNonRecordingMode,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _preferNonRecordingMode = value;
                        });
                      },
                title: const Text('Prefer non-recording exercises'),
                subtitle: const Text(
                  'Use listening and tap-based alternatives when you cannot speak aloud.',
                ),
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                key: const ValueKey<String>('onboarding_leaderboard_opt_in'),
                value: _leaderboardOptIn,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _leaderboardOptIn = value;
                        });
                      },
                title: const Text('Join public weekly leaderboard'),
                subtitle: const Text(
                  'Off by default. XP motivates practice and stays separate from proficiency scores.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    final isLastStep = _currentStep == _totalSteps - 1;
    final primaryLabel = isLastStep ? 'Start Learning' : 'Continue';
    final primaryIcon = isLastStep ? Icons.check : Icons.arrow_forward;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompactLayout =
              constraints.maxWidth < 360 ||
              MediaQuery.textScalerOf(context).scale(14) > 20;

          if (_currentStep == 0) {
            return SmPrimaryButton(
              label: primaryLabel,
              icon: primaryIcon,
              isLoading: _isSaving,
              onPressed: _onPrimaryAction,
            );
          }

          if (isCompactLayout) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SmPrimaryButton(
                  label: primaryLabel,
                  icon: primaryIcon,
                  isLoading: _isSaving,
                  onPressed: _onPrimaryAction,
                ),
                const SizedBox(height: AppSpacing.sm),
                SmSecondaryButton(
                  label: 'Back',
                  onPressed: _isSaving ? null : _goToPreviousStep,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: SmSecondaryButton(
                  label: 'Back',
                  onPressed: _isSaving ? null : _goToPreviousStep,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: SmPrimaryButton(
                  label: primaryLabel,
                  icon: primaryIcon,
                  isLoading: _isSaving,
                  onPressed: _onPrimaryAction,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
