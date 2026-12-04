// Cold start, no server.
//
// The smallest end-to-end test that exercises the platform-plugin init path:
// MediaManager().start() (audio_service) and ServerManager().loadServerList()
// (path_provider). With no servers.json and no settings.json on disk — a
// first run — the app should push its one-shot WelcomeScreen, and behind it
// land on the browser's "Welcome to mStream" no-server row, without crashing.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:mstream_music/main.dart' as app;
import 'package:mstream_music/screens/welcome_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // Both files, so this is a first run whatever the install held before:
    // main() loads settings.json, and a settings file from an earlier launch
    // records that the welcome has been shown.
    final dir = await getApplicationDocumentsDirectory();
    for (final name in const ['servers.json', 'settings.json']) {
      final file = File('${dir.path}/$name');
      if (await file.exists()) {
        await file.delete();
      }
    }
  });

  testWidgets(
    'cold start with no server shows the welcome, then the no-server browser',
    (WidgetTester tester) async {
      // main() is void (fire-and-forget); pumpAndSettle waits for the async
      // startup (_startApp) to load state and mount the first frame.
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // A first run opens onto the WelcomeScreen, pushed over the browser.
      // Matched by type: its header is the logo image, not text.
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.text('Add Server'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Underneath is the browser with its own add-server row. It renders
      // localized text (see enum_labels.dart), not the raw DisplayItem strings.
      expect(find.byType(WelcomeScreen), findsNothing);
      expect(find.text('Welcome to mStream'), findsOneWidget);
      expect(find.text('Tap here to add a server'), findsOneWidget);
    },
  );
}
