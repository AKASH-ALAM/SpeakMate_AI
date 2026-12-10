import 'package:flutter/material.dart';
import 'package:speakmate_ai/core/widgets/stage_placeholder_view.dart';

class DailyLessonPlaceholderScreen extends StatelessWidget {
  const DailyLessonPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StagePlaceholderView(
      icon: Icons.headphones_outlined,
      badgeLabel: 'Daily Practice • ~25 Min',
      titleEn: 'Daily Lesson Player',
      subtitleBn:
          'প্রতিদিনের লিসেনিং, ডিক্টেশন, উচ্চারণ, টাং টুইস্টার ও শ্যাডোয়িং অনুশীলন এখানে থাকবে।',
      descriptionEn:
          'Balanced daily sessions combining listening for meaning, connected speech, minimal pairs, shadowing, vocabulary, and grammar.',
      highlights: [
        'Normal and slower audio playback with post-attempt transcripts',
        'Pronunciation Lab, Tongue Twister, and chunk-by-chunk Shadowing',
        'Non-recording accessibility alternatives whenever mic is unavailable',
      ],
    );
  }
}
