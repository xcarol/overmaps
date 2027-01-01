import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @findPlace.
  ///
  /// In en, this message translates to:
  /// **'Find place...'**
  String get findPlace;

  /// No description provided for @errorSearchPlaces.
  ///
  /// In en, this message translates to:
  /// **'Error retrieving places'**
  String get errorSearchPlaces;

  /// No description provided for @errorRetrieveBoundaries.
  ///
  /// In en, this message translates to:
  /// **'Error retrieving boundaries'**
  String get errorRetrieveBoundaries;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorMessageGeneric.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again later.'**
  String get errorMessageGeneric;

  /// No description provided for @networkErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server. Please check your internet connection.'**
  String get networkErrorMessage;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different city, region, or country name.'**
  String get emptySearchMessage;

  /// No description provided for @searchMinCharsHint.
  ///
  /// In en, this message translates to:
  /// **'Type at least 3 characters to search for a place.'**
  String get searchMinCharsHint;

  /// No description provided for @resetBearingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reset orientation to north'**
  String get resetBearingTooltip;

  /// No description provided for @coupledRotationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Coupled rotation of both maps'**
  String get coupledRotationTooltip;

  /// No description provided for @individualRotationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Individual rotation of active map'**
  String get individualRotationTooltip;

  /// No description provided for @switchActiveMapTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch active map'**
  String get switchActiveMapTooltip;

  /// No description provided for @osmAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap · OpenFreeMap'**
  String get osmAttribution;

  /// No description provided for @mapStyleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Map style'**
  String get mapStyleTooltip;

  /// No description provided for @mapLayersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Map layers'**
  String get mapLayersTooltip;

  /// No description provided for @mapStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Map style'**
  String get mapStyleTitle;

  /// No description provided for @mapLayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Visible layers'**
  String get mapLayersTitle;

  /// No description provided for @styleDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get styleDark;

  /// No description provided for @styleFiord.
  ///
  /// In en, this message translates to:
  /// **'Fiord'**
  String get styleFiord;

  /// No description provided for @stylePositron.
  ///
  /// In en, this message translates to:
  /// **'Positron'**
  String get stylePositron;

  /// No description provided for @styleBright.
  ///
  /// In en, this message translates to:
  /// **'Bright'**
  String get styleBright;

  /// No description provided for @styleLiberty.
  ///
  /// In en, this message translates to:
  /// **'Liberty'**
  String get styleLiberty;

  /// No description provided for @layerStreetNames.
  ///
  /// In en, this message translates to:
  /// **'Street names'**
  String get layerStreetNames;

  /// No description provided for @layerPlaceNames.
  ///
  /// In en, this message translates to:
  /// **'Place names'**
  String get layerPlaceNames;

  /// No description provided for @layerWaterNames.
  ///
  /// In en, this message translates to:
  /// **'Water names'**
  String get layerWaterNames;

  /// No description provided for @layerPois.
  ///
  /// In en, this message translates to:
  /// **'Points of interest'**
  String get layerPois;

  /// No description provided for @layerBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get layerBuildings;

  /// No description provided for @layerBoundaries.
  ///
  /// In en, this message translates to:
  /// **'Boundaries'**
  String get layerBoundaries;

  /// No description provided for @layerLandcover.
  ///
  /// In en, this message translates to:
  /// **'Land cover'**
  String get layerLandcover;

  /// No description provided for @layerLanduse.
  ///
  /// In en, this message translates to:
  /// **'Land use'**
  String get layerLanduse;

  /// No description provided for @layerParks.
  ///
  /// In en, this message translates to:
  /// **'Parks and nature areas'**
  String get layerParks;

  /// No description provided for @layerWater.
  ///
  /// In en, this message translates to:
  /// **'Water bodies'**
  String get layerWater;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
