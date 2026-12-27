// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get findPlace => 'Find place...';

  @override
  String get errorSearchPlaces => 'Error retrieving places';

  @override
  String get errorRetrieveBoundaries => 'Error retrieving boundaries';

  @override
  String get retry => 'Retry';

  @override
  String get errorMessageGeneric =>
      'An error occurred. Please try again later.';

  @override
  String get networkErrorMessage =>
      'Unable to connect to the server. Please check your internet connection.';

  @override
  String get emptySearchTitle => 'No results found';

  @override
  String get emptySearchMessage =>
      'Try a different city, region, or country name.';

  @override
  String get searchMinCharsHint =>
      'Type at least 3 characters to search for a place.';

  @override
  String get resetBearingTooltip => 'Reset orientation to north';

  @override
  String get coupledRotationTooltip => 'Coupled rotation of both maps';

  @override
  String get individualRotationTooltip => 'Individual rotation of active map';

  @override
  String get switchActiveMapTooltip => 'Switch active map';

  @override
  String get osmAttribution => '© OpenStreetMap · OpenFreeMap';
}
