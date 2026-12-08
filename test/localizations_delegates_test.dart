// Regression test for #169 (grey screen on any non-English device language).
//
// The UI is built on package:material_ui, whose MaterialLocalizations is a
// different type from package:flutter/material's. Without material_ui's and
// cupertino_ui's own global delegates its widgets are left with English-only
// DefaultMaterialLocalizations — every lookup on a German/French/… device
// threw, and in release the screen became the grey ErrorWidget.
//
// Until Flutter 3.50.2 the generated AppLocalizations.localizationsDelegates
// carried only flutter_localizations' delegates (the flutter/material type),
// and appLocalizationsDelegates added the right ones by hand. From 3.50.2
// gen-l10n emits material_ui's delegate list itself, and
// appLocalizationsDelegates is that generated list. These tests hold it to
// that: if the generator stops emitting those delegates, they fail before a
// release does.
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mstream_music/l10n/app_localizations.dart';
import 'package:mstream_music/l10n/localizations_delegates.dart';

void main() {
  // The same lookups the real screens make: the drawer tooltip (main.dart),
  // what TextField / TabBar / dialogs read internally, and the app's own
  // strings — rendered so a failure surfaces as a build exception.
  Widget probe(Locale locale, List<LocalizationsDelegate<dynamic>> delegates) =>
      MaterialApp(
        locale: locale,
        localizationsDelegates: delegates,
        // English first, so an unsupported device language falls back to English.
        supportedLocales: appSupportedLocales,
        home: Builder(
          builder: (context) => Text(
            '${MaterialLocalizations.of(context).openAppDrawerTooltip}|'
            '${CupertinoLocalizations.of(context).pasteButtonLabel}|'
            '${AppLocalizations.of(context).addServerTitle}',
          ),
        ),
      );

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('material_ui + cupertino_ui localizations resolve for $locale',
        (tester) async {
      await tester.pumpWidget(probe(locale, appLocalizationsDelegates));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Text), findsOneWidget);
    });
  }

  testWidgets('a non-English locale gets translated material strings',
      (tester) async {
    await tester.pumpWidget(probe(const Locale('de'), appLocalizationsDelegates));
    await tester.pumpAndSettle();
    final tooltip = tester.widget<Text>(find.byType(Text)).data!.split('|').first;
    expect(tooltip, isNotEmpty);
    expect(tooltip, isNot('Open navigation menu'));
  });

  test('the generated list carries the material_ui and cupertino_ui delegates',
      () {
    // What appLocalizationsDelegates added by hand before Flutter 3.50.2.
    expect(
        AppLocalizations.localizationsDelegates,
        containsAll(<LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ]));
    expect(appLocalizationsDelegates,
        same(AppLocalizations.localizationsDelegates));
  });

  testWidgets('the generated list alone is enough for a non-English locale',
      (tester) async {
    // It was not before Flutter 3.50.2: this probe threw "No
    // MaterialLocalizations found". A failure here means the generator has
    // dropped material_ui's delegates again, and appLocalizationsDelegates
    // has to add them back.
    await tester.pumpWidget(
        probe(const Locale('de'), AppLocalizations.localizationsDelegates));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final tooltip = tester.widget<Text>(find.byType(Text)).data!.split('|').first;
    expect(tooltip, isNotEmpty);
    expect(tooltip, isNot('Open navigation menu'));
  });
}
