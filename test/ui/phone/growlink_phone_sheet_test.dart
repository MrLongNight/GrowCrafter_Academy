import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/phone/growlink_phone_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows manual inspection when no remote device is installed', (
    tester,
  ) async {
    final capabilities = SmartMonitorCapabilities.fromJson({'products': []});
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GrowLinkPhoneSheet(
            equipment: const {},
            capabilities: capabilities,
            config: SmartMonitorConfig.empty,
            onConfigChanged: (_) {},
            onManualReminder: (_) async => true,
            onEnableSmartAlerts: () async => true,
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('growlink-no-sensor')), findsOneWidget);
    expect(
      find.text('Kein Funksensor oder Smart-Controller gekoppelt'),
      findsOneWidget,
    );
  });

  testWidgets(
    'exposes only the channels supported by installed remote hardware',
    (tester) async {
      final capabilities = SmartMonitorCapabilities.fromJson({
        'products': [
          {
            'product_id': 'remote_sensor',
            'remote_telemetry': true,
            'remote_channels': ['temperatureCelsius'],
            'alarm_channels': ['tempHigh'],
          },
        ],
      });
      var permissionAsked = false;
      SmartMonitorConfig? changed;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: GrowLinkPhoneSheet(
              equipment: const {
                'remote_sensor': {
                  'id': 'remote_sensor',
                  'type': 'sensor',
                  'tier': 't1',
                  'attributes': <String, Object?>{},
                },
              },
              capabilities: capabilities,
              config: SmartMonitorConfig.empty,
              remoteReadings: const {'temperatureCelsius': 24},
              onConfigChanged: (value) => changed = value,
              onManualReminder: (_) async => true,
              onEnableSmartAlerts: () async {
                permissionAsked = true;
                return true;
              },
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('growlink-no-sensor')), findsNothing);
      expect(find.byKey(const Key('growlink-alarm-tempHigh')), findsOneWidget);
      expect(find.text('temperatureCelsius'), findsOneWidget);
      await tester.tap(find.byKey(const Key('growlink-alarm-tempHigh')));
      await tester.pumpAndSettle();
      expect(permissionAsked, isTrue);
      expect(changed?.rules.single.enabled, isTrue);
    },
  );
}
