import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';
import 'package:speakmate_ai/core/voice/platform_voice_recording_service.dart';
import 'package:speakmate_ai/core/voice/voice_recording_service.dart';
import 'package:speakmate_ai/core/widgets/sm_button.dart';
import 'package:speakmate_ai/core/widgets/sm_selection_card.dart';
import 'package:speakmate_ai/features/onboarding/application/onboarding_providers.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

Future<void> showLearnerPreferencesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
    builder: (_) => const LearnerPreferencesSheet(),
  );
}

class LearnerPreferencesSheet extends ConsumerStatefulWidget {
  const LearnerPreferencesSheet({super.key});

  @override
  ConsumerState<LearnerPreferencesSheet> createState() =>
      _LearnerPreferencesSheetState();
}

class _LearnerPreferencesSheetState
    extends ConsumerState<LearnerPreferencesSheet> {
  late LearningGoal _goal;
  late StartingLevelChoice _startingLevel;
  late DailyStudyTarget _dailyTarget;
  late bool _banglaEnabled;
  late bool _preferNonRecordingMode;
  late bool _recordVoiceConsent;
  late bool _leaderboardOptIn;

  bool _isSaving = false;
  bool _isDeletingRecordings = false;
  String? _saveError;
  String? _privacyMessage;
  bool _privacyMessageIsError = false;

  @override
  void initState() {
    super.initState();
    final current =
        ref.read(learnerPreferencesProvider).asData?.value ??
        LearnerPreferences.defaults;
    _goal = current.goal;
    _startingLevel = current.startingLevel;
    _dailyTarget = current.dailyTarget;
    _banglaEnabled = current.banglaExplanationsEnabled;
    _preferNonRecordingMode = current.preferNonRecordingMode;
    _recordVoiceConsent = current.recordVoiceConsent;
    _leaderboardOptIn = current.leaderboardOptIn;
  }

  Future<void> _clearTemporaryRecordings() async {
    final service = ref.read(voiceRecordingServiceFactoryProvider)();
    try {
      await service.deleteAllTemporaryRecordings();
    } finally {
      await service.dispose();
    }
  }

  Future<void> _deleteTemporaryRecordings() async {
    if (_isDeletingRecordings || _isSaving) {
      return;
    }
    setState(() {
      _isDeletingRecordings = true;
      _privacyMessage = null;
      _privacyMessageIsError = false;
    });
    try {
      await _clearTemporaryRecordings();
      if (!mounted) {
        return;
      }
      setState(() {
        _privacyMessage = 'Temporary recordings deleted from this device.';
      });
    } on VoiceRecordingException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _privacyMessage = error.message;
        _privacyMessageIsError = true;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _privacyMessage =
            'Could not delete temporary recordings. Please try again.';
        _privacyMessageIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingRecordings = false;
        });
      }
    }
  }

  Future<void> _savePreferences() async {
    if (_isSaving || _isDeletingRecordings) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final updated = LearnerPreferences(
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
          .updatePreferences(updated);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } on VoiceRecordingException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saveError = error.message;
        _isSaving = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saveError = 'Could not save your preferences. Please try again.';
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final maxSheetHeight = viewportHeight * 0.9;
    final scrollActionsWithContent =
        viewportHeight < 600 || MediaQuery.textScalerOf(context).scale(14) > 20;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Study Preferences',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSaving || _isDeletingRecordings
                        ? null
                        : () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(
                      titleEn: 'Learning Goal',
                      subtitleBn: _banglaEnabled
                          ? 'আপনার মূল শেখার লক্ষ্য পরিবর্তন করতে পারেন।'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (var i = 0; i < LearningGoal.values.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      SmSelectionCard(
                        title: LearningGoal.values[i].titleEn,
                        subtitle: _banglaEnabled
                            ? LearningGoal.values[i].subtitleBn
                            : null,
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
                    const SizedBox(height: AppSpacing.xl),
                    _SectionTitle(
                      titleEn: 'Starting Comfort Level',
                      subtitleBn: _banglaEnabled
                          ? 'CEFR-অনুপ্রাণিত ধাপ — এটি কোনো আনুষ্ঠানিক সার্টিফিকেশন নয়।'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (
                      var i = 0;
                      i < StartingLevelChoice.values.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      SmSelectionCard(
                        title: StartingLevelChoice.values[i].titleEn,
                        subtitle: _banglaEnabled
                            ? StartingLevelChoice.values[i].subtitleBn
                            : null,
                        badgeText: StartingLevelChoice.values[i].badge,
                        isSelected:
                            _startingLevel == StartingLevelChoice.values[i],
                        onTap: _isSaving
                            ? null
                            : () {
                                setState(() {
                                  _startingLevel =
                                      StartingLevelChoice.values[i];
                                });
                              },
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    _SectionTitle(
                      titleEn: 'Daily Study Pace',
                      subtitleBn: _banglaEnabled
                          ? 'প্রতিদিনের অনুশীলনের সময়সূচি বেছে নিন।'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (
                      var i = 0;
                      i < DailyStudyTarget.values.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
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
                    const SizedBox(height: AppSpacing.xl),
                    _SectionTitle(
                      titleEn: 'Language, Accessibility & Privacy',
                      subtitleBn: _banglaEnabled
                          ? 'বাংলা ব্যাখ্যা, অডিও ও লিডারবোর্ড নিয়ন্ত্রণ করুন।'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Column(
                        children: [
                          SwitchListTile.adaptive(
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
                              'সহজ বাংলাদেশি বাংলায় অর্থ ও ব্যাখ্যা দেখাবে।',
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile.adaptive(
                            key: const ValueKey<String>(
                              'preferences_record_voice_consent',
                            ),
                            value: _recordVoiceConsent,
                            onChanged: _isSaving
                                ? null
                                : (value) {
                                    setState(() {
                                      _recordVoiceConsent = value;
                                    });
                                  },
                            title: const Text('Allow optional voice recording'),
                            subtitle: Text(
                              _recordVoiceConsent
                                  ? 'Microphone permission is requested only when you tap Start Recording. Temporary clips stay on this device, are never uploaded, and are deleted when you leave the stage or withdraw consent.'
                                  : 'Off by default. No microphone access is requested unless you enable this and tap Start Recording.',
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile.adaptive(
                            key: const ValueKey<String>(
                              'preferences_non_recording_mode',
                            ),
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
                              'Offer listening and tap-based alternatives whenever you cannot speak aloud.',
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile.adaptive(
                            key: const ValueKey<String>(
                              'preferences_leaderboard_opt_in',
                            ),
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
                              'Off by default. Raw voice audio is never uploaded to the leaderboard.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Temporary voice clips',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Optional speaking recordings are kept only in the '
                              'app cache for the current attempt. They are never '
                              'uploaded or saved to an account, and are deleted '
                              'when you leave the stage or step, record again, '
                              'tap Delete in the lesson, withdraw consent, or '
                              'start a new app session.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton.icon(
                              key: const ValueKey<String>(
                                'preferences_delete_temp_recordings',
                              ),
                              onPressed: _isSaving || _isDeletingRecordings
                                  ? null
                                  : _deleteTemporaryRecordings,
                              icon: const Icon(Icons.delete_outline, size: 18),
                              label: const Text('Delete temporary recordings'),
                            ),
                            if (_privacyMessage != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _privacyMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: _privacyMessageIsError
                                      ? colorScheme.error
                                      : colorScheme.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (scrollActionsWithContent) ...[
                      if (_saveError != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        _buildSaveErrorBanner(theme, colorScheme),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      _buildActionButtons(context),
                    ],
                  ],
                ),
              ),
            ),
            if (!scrollActionsWithContent) ...[
              if (_saveError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _buildSaveErrorBanner(theme, colorScheme),
                ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _buildActionButtons(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSaveErrorBanner(ThemeData theme, ColorScheme colorScheme) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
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
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactLayout =
            constraints.maxWidth < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 20;

        if (isCompactLayout) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SmPrimaryButton(
                label: 'Save Preferences',
                icon: Icons.check,
                isLoading: _isSaving,
                onPressed: _isSaving || _isDeletingRecordings
                    ? null
                    : _savePreferences,
              ),
              const SizedBox(height: AppSpacing.sm),
              SmSecondaryButton(
                label: 'Cancel',
                onPressed: _isSaving || _isDeletingRecordings
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: SmSecondaryButton(
                label: 'Cancel',
                onPressed: _isSaving || _isDeletingRecordings
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: SmPrimaryButton(
                label: 'Save Preferences',
                icon: Icons.check,
                isLoading: _isSaving,
                onPressed: _isSaving || _isDeletingRecordings
                    ? null
                    : _savePreferences,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.titleEn, this.subtitleBn});

  final String titleEn;
  final String? subtitleBn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(titleEn, style: theme.textTheme.titleMedium),
        ),
        if (subtitleBn != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitleBn!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }
}
