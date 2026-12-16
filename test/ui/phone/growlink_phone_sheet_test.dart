import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/ui/phone/growlink_phone_sheet.dart';

void main() {
  testWidgets('shows manual inspection when no remote device is installed', (tester) async {
    final capabilities = SmartMonitorCapabilities.fromJson({'products': []});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: GrowLinkPhoneSheet(
      equipment: const {}, capabilities: capabilities, config: SmartMonitorConfig.empty,
      onConfigChanged: (_) {}, onManualReminder: (_) async => true, onEnableSmartAlerts: () async => true,
    ))));
    expect(find.byKey(const Key('growlink-no-sensor')), findsOneWidget);
    expect(find.text('Kein Funksensor / Smart-Controller gekoppelt'), findsOneWidget);
  });
}
