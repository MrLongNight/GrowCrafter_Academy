import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders the landscape grow-room scene shell', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('DEIN GROW-RAUM'), findsOneWidget);
    expect(find.text('0 Pflanzen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
