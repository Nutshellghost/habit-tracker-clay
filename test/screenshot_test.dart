import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker_clay/main.dart';

void main() {
  testWidgets('capture all three UIs', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();
    await expectLater(find.byType(HabitApp), matchesGoldenFile('clay_ui.png')); // default = clay

    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();
    await expectLater(find.byType(HabitApp), matchesGoldenFile('minimal_ui.png'));

    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();
    await expectLater(find.byType(HabitApp), matchesGoldenFile('glass_ui.png'));
  });
}
