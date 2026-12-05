import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// Localization delegates for the app.
///
/// Same list as [AppLocalizations.localizationsDelegates] since Flutter 3.50.2.
/// Before that, gen-l10n generated the `flutter_localizations` delegates, which
/// do not localize `package:material_ui` / `package:cupertino_ui` widgets.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
