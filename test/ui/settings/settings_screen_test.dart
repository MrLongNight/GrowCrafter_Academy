import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/config/feature_flags.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('cosmetic IAP section is hidden by default and can be enabled', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(true);
    final timeFactor = ValueNotifier(SpeedFactor.x1);

    Widget buildSettings({bool? showCosmeticIap}) => MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(
        selectedLocale: locale,
        onLocaleChanged: (_) {},
        examsEnabled: examsEnabled,
        onExamsEnabledChanged: (_) {},
        timeFactor: timeFactor,
        onTimeFactorChanged: (_) {},
        onDeleteSave: () async {},
        showCosmeticIap: showCosmeticIap ?? kEnableCosmeticIap,
      ),
    );

    expect(kEnableCosmeticIap, isFalse);
    await tester.pumpWidget(buildSettings());
    expect(
      find.byKey(const Key('settings-cosmetic-iap-section')),
      findsNothing,
    );

    await tester.pumpWidget(buildSettings(showCosmeticIap: true));
    expect(
      find.byKey(const Key('settings-cosmetic-iap-section')),
      findsOneWidget,
    );

    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });

  testWidgets('shows the exam-disabled completion hint and persists changes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(false);
    final timeFactor = ValueNotifier(SpeedFactor.x1);
    SpeedFactor? changedFactor;
    bool? changedValue;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          selectedLocale: locale,
          onLocaleChanged: (_) {},
          examsEnabled: examsEnabled,
          timeFactor: timeFactor,
          onDeleteSave: () async {},
          onTimeFactorChanged: (value) {
            changedFactor = value;
            timeFactor.value = value;
          },
          onExamsEnabledChanged: (value) {
            changedValue = value;
            examsEnabled.value = value;
          },
        ),
      ),
    );

    final germanTile = find.ancestor(
      of: find.text('Deutsch'),
      matching: find.byType(ListTile),
    );
    expect(
      tester
              .getSemantics(germanTile)
              .getSemanticsData()
              .flagsCollection
              .isSelected ==
          Tristate.isTrue,
      isTrue,
    );

    const hint =
        'Wenn deaktiviert, wird ein Kursteil erst abgeschlossen, wenn alle Basisabschnitte geöffnet und als verstanden markiert sind. Bereits freigeschaltete Kategorien bleiben erhalten.';
    expect(find.text(hint), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('settings-exams-enabled')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-exams-enabled')));
    await tester.pump();

    expect(changedValue, isTrue);
    expect(examsEnabled.value, isTrue);
    expect(find.text(hint), findsNothing);

    await tester.tap(find.byKey(const Key('settings-time-factor')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2×').last);
    await tester.pumpAndSettle();
    expect(changedFactor, SpeedFactor.x2);
    expect(timeFactor.value, SpeedFactor.x2);

    semantics.dispose();
    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });
  testWidgets('saved game deletion requires both confirmations', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(true);
    final timeFactor = ValueNotifier(SpeedFactor.x1);
    var deleteCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          selectedLocale: locale,
          onLocaleChanged: (_) {},
          examsEnabled: examsEnabled,
          onExamsEnabledChanged: (_) {},
          timeFactor: timeFactor,
          onTimeFactorChanged: (_) {},
          onDeleteSave: () async {
            deleteCalls++;
          },
        ),
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('settings-delete-save')));
    await tester.tap(find.byKey(const Key('settings-delete-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Spiel starten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(deleteCalls, 0);

    await tester.ensureVisible(find.byKey(const Key('settings-delete-save')));
    await tester.tap(find.byKey(const Key('settings-delete-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Spiel starten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spielstand endgültig löschen'));
    await tester.pumpAndSettle();
    expect(deleteCalls, 1);

    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });

  testWidgets('shows the reviewed legal status and source in settings', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(true);
    final timeFactor = ValueNotifier(SpeedFactor.x1);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          selectedLocale: locale,
          onLocaleChanged: (_) {},
          examsEnabled: examsEnabled,
          onExamsEnabledChanged: (_) {},
          timeFactor: timeFactor,
          onTimeFactorChanged: (_) {},
          onDeleteSave: () async {},
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('settings-legal-status')));
    await tester.tap(find.byKey(const Key('settings-legal-status')));
    await tester.pumpAndSettle();
    expect(find.text('Zuletzt geprüft am 2026-12-10'), findsOneWidget);
    expect(
      find.textContaining('ersetzen keine Rechtsberatung'),
      findsOneWidget,
    );
    expect(
      find.text('https://www.gesetze-im-internet.de/kcang/'),
      findsOneWidget,
    );
    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });
  testWidgets('settings remain reachable with 1.3x text scaling', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(true);
    final timeFactor = ValueNotifier(SpeedFactor.x1);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: SettingsScreen(
          selectedLocale: locale,
          onLocaleChanged: (_) {},
          examsEnabled: examsEnabled,
          onExamsEnabledChanged: (_) {},
          timeFactor: timeFactor,
          onTimeFactorChanged: (_) {},
          onDeleteSave: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Einstellungen'), findsOneWidget);
    final deleteAction = find.byKey(const Key('settings-delete-save'));
    await tester.ensureVisible(deleteAction);
    await tester.pumpAndSettle();
    expect(deleteAction, findsOneWidget);
    expect(tester.takeException(), isNull);

    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });

  testWidgets('shows app version, backup dialog, log export and debug guard', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(true);
    final timeFactor = ValueNotifier(SpeedFactor.x1);
    var logExports = 0;
    var debugOpened = 0;
    String? importedPayload;

    Widget buildApp({required bool debugEnabled}) => MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(
        selectedLocale: locale,
        onLocaleChanged: (_) {},
        examsEnabled: examsEnabled,
        onExamsEnabledChanged: (_) {},
        timeFactor: timeFactor,
        onTimeFactorChanged: (_) {},
        onDeleteSave: () async {},
        appVersion: '1.2.3+9',
        onExportSave: () async => '{"schemaVersion":8}',
        onImportSave: (raw) async {
          if (raw.contains('bad')) return 'Ungültiges JSON';
          importedPayload = raw;
          return null;
        },
        onExportLogs: () async {
          logExports++;
          return '/tmp/growcrafter.log';
        },
        onOpenDebugMenu: () => debugOpened++,
        debugMenuEnabled: debugEnabled,
      ),
    );

    // Release mode: debug menu button must not be rendered.
    await tester.pumpWidget(buildApp(debugEnabled: false));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-debug-menu')), findsNothing);

    final versionTile = find.byKey(const Key('settings-app-version'));
    await tester.ensureVisible(versionTile);
    expect(find.text('1.2.3+9'), findsOneWidget);

    // Log export callback triggers and shows SnackBar.
    final logTile = find.byKey(const Key('settings-export-logs'));
    await tester.ensureVisible(logTile);
    await tester.tap(logTile);
    await tester.pumpAndSettle();
    expect(logExports, 1);
    expect(find.textContaining('/tmp/growcrafter.log'), findsOneWidget);

    // Open backup dialog, export JSON, then test import overwrite confirm + error.
    final backupTile = find.byKey(const Key('settings-backup-open'));
    await tester.ensureVisible(backupTile);
    await tester.tap(backupTile);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('backup-android-auto-backup-note')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('backup-coins-warning')), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup-export-trigger')));
    await tester.pumpAndSettle();
    expect(find.text('{"schemaVersion":8}'), findsOneWidget);

    // Switch to Import tab and verify invalid payload shows error.
    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('backup-import-input')),
      '{"bad":true}',
    );
    await tester.ensureVisible(find.byKey(const Key('backup-import-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-import-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backup-import-confirm-box')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('backup-import-confirm-action')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-import-confirm-action')));
    await tester.pumpAndSettle();
    expect(find.text('Ungültiges JSON'), findsOneWidget);
    expect(importedPayload, isNull);

    // Valid payload succeeds after confirmation.
    await tester.ensureVisible(find.byKey(const Key('backup-import-input')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('backup-import-input')),
      '{"schemaVersion":8}',
    );
    await tester.ensureVisible(find.byKey(const Key('backup-import-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-import-submit')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('backup-import-confirm-action')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-import-confirm-action')));
    await tester.pumpAndSettle();
    expect(importedPayload, '{"schemaVersion":8}');

    // Close dialog and verify debug menu renders when debugEnabled is true.
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildApp(debugEnabled: true));
    await tester.pumpAndSettle();
    final debugTile = find.byKey(const Key('settings-debug-menu'));
    await tester.ensureVisible(debugTile);
    await tester.tap(debugTile);
    await tester.pump();
    expect(debugOpened, 1);

    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });

  testWidgets(
    'exposes independent audio sliders and opt-in reminder controls',
    (tester) async {
      final locale = ValueNotifier<Locale?>(const Locale('de'));
      final examsEnabled = ValueNotifier(true);
      final timeFactor = ValueNotifier(SpeedFactor.x1);
      final musicVol = ValueNotifier(0.6);
      final sfxVol = ValueNotifier(0.8);
      final remindersOn = ValueNotifier(false);
      final reminderInterval = ValueNotifier<int?>(null);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(
            selectedLocale: locale,
            onLocaleChanged: (_) {},
            examsEnabled: examsEnabled,
            onExamsEnabledChanged: (_) {},
            timeFactor: timeFactor,
            onTimeFactorChanged: (_) {},
            onDeleteSave: () async {},
            musicVolume: musicVol,
            sfxVolume: sfxVol,
            onMusicVolumeChanged: (v) => musicVol.value = v,
            onSfxVolumeChanged: (v) => sfxVol.value = v,
            remindersEnabled: remindersOn,
            onRemindersEnabledChanged: (v) => remindersOn.value = v,
            reminderIntervalHours: reminderInterval,
            onReminderIntervalHoursChanged: (h) => reminderInterval.value = h,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Reminder switch starts off and interval selector is hidden.
      final reminderSwitch = find.byKey(
        const Key('settings-reminders-enabled'),
      );
      await tester.ensureVisible(reminderSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(reminderSwitch).value, isFalse);
      expect(
        find.byKey(const Key('settings-reminders-interval')),
        findsNothing,
      );

      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();
      expect(remindersOn.value, isTrue);

      final intervalDropdown = find.byKey(
        const Key('settings-reminders-interval'),
      );
      expect(intervalDropdown, findsOneWidget);
      await tester.ensureVisible(intervalDropdown);
      await tester.tap(intervalDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('12 Std.').last);
      await tester.pumpAndSettle();
      expect(reminderInterval.value, 12);

      // Move music and SFX sliders independently via Slider.onChanged.
      final musicSlider = find.byKey(const Key('settings-music-volume'));
      final sfxSlider = find.byKey(const Key('settings-sfx-volume'));
      await tester.ensureVisible(musicSlider);
      tester.widget<Slider>(musicSlider).onChanged!(0.2);
      tester.widget<Slider>(sfxSlider).onChanged!(0.9);
      await tester.pump();
      expect(musicVol.value, 0.2);
      expect(sfxVol.value, 0.9);

      locale.dispose();
      examsEnabled.dispose();
      timeFactor.dispose();
      musicVol.dispose();
      sfxVol.dispose();
      remindersOn.dispose();
      reminderInterval.dispose();
    },
  );
  testWidgets('exposes system, light and dark appearance preferences', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(true);
    final timeFactor = ValueNotifier(SpeedFactor.x1);
    var preference = AppThemePreference.system;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          selectedLocale: locale,
          onLocaleChanged: (_) {},
          examsEnabled: examsEnabled,
          onExamsEnabledChanged: (_) {},
          timeFactor: timeFactor,
          onTimeFactorChanged: (_) {},
          onDeleteSave: () async {},
          themePreference: preference,
          onThemePreferenceChanged: (value) => preference = value,
        ),
      ),
    );

    final selector = find.byKey(const Key('settings-theme-preference'));
    expect(selector, findsOneWidget);
    expect(
      tester.widget<DropdownButton<AppThemePreference>>(selector).value,
      AppThemePreference.system,
    );
    await tester.tap(selector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dunkel').last);
    await tester.pumpAndSettle();
    expect(preference, AppThemePreference.dark);

    locale.dispose();
    examsEnabled.dispose();
    timeFactor.dispose();
  });

  testWidgets('comic settings layout fits phone and tablet viewports', (
    tester,
  ) async {
    for (final size in [const Size(360, 800), const Size(1280, 720)]) {
      await tester.binding.setSurfaceSize(size);
      final locale = ValueNotifier<Locale?>(const Locale('de'));
      final examsEnabled = ValueNotifier(true);
      final timeFactor = ValueNotifier(SpeedFactor.x1);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(
            selectedLocale: locale,
            onLocaleChanged: (_) {},
            examsEnabled: examsEnabled,
            onExamsEnabledChanged: (_) {},
            timeFactor: timeFactor,
            onTimeFactorChanged: (_) {},
            onDeleteSave: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('settings-content-constraints')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      locale.dispose();
      examsEnabled.dispose();
      timeFactor.dispose();
    }
    await tester.binding.setSurfaceSize(null);
  });
}
