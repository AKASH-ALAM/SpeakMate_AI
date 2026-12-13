import 'package:flutter/foundation.dart';

enum PathNodeType { dailyLesson, weeklyExam, monthlyExam }

enum PathNodeStatus { completed, current, locked }

@immutable
class ExamCategoryAllocation {
  const ExamCategoryAllocation({
    required this.categoryEn,
    required this.categoryBn,
    required this.marks,
  });

  final String categoryEn;
  final String categoryBn;
  final int marks;

  static const List<ExamCategoryAllocation> standard100MarkBlueprint = [
    ExamCategoryAllocation(
      categoryEn: 'Listening',
      categoryBn: 'লিসেনিং / শুনে বোঝা',
      marks: 20,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Speaking',
      categoryBn: 'স্পিকিং / কথা বলা',
      marks: 15,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Pronunciation & Shadowing',
      categoryBn: 'উচ্চারণ ও শ্যাডোয়িং',
      marks: 15,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Fluency & Conversation',
      categoryBn: 'সাবলীলতা ও কথোপকথন',
      marks: 10,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Vocabulary',
      categoryBn: 'শব্দভাণ্ডার',
      marks: 10,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Grammar',
      categoryBn: 'ব্যাকরণ',
      marks: 10,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Reading',
      categoryBn: 'রিডিং / পড়ে বোঝা',
      marks: 10,
    ),
    ExamCategoryAllocation(
      categoryEn: 'Writing',
      categoryBn: 'রাইটিং / লেখা',
      marks: 10,
    ),
  ];
}

@immutable
class LearningPathNode {
  const LearningPathNode({
    required this.id,
    required this.sequenceNumber,
    required this.weekNumber,
    required this.lessonDayNumber,
    required this.type,
    required this.status,
    required this.titleEn,
    required this.subtitleBn,
    required this.objectiveEn,
    required this.objectiveBn,
    required this.grammarOrFocus,
    required this.pronunciationTarget,
    required this.estimatedMinutes,
    required this.prerequisiteIds,
    required this.unlockRuleEn,
  });

  final String id;
  final int sequenceNumber;
  final int weekNumber;
  final int? lessonDayNumber;
  final PathNodeType type;
  final PathNodeStatus status;
  final String titleEn;
  final String subtitleBn;
  final String objectiveEn;
  final String objectiveBn;
  final String grammarOrFocus;
  final String pronunciationTarget;
  final int estimatedMinutes;
  final List<String> prerequisiteIds;
  final String unlockRuleEn;

  bool get isExam =>
      type == PathNodeType.weeklyExam || type == PathNodeType.monthlyExam;

  bool get isUnlocked => status != PathNodeStatus.locked;
}

@immutable
class LearningWeekUnit {
  const LearningWeekUnit({
    required this.weekNumber,
    required this.titleEn,
    required this.subtitleBn,
    required this.themeSummaryEn,
    required this.nodes,
  });

  final int weekNumber;
  final String titleEn;
  final String subtitleBn;
  final String themeSummaryEn;
  final List<LearningPathNode> nodes;

  int get completedLessonsCount => nodes
      .where(
        (node) =>
            node.type == PathNodeType.dailyLesson &&
            node.status == PathNodeStatus.completed,
      )
      .length;

  int get totalLessonsCount =>
      nodes.where((node) => node.type == PathNodeType.dailyLesson).length;
}

@immutable
class CoursePathOverview {
  const CoursePathOverview({
    required this.courseId,
    required this.levelBadge,
    required this.titleEn,
    required this.subtitleBn,
    required this.weeks,
    required this.monthlyExam,
    this.isSamplePreviewProgress = true,
  });

  final String courseId;
  final String levelBadge;
  final String titleEn;
  final String subtitleBn;
  final List<LearningWeekUnit> weeks;
  final LearningPathNode monthlyExam;
  final bool isSamplePreviewProgress;

  List<LearningPathNode> get allNodes => <LearningPathNode>[
    for (final week in weeks) ...week.nodes,
    monthlyExam,
  ];

  int get totalNodes => allNodes.length;

  int get totalLessonDays =>
      allNodes.where((node) => node.type == PathNodeType.dailyLesson).length;

  int get completedLessonDays => allNodes
      .where(
        (node) =>
            node.type == PathNodeType.dailyLesson &&
            node.status == PathNodeStatus.completed,
      )
      .length;

  int get completedNodesCount =>
      allNodes.where((node) => node.status == PathNodeStatus.completed).length;

  double get lessonProgressFraction =>
      totalLessonDays == 0 ? 0.0 : completedLessonDays / totalLessonDays;

  LearningPathNode get activeOrLastNode {
    for (final node in allNodes) {
      if (node.status == PathNodeStatus.current) {
        return node;
      }
    }
    return allNodes.last;
  }
}
