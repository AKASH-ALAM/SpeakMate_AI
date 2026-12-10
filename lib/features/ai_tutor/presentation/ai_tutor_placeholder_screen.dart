import 'package:flutter/material.dart';
import 'package:speakmate_ai/core/widgets/stage_placeholder_view.dart';

class AiTutorPlaceholderScreen extends StatelessWidget {
  const AiTutorPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StagePlaceholderView(
      icon: Icons.record_voice_over_outlined,
      badgeLabel: 'Privacy-First Voice Practice',
      titleEn: 'AI Speaking Tutor',
      subtitleBn:
          'লেসনের বিষয় অনুযায়ী বাস্তব জীবনের ইংরেজি কথোপকথন অনুশীলনের AI টিউটর।',
      descriptionEn:
          'Practice short, supportive real-life roleplays linked to your current lesson with one clear correction at a time and optional Bangla help.',
      highlights: [
        'Microphone permission requested only when starting a voice activity',
        'Raw learner audio is not stored by default',
        'Actionable end-of-session expressions and next practice goal',
      ],
    );
  }
}
