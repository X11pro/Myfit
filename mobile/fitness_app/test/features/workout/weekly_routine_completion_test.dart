import 'dart:convert';

import 'package:fitness_app/features/workout/domain/weekly_workout_routine.dart';
import 'package:fitness_app/features/workout/presentation/weekly_workout_routine_screen.dart';
import 'package:fitness_app/shared/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('weekly block markers are reversible and scoped to the date',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const bench = WorkoutRoutineExercise(
      exerciseName: 'Flat barbell bench press',
      muscleGroup: 'Chest',
    );
    const routine = WeeklyWorkoutRoutine(
      id: 'weekly',
      name: 'Weekly training',
      blocksByWeekday: {
        DateTime.sunday: [
          WorkoutRoutineBlock(
            type: WorkoutRoutineBlockType.normal,
            exercises: [bench],
          ),
        ],
      },
    );
    final savedLibrary = jsonEncode(
      const WorkoutRoutineLibrary(
        activeRoutineId: 'weekly',
        routines: [routine],
      ).toJson(),
    );
    SharedPreferences.setMockInitialValues(
      {'weekly_workout_routine': savedLibrary},
    );

    Future<void> openDate(DateTime date) async {
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: WeeklyWorkoutRoutineScreen(
            request: (date: date, canApply: false),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    final marker = find.byKey(const ValueKey('weekly-block-checkbox-0'));
    final card = find.byKey(const ValueKey('weekly-routine-block-0'));
    await openDate(DateTime(2026, 12, 13));
    expect(find.byTooltip('Mark block as complete'), findsOneWidget);
    await tester.tap(find.text(bench.exerciseName));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(find.byTooltip('Mark block as pending'), findsOneWidget);
    final shape = tester.widget<Card>(card).shape as RoundedRectangleBorder;
    expect(shape.side.color, AppTheme.success);

    await openDate(DateTime(2026, 12, 20));
    expect(find.text('Completed'), findsNothing);
    await openDate(DateTime(2026, 12, 13));
    expect(find.text('Completed'), findsOneWidget);
    await tester.tap(marker);
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('weekly_workout_routine'), savedLibrary);
  });
}
