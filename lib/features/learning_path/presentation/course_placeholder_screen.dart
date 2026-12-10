import 'package:flutter/material.dart';
import 'package:speakmate_ai/core/widgets/stage_placeholder_view.dart';

class CoursePlaceholderScreen extends StatelessWidget {
  const CoursePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StagePlaceholderView(
      icon: Icons.route_outlined,
      badgeLabel: 'CEFR-Inspired Path • Pre-A1 to C1',
      titleEn: 'Structured English Course',
      subtitleBn:
          'ধাপে ধাপে ইংরেজি শেখার কোর্স ও ২৮ দিনের A1 স্টার্টার প্ল্যান শীঘ্রই যুক্ত হবে।',
      descriptionEn:
          'Progress from everyday greetings to confident conversations through 7-day learning blocks followed by weekly and monthly assessments.',
      highlights: [
        '4-week A1 starter pack (28 lesson days + assessment days)',
        'Unlocking driven by learning progress, never paywalls or XP farming',
        'Natural Bangladesh Bangla (bn-BD) explanations for early levels',
      ],
    );
  }
}
