import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:growcrafter_academy/game/walker_character.dart';

void main() {
  const hotspot = WalkerHotspot(
    id: 'small-target',
    bounds: Rect.fromLTWH(0.40, 0.40, 0.02, 0.02),
    destination: Offset(0.50, 0.88),
    label: 'Accessible target',
    onArrive: _noop,
  );

  for (final viewport in [
    (name: 'phone portrait', size: const Size(360, 800)),
    (name: 'phone landscape', size: const Size(800, 360)),
    (name: 'tablet landscape', size: const Size(1024, 768)),
  ]) {
    testWidgets('hotspots meet the 48 dp minimum on ${viewport.name}', (
      tester,
    ) async {
      tester.view.physicalSize = viewport.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox.fromSize(
              size: viewport.size,
              child: const WalkerCharacter(
                hotspots: [hotspot],
                child: ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );

      final target = find.byKey(
        const ValueKey<String>('walker-hotspot-small-target'),
      );
      expect(target, findsOneWidget);
      final hitRect = tester.getRect(target);
      expect(hitRect.width, greaterThanOrEqualTo(48));
      expect(hitRect.height, greaterThanOrEqualTo(48));
      expect(hitRect.left, greaterThanOrEqualTo(0));
      expect(hitRect.top, greaterThanOrEqualTo(0));
      expect(hitRect.right, lessThanOrEqualTo(viewport.size.width));
      expect(hitRect.bottom, lessThanOrEqualTo(viewport.size.height));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hotspots expose their visible label as button semantics', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              hotspots: [hotspot],
              child: ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );

    final semantics = tester.getSemantics(
      find.byKey(const ValueKey<String>('walker-hotspot-small-target')),
    );
    expect(semantics.label, 'Accessible target');
    final data = semantics.getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
  });
}

void _noop() {}
