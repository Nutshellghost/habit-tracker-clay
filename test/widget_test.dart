import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker_clay/main.dart';

void main() {
  testWidgets('App builds, shows habits, cycles through all 3 UIs', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Morning Run'), findsOneWidget);

    // Clay -> Minimal -> Glass -> Clay
    for (final label in ['Minimal', 'Glass', 'Clay']) {
      await tester.tap(find.byKey(const Key('themeToggle')));
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Morning Run'), findsOneWidget);
  });
}
