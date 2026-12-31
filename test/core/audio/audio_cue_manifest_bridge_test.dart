import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/audio/audio_cue_manifest_bridge.dart';

void main() {
  test('includes only cues explicitly marked approved', () {
    final ids = AudioCueManifestBridge.approvedCueIds({
      'schemaVersion': 1,
      'cues': [
        {'id': 's04.seed.plant', 'status': 'approved'},
        {'id': 's04.water', 'status': 'pending_approval'},
        {'id': 's04.fan.switch', 'status': 'needsReview'},
      ],
    });

    expect(ids, {'s04.seed.plant'});
  });

  test('requires the exact lowercase approved status', () {
    final ids = AudioCueManifestBridge.approvedCueIds({
      'cues': [
        {'id': 's04.seed.plant', 'status': 'APPROVED'},
        {'id': 's04.water', 'status': 'Approved'},
      ],
    });

    expect(ids, isEmpty);
  });

  test('does not infer approval from a bundled file path', () {
    final ids = AudioCueManifestBridge.approvedCueIds({
      'cues': [
        {
          'id': 'global.ui.button',
          'file': 'sfx/global_ui_button.ogg',
          'status': 'pending_approval',
        },
      ],
    });

    expect(ids, isEmpty);
  });

  test('ignores malformed entries and empty identifiers', () {
    final ids = AudioCueManifestBridge.approvedCueIds({
      'cues': [
        null,
        'not-an-entry',
        {'id': '', 'status': 'approved'},
        {'id': 42, 'status': 'approved'},
        {'id': 'global.ui.error', 'status': 'approved'},
      ],
    });

    expect(ids, {'global.ui.error'});
  });

  test('returns an immutable allowlist', () {
    final ids = AudioCueManifestBridge.approvedCueIds({
      'cues': [
        {'id': 'global.ui.error', 'status': 'approved'},
      ],
    });

    expect(() => ids.add('s04.water'), throwsUnsupportedError);
  });

  test('returns an empty allowlist when cues are absent or malformed', () {
    expect(AudioCueManifestBridge.approvedCueIds({}), isEmpty);
    expect(AudioCueManifestBridge.approvedCueIds({'cues': 'invalid'}), isEmpty);
  });
}
