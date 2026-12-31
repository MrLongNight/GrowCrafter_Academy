import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/academy/academy_screen.dart';
import 'package:growcrafter_academy/ui/events/death_report_dialog.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:growcrafter_academy/ui/harvest/harvest_screen.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:growcrafter_academy/ui/journal/journal_screen.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

double _channelLuminance(double channel) => channel <= 0.03928
    ? channel / 12.92
    : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

double _relativeLuminance(Color color) =>
    0.2126 * _channelLuminance(color.r) +
    0.7152 * _channelLuminance(color.g) +
    0.0722 * _channelLuminance(color.b);

Color _compositeOver(Color fg, Color bg) {
  final a = fg.a;
  return Color.from(
    alpha: 1,
    red: fg.r * a + bg.r * (1 - a),
    green: fg.g * a + bg.g * (1 - a),
    blue: fg.b * a + bg.b * (1 - a),
  );
}

double _contrastRatio(Color fg, Color bg) {
  final solidFg = _compositeOver(fg, bg);
  final l1 = _relativeLuminance(solidFg);
  final l2 = _relativeLuminance(bg);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  final nowUtc = DateTime.utc(2026, 12, 16, 10);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString('game_assets/runtime/manifest.json');
    await rootBundle.loadString(
      'game_assets/scenes/S10_entsorgung/S10_processed_index.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/growshop_catalog.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/growshop_equipment_mapping.json',
    );
    await rootBundle.loadString(
      'game_assets/sprites/equipment/equipment_frames_index.json',
    );
    await rootBundle.loadString('game_assets/runtime/data/starter_setup.json');
    await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_catalog.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_strain_mapping.json',
    );
    await rootBundle.loadString('game_assets/runtime/data/skill_tree.json');
  });

  ProviderContainer seededContainer() {
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
    );
    final base = GameState.initial(nowUtc: nowUtc, rng: SeededRng(42));
    final journal = GrowJournal(growId: 'grow-a11y').appendSample(
      JournalSample(
        timeSeconds: 600,
        moisturePercent: 60,
        temperatureCelsius: 23,
        humidityPercent: 55,
        stressPercent: 10,
      ),
    );
    container.read(gameSessionProvider.notifier).currentState = base.copyWith(
      plants: [
        PlantState(
          id: 'plant-a11y',
          strainId: 'amber_drift',
          phenotype: const {},
          stage: PlantStage.vegetative,
          ageSimSeconds: 86400,
          size: 0.3,
          moisture: 62,
          nutrients: 55,
          health: 95,
          stress: 12,
          potSizeLiters: 11,
          slotIndex: 0,
          careStats: const {},
        ),
      ],
      journal: [journal.toJson()],
    );
    return container;
  }

  Widget wrapCompactScaled(Widget child, {ProviderContainer? container}) {
    final app = MaterialApp(
      theme: AcademyTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('de'),
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: widget!,
      ),
      home: child,
    );
    return container == null
        ? app
        : UncontrolledProviderScope(container: container, child: app);
  }

  Future<void> setCompactLandscapeViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpAfterAssets(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    // Shop scenes may keep equipment-frame animations scheduled even when
    // their scene animation is disabled; advance a bounded frame instead.
    await tester.pump(const Duration(milliseconds: 250));
  }

  test(
    'AcademyTheme and GrowRoom dark palette meet WCAG AA >= 4.5:1 contrast',
    () {
      final theme = AcademyTheme.light();
      final scheme = theme.colorScheme;
      final scaffoldBg = theme.scaffoldBackgroundColor;

      expect(
        _contrastRatio(scheme.primary, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.primary, scaffoldBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.secondary, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onSecondary, scheme.secondary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.tertiary, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.tertiary, scaffoldBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onTertiary, scheme.tertiary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AcademyTheme.outline, AcademyTheme.wallBeige),
        greaterThanOrEqualTo(4.5),
      );

      const cardBg = Color(0xFF1D302A);
      const plantCardBg = Color(0xFF263B34);
      expect(_contrastRatio(Colors.white, cardBg), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(Colors.white70, cardBg), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(Colors.white60, cardBg), greaterThanOrEqualTo(4.5));
      expect(
        _contrastRatio(const Color(0xFFB5D9C2), cardBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(const Color(0xFFFFD98A), plantCardBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(const Color(0xFFE7A16B), plantCardBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(const Color(0xFF8DC9A0), plantCardBg),
        greaterThanOrEqualTo(4.5),
      );
    },
  );

  testWidgets(
    'HomeScreen, JournalScreen, HarvestScreen & GrowRoomScreen render cleanly at 1.3x scale on 640x360',
    (tester) async {
      await setCompactLandscapeViewport(tester);
      final container = seededContainer();
      addTearDown(container.dispose);

      // HomeScreen
      await tester.pumpWidget(
        wrapCompactScaled(
          HomeScreen(onOpenSettings: (_) {}, onOpenGame: (_) {}),
          container: container,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // JournalScreen
      await tester.pumpWidget(
        wrapCompactScaled(JournalScreen(onBack: () {}), container: container),
      );
      await tester.pumpAndSettle();
      expect(find.byType(JournalScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // HarvestScreen
      await tester.pumpWidget(
        wrapCompactScaled(HarvestScreen(onBack: () {}), container: container),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HarvestScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // GrowRoomScreen (Flame GameWidget ticks continuously: avoid pumpAndSettle)
      await tester.pumpWidget(
        wrapCompactScaled(const GrowRoomScreen(), container: container),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(GrowRoomScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'DmiGrowshopScreen & SeedshopScreen pass 1.3x compact audit and enforce >=48 dp stage hotspots',
    (tester) async {
      await setCompactLandscapeViewport(tester);
      final semantics = tester.ensureSemantics();

      final container = seededContainer();
      addTearDown(container.dispose);

      // DmiGrowshopScreen + S01 stage
      await tester.pumpWidget(
        wrapCompactScaled(
          DmiGrowshopScreen(
            onBack: () {},
            onOpenSeedshop: () {},
            animateScene: false,
          ),
          container: container,
        ),
      );
      await pumpAfterAssets(tester);

      for (final key in const [
        ValueKey<String>('walker-hotspot-growshop-demo-tent'),
        ValueKey<String>('walker-hotspot-s01-hotspot-terminal'),
        ValueKey<String>('walker-hotspot-growshop-seedshop-door'),
      ]) {
        final size = tester.getSize(find.byKey(key));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      expect(find.bySemanticsLabel('Growshop Bestellterminal'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // SeedshopScreen + S02 stage
      await tester.pumpWidget(
        wrapCompactScaled(
          SeedshopScreen(onBack: () {}, animateScene: false),
          container: container,
        ),
      );
      await pumpAfterAssets(tester);

      final s02Size = tester.getSize(
        find.byKey(const ValueKey<String>('walker-hotspot-seedshop-counter')),
      );
      expect(s02Size.width, greaterThanOrEqualTo(48));
      expect(s02Size.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets(
    'AcademyScreen, SettingsScreen & DeathReportDialog pass 1.3x scale on 640x360',
    (tester) async {
      await setCompactLandscapeViewport(tester);
      final container = seededContainer();
      addTearDown(container.dispose);

      // AcademyScreen
      await tester.pumpWidget(
        wrapCompactScaled(AcademyScreen(onBack: () {}), container: container),
      );
      await pumpAfterAssets(tester);
      expect(find.byType(AcademyScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // SettingsScreen with audio + reminders
      final locale = ValueNotifier<Locale?>(const Locale('de'));
      final exams = ValueNotifier(true);
      final factor = ValueNotifier(SpeedFactor.x1);
      final music = ValueNotifier(0.6);
      final sfx = ValueNotifier(0.8);
      final reminders = ValueNotifier(true);
      final interval = ValueNotifier<int?>(24);
      addTearDown(() {
        locale.dispose();
        exams.dispose();
        factor.dispose();
        music.dispose();
        sfx.dispose();
        reminders.dispose();
        interval.dispose();
      });

      await tester.pumpWidget(
        wrapCompactScaled(
          SettingsScreen(
            selectedLocale: locale,
            onLocaleChanged: (_) {},
            examsEnabled: exams,
            onExamsEnabledChanged: (_) {},
            timeFactor: factor,
            onTimeFactorChanged: (_) {},
            onDeleteSave: () async {},
            musicVolume: music,
            sfxVolume: sfx,
            onMusicVolumeChanged: (_) {},
            onSfxVolumeChanged: (_) {},
            remindersEnabled: reminders,
            onRemindersEnabledChanged: (_) {},
            reminderIntervalHours: interval,
            onReminderIntervalHoursChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('settings-reminders-interval')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // DeathReportDialog with timeline + legend
      final report = DeathReport.create(
        event: const PlantDied(
          cause: PlantDeathCause.mold,
          contributingFactors: ['moldPressure'],
        ),
        deathTimeSeconds: 900,
        timeline: [
          DeathTimelinePoint(
            timeSeconds: 600,
            moisturePercent: 50,
            temperatureCelsius: 24,
            humidityPercent: 80,
            stressPercent: 25,
          ),
          DeathTimelinePoint(
            timeSeconds: 900,
            moisturePercent: 55,
            temperatureCelsius: 25,
            humidityPercent: 85,
            stressPercent: 40,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapCompactScaled(
          Scaffold(
            body: Center(
              child: DeathReportDialog(
                report: report,
                onOpenLearningContent: (_) {},
                onNewGrow: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Feuchte'), findsOneWidget);
      expect(find.text('Temperatur'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
