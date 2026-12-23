import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:growcrafter_academy/game/interaction/interaction_controller.dart';

void main() {
  const definition = InteractionDefinition(
    actionId: 'inspect',
    sceneId: 'S04_schlafzimmer_growzelt',
    targetId: 'tent-zone-lamp',
    prerequisites: ['lamp_installed'],
    audioCueId: 'lamp_switch',
    animationActionId: 'interact_reach',
  );

  test('walk completes before action starts', () async {
    final events = <String>[];
    final controller = InteractionController(
      onWalkToTarget: (_) async => events.add('walk'),
      onPerformAction: (_) async => events.add('action'),
    );

    expect(await controller.interact(definition), isTrue);
    expect(events, ['walk', 'action']);
    expect(controller.isBusy, isFalse);
  });

  test('ignores double taps while walking', () async {
    final events = <String>[];
    final walking = Completer<void>();
    final controller = InteractionController(
      onWalkToTarget: (_) async {
        events.add('walk');
        await walking.future;
      },
      onPerformAction: (_) async => events.add('action'),
    );

    final first = controller.interact(definition);
    expect(await controller.interact(definition), isFalse);
    walking.complete();
    expect(await first, isTrue);
    expect(events, ['walk', 'action']);
  });

  test('cancellation prevents action after movement completes', () async {
    final walking = Completer<void>();
    var actionCalled = false;
    final controller = InteractionController(
      onWalkToTarget: (_) => walking.future,
      onPerformAction: (_) async {
        actionCalled = true;
      },
    );

    final pending = controller.interact(definition);
    controller.cancel();
    walking.complete();
    expect(await pending, isFalse);
    expect(actionCalled, isFalse);
    expect(controller.isBusy, isFalse);
  });

  test('locked interactions report localized reason without walking', () async {
    var walked = false;
    String? blocked;
    final controller = InteractionController(
      onWalkToTarget: (_) async {
        walked = true;
      },
      onPerformAction: (_) async {},
      lockedReasonFor: (_) => 'Installiere zuerst die Lampe.',
      onInteractionBlocked: (reason) => blocked = reason,
    );

    expect(await controller.interact(definition), isFalse);
    expect(walked, isFalse);
    expect(blocked, 'Installiere zuerst die Lampe.');
  });

  test('walker arrival runs action without a second walk', () async {
    final events = <String>[];
    final controller = InteractionController(
      onWalkToTarget: (_) async => events.add('walk'),
      onPerformAction: (_) async => events.add('action'),
    );
    const walkerInteraction = GameplayInteraction(
      actionId: 'inspect',
      sceneId: 'S04_schlafzimmer_growzelt',
      targetId: 'tent-zone-lamp',
      characterAnimationActionId: 'inspect',
    );

    expect(controller.acceptWalkerInteraction(walkerInteraction), isTrue);
    final definition = InteractionDefinition.fromGameplayInteraction(
      walkerInteraction,
    );
    expect(await controller.interactAfterArrival(definition), isTrue);
    expect(events, ['action']);
    expect(definition.animationActionId, 'inspect');
  });

  test('dispose cancels in-flight movement', () async {
    final walking = Completer<void>();
    var actionCalled = false;
    final controller = InteractionController(
      onWalkToTarget: (_) => walking.future,
      onPerformAction: (_) async => actionCalled = true,
    );

    final pending = controller.interact(definition);
    controller.dispose();
    walking.complete();
    expect(await pending, isFalse);
    expect(actionCalled, isFalse);
    expect(await controller.interact(definition), isFalse);
  });
}
