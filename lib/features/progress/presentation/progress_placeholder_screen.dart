import 'package:flutter/material.dart';
import 'package:speakmate_ai/core/widgets/stage_placeholder_view.dart';

class ProgressPlaceholderScreen extends StatelessWidget {
  const ProgressPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StagePlaceholderView(
      icon: Icons.insights_outlined,
      badgeLabel: 'Skills, Exams & Streaks',
      titleEn: 'Progress & Assessments',
      subtitleBn:
          'আপনার দক্ষতাভিত্তিক অগ্রগতি, সাপ্তাহিক ও মাসিক পরীক্ষার রিপোর্ট এবং স্ট্রিক এখানে দেখা যাবে।',
      descriptionEn:
          'Track listening, speaking, pronunciation, fluency, vocabulary, grammar, reading, and writing separately from motivational XP.',
      highlights: [
        'Weekly exam after every 7 lesson days + monthly comprehensive exam',
        'XP and opt-in leaderboards stay separate from proficiency scores',
        'Spaced review queue adapting to recurring learner errors',
      ],
    );
  }
}
