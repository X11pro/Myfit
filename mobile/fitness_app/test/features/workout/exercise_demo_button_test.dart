import 'package:fitness_app/features/workout/application/exercise_demo_provider.dart';
import 'package:fitness_app/features/workout/presentation/exercise_demo_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loads the selected exercise only when its demo opens',
      (tester) async {
    const name = 'Flat barbell bench press';
    var requests = 0;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        exerciseDemoProvider(name).overrideWith((ref) async {
          requests++;
          return (
            media: (videoUrl: 'https://example.com/demo.mp4', imageUrl: null),
            options: <String>[],
            relatedOptions: <String>[],
          );
        }),
      ],
      child: const MaterialApp(
        home: Scaffold(body: ExerciseDemoButton(exerciseName: name, en: false)),
      ),
    ));
    expect(requests, 0);
    await tester.tap(find.text('Ver ejercicio'));
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.text(name), findsOneWidget);
    expect(find.text('Reproducir demostración'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('shows a distinct message for an unmatched exercise',
      (tester) async {
    const name = 'Custom exercise';
    await tester.pumpWidget(ProviderScope(
      overrides: [
        exerciseDemoProvider(name).overrideWith(
          (ref) async =>
              (media: null, options: <String>[], relatedOptions: <String>[]),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(body: ExerciseDemoButton(exerciseName: name, en: true)),
      ),
    ));
    await tester.tap(find.text('View exercise'));
    await tester.pumpAndSettle();
    expect(
        find.text('No demonstration for this exercise yet.'), findsOneWidget);
    expect(find.text('Play demonstration'), findsNothing);
  });

  testWidgets('labels a related movement and lets the user preview it',
      (tester) async {
    const name = 'Decline barbell or dumbbell bench press';
    const related = 'One-arm decline dumbbell hammer press';
    await tester.pumpWidget(ProviderScope(
      overrides: [
        exerciseDemoProvider(name).overrideWith(
          (ref) async =>
              (media: null, options: <String>[], relatedOptions: [related]),
        ),
        exerciseDemoProvider(related).overrideWith(
          (ref) async => (
            media: (
              videoUrl: 'https://example.com/decline.mp4',
              imageUrl: null
            ),
            options: <String>[],
            relatedOptions: <String>[],
          ),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(body: ExerciseDemoButton(exerciseName: name, en: true)),
      ),
    ));
    await tester.tap(find.text('View exercise'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No exact demonstration'), findsOneWidget);
    await tester.tap(find.text(related));
    await tester.pumpAndSettle();
    expect(find.text('Play demonstration'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text(name), findsOneWidget);
  });

  testWidgets('finds and previews a demonstration for an unmatched name',
      (tester) async {
    const name = 'Custom chest exercise';
    const query = 'bench press';
    const match = (id: 'fixture', name: 'Bench Press', equipment: 'BARBELL');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        exerciseDemoProvider(name).overrideWith(
          (ref) async =>
              (media: null, options: <String>[], relatedOptions: <String>[]),
        ),
        exerciseDemoSearchProvider(query).overrideWith((ref) async => [match]),
        exerciseDemoPreviewProvider(match.id).overrideWith(
          (ref) async => (
            media: (videoUrl: 'https://example.com/bench.mp4', imageUrl: null),
            options: <String>[],
            relatedOptions: <String>[],
          ),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(body: ExerciseDemoButton(exerciseName: name, en: true)),
      ),
    ));
    await tester.tap(find.text('View exercise'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), query);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text(match.equipment), findsOneWidget);
    await tester.tap(find.text(match.name));
    await tester.pumpAndSettle();
    expect(find.text('Play demonstration'), findsOneWidget);
  });
}
