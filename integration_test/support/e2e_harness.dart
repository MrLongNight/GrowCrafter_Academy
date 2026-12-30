import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Fixed UTC timestamp for reproducible Android E2E runs.
final DateTime e2eFixedNowUtc = DateTime.utc(2026, 12, 16, 12);

/// Default stable working scenarios included in `default_smoke`.
const Set<String> kDefaultAndroidSmokeScenarios = {
  '01_city_map',
  '02_s01_growshop',
  '03_s02_seedshop',
  '04_s03_wohnzimmer',
};

/// All currently registered Android E2E scenario IDs.
const Set<String> kAllAndroidScenarios = {
  '01_city_map',
  '02_s01_growshop',
  '03_s02_seedshop',
  '04_s03_wohnzimmer',
  '05_s04_grow_room',
  '06_academy',
};

/// Resolves `--dart-define=SCENARIOS=...` into the active set of scenario IDs.
Set<String> resolveE2eScenarios() {
  const raw = String.fromEnvironment(
    'SCENARIOS',
    defaultValue: 'default_smoke',
  );
  final trimmed = raw.trim().toLowerCase();
  if (trimmed.isEmpty || trimmed == 'default_smoke') {
    return kDefaultAndroidSmokeScenarios;
  }
  if (trimmed == 'all') {
    return kAllAndroidScenarios;
  }
  final parsed = <String>{};
  for (final token in trimmed.split(',')) {
    final id = token.trim();
    if (id.isEmpty) continue;
    if (id == 'default_smoke') {
      parsed.addAll(kDefaultAndroidSmokeScenarios);
    } else if (kAllAndroidScenarios.contains(id)) {
      parsed.add(id);
    } else {
      throw ArgumentError(
        'Unknown E2E scenario "$id". '
        'Valid IDs: default_smoke, all, ${kAllAndroidScenarios.join(', ')}',
      );
    }
  }
  return parsed;
}

/// Builds a populated, deterministic [ProviderContainer] for Android E2E runs.
ProviderContainer createE2eContainer() {
  final initial = GameState.initial(nowUtc: e2eFixedNowUtc, rng: SeededRng(42));
  var wallet = initial.wallet;
  final credited = wallet.credit(
    amount: 750,
    reason: WalletReason.achievement,
    atUtc: e2eFixedNowUtc,
  );
  if (credited is WalletTransactionApplied) {
    wallet = credited.wallet;
  }

  final container = ProviderContainer(
    overrides: [
      gameSessionProvider.overrideWith(GameSession.new),
      clockProvider.overrideWithValue(FakeClock(e2eFixedNowUtc)),
    ],
  );
  container.read(gameSessionProvider.notifier).currentState = initial.copyWith(
    wallet: wallet,
    unlocks: initial.unlocks.copyWith(
      categories: const ['watering', 'nutrients', 'lighting', 'climate'],
    ),
    academyProgress: AcademyProgressState(
      completedUnitIds: const {'U_T1_01', 'U_T1_02'},
    ),
    room: initial.room.copyWith(
      tent: 'grow_tent',
      equipment: EquipmentSetup(
        items: {
          'watering_can': EquipmentItemState(
            id: 'watering_can',
            type: 'watering_can',
            tier: 'basic',
          ),
          'led_lamp': EquipmentItemState(
            id: 'led_lamp',
            type: 'led_lamp',
            tier: 'basic',
            attributes: const {'distanceCentimeters': 30},
          ),
        },
      ),
    ),
    plants: [
      PlantState(
        id: 'plant-1',
        strainId: 'amber_drift',
        phenotype: const {},
        stage: PlantStage.vegetative,
        ageSimSeconds: 86400 * 14,
        size: 0.45,
        moisture: 68,
        nutrients: 72,
        health: 95,
        stress: 8,
        potSizeLiters: 11,
        slotIndex: 0,
        careStats: const {},
      ),
    ],
  );
  return container;
}

/// Wraps [home] in the real [AcademyTheme] + German localization tree.
Widget wrapE2eApp(ProviderContainer container, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AcademyTheme.light(),
        darkTheme: AcademyTheme.dark(),
        themeMode: ThemeMode.light,
        home: home,
      ),
    );

/// Waits for [finder] to appear on an active device/emulator with bounded time.
Future<void> waitForE2eFinder(
  WidgetTester tester,
  Finder finder, {
  int maxAttempts = 80,
}) async {
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 300));
      return;
    }
  }
  throw TestFailure(
    'E2E timed out waiting for ${finder.describeMatch(Plurality.one)}.',
  );
}

bool _surfaceConverted = false;

/// Captures a real Android framebuffer screenshot via `takeScreenshot` and
/// persists the PNG to app-scoped external storage so Firebase Test Lab can
/// pull it via `--directories-to-pull`.
Future<void> takeAndroidScreenshot(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String name,
) async {
  if (!kIsWeb && Platform.isAndroid && !_surfaceConverted) {
    await binding.convertFlutterSurfaceToImage();
    _surfaceConverted = true;
    addTearDown(() => _surfaceConverted = false);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  }
  await tester.pump(const Duration(milliseconds: 150));
  final bytes = await binding.takeScreenshot(name);
  if (!kIsWeb && Platform.isAndroid && bytes.isNotEmpty) {
    try {
      final externalDir = await getExternalStorageDirectory();
      if (externalDir == null) {
        return;
      }
      final safeName = name.replaceAll(RegExp('[^A-Za-z0-9_/-]'), '_');
      final file = File('${externalDir.path}/ftl_screenshots/$safeName.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    } on Object catch (error) {
      debugPrint('FTL screenshot persist skipped for $name: $error');
    }
  }
}

/// Emits a structured JSON marker to test logs so CI builds `report.json`.
void logE2eScenarioResult({
  required String scenarioId,
  required bool passed,
  required int durationMs,
  required List<String> screenshots,
  String? error,
}) {
  final payload = <String, Object?>{
    'scenarioId': scenarioId,
    'passed': passed,
    'durationMs': durationMs,
    'screenshots': screenshots,
    'error': ?error,
  };
  debugPrint('E2E_RESULT_JSON:${jsonEncode(payload)}');
}

/// Locks the Android test activity to landscape orientation (D-023).
Future<void> enforceLandscapeOrientation() async {
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}
