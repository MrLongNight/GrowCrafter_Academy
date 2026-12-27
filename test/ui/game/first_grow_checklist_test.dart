import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/ui/game/first_grow_checklist.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows five steps and forwards toggle and dismiss actions', (
    tester,
  ) async {
    var toggled = -1;
    var hidden = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FirstGrowChecklist(
            title: 'Your first grow',
            steps: const ['Seeds', 'Tent', 'Plant', 'Care', 'Course'],
            completed: const [false, true, false, false, false],
            hideLabel: 'Hide',
            onToggle: (index) => toggled = index,
            onHide: () => hidden = true,
          ),
        ),
      ),
    );

    expect(find.byType(CheckboxListTile), findsNWidgets(5));
    await tester.tap(find.byKey(const Key('first-grow-step-2')));
    expect(toggled, 2);
    await tester.tap(find.byKey(const Key('first-grow-hide')));
    expect(hidden, isTrue);
  });
}
