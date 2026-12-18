import 'package:flutter_test/flutter_test.dart';
import 'package:rep_x/main.dart';

void main() {
  test('weekly split maps all seven local weekdays exactly', () {
    expect(workoutFor(DateTime(2026, 12, 7)), ['Legs', 'Shoulders']);
    expect(workoutFor(DateTime(2026, 12, 8)), ['Back', 'Biceps']);
    expect(workoutFor(DateTime(2026, 12, 9)), ['Chest', 'Triceps']);
    expect(workoutFor(DateTime(2026, 12, 10)), ['Shoulders', 'Abs']);
    expect(workoutFor(DateTime(2026, 12, 11)), ['Back', 'Biceps']);
    expect(workoutFor(DateTime(2026, 12, 12)), ['Chest', 'Triceps']);
    expect(workoutFor(DateTime(2026, 12, 13)), isEmpty);
  });

  test('catalogue contains exactly 71 unique exercise names', () {
    final all = exercises.values.expand((items) => items).toList();
    expect(all.length, 71);
    expect(all.toSet().length, 71);
    expect(exercises['Dead Hang'], ['Dead Hang']);
  });

  test('week strip begins on Monday and crosses month boundaries', () {
    final week = weekFor(DateTime(2026, 11, 1));
    expect(week.first.weekday, DateTime.monday);
    expect(week.last.weekday, DateTime.sunday);
    expect(week.first, DateTime(2026, 10, 26));
  });

  test('date comparison includes month and year', () {
    expect(isSameDate(DateTime(2026, 12, 5), DateTime(2026, 12, 5)), isTrue);
    expect(isSameDate(DateTime(2026, 12, 5), DateTime(2025, 12, 5)), isFalse);
    expect(isSameDate(DateTime(2026, 12, 5), DateTime(2026, 11, 5)), isFalse);
  });

  testWidgets('home screen exposes REP X and the daily Dead Hang guide', (
    tester,
  ) async {
    await tester.pumpWidget(const RepXApp());
    expect(find.text('TODAY’S FOCUS'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Dead Hang'), 300);
    expect(find.text('Dead Hang'), findsWidgets);
  });
}
