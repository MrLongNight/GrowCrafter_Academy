import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/plant_3d_inspector_modal.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('plant inspector exposes a headless-safe fallback and closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-plant-inspector'),
              onPressed: () => showPlant3DInspectorModal(
                context,
                plantId: 'plant-01',
                forceFallbackForTest: true,
              ),
              child: const Text('Inspect'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-plant-inspector')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plant-3d-inspector-dialog')), findsOneWidget);
    expect(find.byKey(const Key('plant-3d-inspector-title')), findsOneWidget);
    expect(find.textContaining('plant-01'), findsOneWidget);
    expect(
      find.byKey(const Key('plant-3d-inspector-fallback')),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plant-3d-inspector-dialog')), findsNothing);
  });
}
