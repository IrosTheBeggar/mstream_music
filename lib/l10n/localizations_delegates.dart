// Hand-written (NOT gen-l10n output): the delegate list every MaterialApp in
// the app mounts, under one name.
//
// The UI is built on package:material_ui, whose MaterialLocalizations is a
// DIFFERENT type from package:flutter/material's, with its own global
// delegate; cupertino_ui has the same split for the CupertinoLocalizations
// its adaptive widgets read on iOS. Without those delegates material_ui's
// MaterialApp falls back to DefaultMaterialLocalizations — English only — so
// on any other device language every MaterialLocalizations.of(context) lookup
// (the drawer tooltip, TextField, TabBar, dialogs…) threw "No
// MaterialLocalizations found": the release-build grey screen of #169.
//
// Until Flutter 3.50.2 gen-l10n emitted flutter_localizations' delegates (the
// flutter/material types), and this list added the material_ui and
// cupertino_ui ones by hand. From 3.50.2 the generated
// AppLocalizations.localizationsDelegates IS material_ui's own list
// (cupertino_ui + material_ui + widgets), so this is that list. The name
// stays: one list for every MaterialApp to mount, and one place for the fix
// to live should the generator change again. pubspec.yaml's Flutter floor
// keeps an older generator from building this, and
// test/localizations_delegates_test.dart holds the list to every locale.
import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    AppLocalizations.localizationsDelegates;

/// The locales to hand MaterialApp: English first, then the rest in their
/// generated order.
///
/// AppLocalizations.supportedLocales is generated alphabetically (de, en, es,
/// …), and Flutter's locale resolution falls back to the FIRST supported
/// locale when none of the device's languages is supported — so a Dutch or
/// Swedish phone used to get a German UI. English is the source language and
/// the only one every string exists in, so it is the fallback.
final List<Locale> appSupportedLocales = List.unmodifiable(<Locale>[
  const Locale('en'),
  ...AppLocalizations.supportedLocales.where((l) => l.languageCode != 'en'),
]);
