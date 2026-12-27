// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get findPlace => 'Cerca un lloc...';

  @override
  String get errorSearchPlaces => '\'Error obtenint els llocs!\'';

  @override
  String get errorRetrieveBoundaries => '\'Error obtenint el contorn!\'';
}
