import 'package:flutter_test/flutter_test.dart';
import 'package:speakmate_ai/features/learning_path/data/mock_learning_path_repository.dart';
import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

void main() {
  group('MockLearningPathRepository', () {
    test(
      'builds 4 weeks with 28 daily lessons, 4 weekly exams, and 1 monthly exam (33 nodes)',
      () async {
        const repo = MockLearningPathRepository();
        final overview = await repo.loadA1CoursePath(
          preferences: LearnerPreferences.defaults,
        );

        expect(overview.weeks.length, 4);
        expect(overview.totalNodes, 33);
        expect(overview.totalLessonDays, 28);
        expect(overview.completedLessonDays, 2);
        expect(overview.completedNodesCount, 2);

        final allNodes = overview.allNodes;
        final uniqueIds = allNodes.map((node) => node.id).toSet();
        expect(uniqueIds.length, 33);

        var expectedDay = 1;
        for (var w = 0; w < overview.weeks.length; w++) {
          final week = overview.weeks[w];
          expect(week.weekNumber, w + 1);
          expect(week.nodes.length, 8);
          expect(week.totalLessonsCount, 7);

          // First 7 nodes of every week are daily lessons (never replacing Day 7 with an exam).
          for (var d = 0; d < 7; d++) {
            final lesson = week.nodes[d];
            expect(lesson.type, PathNodeType.dailyLesson);
            expect(lesson.lessonDayNumber, expectedDay);
            expectedDay++;
          }

          // 8th node of every week is a separate weekly exam.
          final weeklyExam = week.nodes.last;
          expect(weeklyExam.type, PathNodeType.weeklyExam);
          expect(weeklyExam.lessonDayNumber, isNull);
          expect(weeklyExam.prerequisiteIds.length, 7);
        }

        expect(expectedDay, 29);
        expect(overview.monthlyExam.type, PathNodeType.monthlyExam);
        expect(overview.monthlyExam.sequenceNumber, 33);
        expect(overview.monthlyExam.prerequisiteIds.length, 4);

        for (var i = 0; i < allNodes.length; i++) {
          final node = allNodes[i];
          expect(node.sequenceNumber, i + 1);
          expect(node.titleEn.trim(), isNotEmpty);
          expect(node.subtitleBn.trim(), isNotEmpty);
          expect(node.objectiveEn.trim(), isNotEmpty);
          expect(node.objectiveBn.trim(), isNotEmpty);
          expect(node.unlockRuleEn.trim(), isNotEmpty);
        }
      },
    );

    test('standard 100-mark exam blueprint covers all 8 skill categories', () {
      const blueprint = ExamCategoryAllocation.standard100MarkBlueprint;

      expect(blueprint.length, 8);
      final totalMarks = blueprint.fold<int>(
        0,
        (sum, item) => sum + item.marks,
      );
      expect(totalMarks, 100);
      expect(blueprint.map((item) => item.marks).toList(), <int>[
        20,
        15,
        15,
        10,
        10,
        10,
        10,
        10,
      ]);
    });

    test('applies sequential unlocking across all course boundaries', () async {
      // Fresh learner: Day 1 current, remaining 32 locked
      final freshOverview = await const MockLearningPathRepository(
        completedNodeCount: 0,
      ).loadA1CoursePath(preferences: LearnerPreferences.defaults);
      expect(freshOverview.allNodes.first.status, PathNodeStatus.current);
      expect(freshOverview.activeOrLastNode.lessonDayNumber, 1);
      expect(
        freshOverview.allNodes
            .skip(1)
            .every((node) => node.status == PathNodeStatus.locked),
        isTrue,
      );

      // Completed Week 1 lessons (7 nodes) -> Week 1 Weekly Exam is current
      final week1DoneOverview = await const MockLearningPathRepository(
        completedNodeCount: 7,
      ).loadA1CoursePath(preferences: LearnerPreferences.defaults);
      expect(week1DoneOverview.weeks.first.completedLessonsCount, 7);
      expect(
        week1DoneOverview.weeks.first.nodes.last.status,
        PathNodeStatus.current,
      );
      expect(week1DoneOverview.activeOrLastNode.type, PathNodeType.weeklyExam);
      expect(
        week1DoneOverview.weeks[1].nodes.first.status,
        PathNodeStatus.locked,
      );

      // Completed all 4 weeks + 4 weekly exams (32 nodes) -> Monthly Exam is current
      final readyForMonthlyOverview = await const MockLearningPathRepository(
        completedNodeCount: 32,
      ).loadA1CoursePath(preferences: LearnerPreferences.defaults);
      expect(readyForMonthlyOverview.completedLessonDays, 28);
      expect(
        readyForMonthlyOverview.monthlyExam.status,
        PathNodeStatus.current,
      );
      expect(
        readyForMonthlyOverview.activeOrLastNode.type,
        PathNodeType.monthlyExam,
      );
    });

    test(
      'adapts daily lesson duration from learner preferences while keeping exam durations fixed',
      () async {
        const repo = MockLearningPathRepository();

        final lightPace = await repo.loadA1CoursePath(
          preferences: const LearnerPreferences(
            dailyTarget: DailyStudyTarget.minutes15,
          ),
        );
        final focusedPace = await repo.loadA1CoursePath(
          preferences: const LearnerPreferences(
            dailyTarget: DailyStudyTarget.minutes35,
          ),
        );

        expect(lightPace.weeks.first.nodes.first.estimatedMinutes, 15);
        expect(lightPace.weeks.first.nodes.last.estimatedMinutes, 30);
        expect(lightPace.monthlyExam.estimatedMinutes, 45);

        expect(focusedPace.weeks.first.nodes.first.estimatedMinutes, 35);
        expect(focusedPace.weeks.first.nodes.last.estimatedMinutes, 30);
        expect(focusedPace.monthlyExam.estimatedMinutes, 45);
      },
    );
  });
}
