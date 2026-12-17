import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/tent_interior_stage.dart';

void main() {
  testWidgets('opens the tent before exposing the five interactive zones', (
    tester,
  ) async {
    final selected = <TentZone>[];
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: selected.add,
            onOpenTent: () => opened = true,
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('tent-open')), findsOneWidget);
    expect(find.byKey(const Key('tent-zone-ceiling')), findsNothing);
    expect(opened, isFalse);
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    for (final zone in TentZone.values) {
      expect(find.byKey(Key('tent-zone-' + zone.name)), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('tent-zone-lamp')));
    expect(selected, [TentZone.lamp]);
  });

  testWidgets('closes the tent back to the bedroom view', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TentInteriorStage(onZoneSelected: (_) {})),
      ),
    );
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tent-close')));
    await tester.pump();
    expect(find.byKey(const Key('tent-open')), findsOneWidget);
  });
}
