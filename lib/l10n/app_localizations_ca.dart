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
  String get errorSearchPlaces => 'Error obtenint els llocs';

  @override
  String get errorRetrieveBoundaries => 'Error obtenint el contorn';

  @override
  String get retry => 'Torna-ho a provar';

  @override
  String get errorMessageGeneric =>
      'S\'ha produït un error. Torna-ho a provar més tard.';

  @override
  String get networkErrorMessage =>
      'No s\'ha pogut connectar amb el servidor. Comprova la connexió a internet.';

  @override
  String get emptySearchTitle => 'No s\'han trobat resultats';

  @override
  String get emptySearchMessage =>
      'Prova amb un altre nom de ciutat, regió o país.';

  @override
  String get searchMinCharsHint =>
      'Escriu almenys 3 caràcters per cercar un lloc.';

  @override
  String get resetBearingTooltip => 'Restablir orientació al nord';

  @override
  String get coupledRotationTooltip => 'Rotació conjunta dels dos mapes';

  @override
  String get individualRotationTooltip => 'Rotació individual del mapa actiu';

  @override
  String get switchActiveMapTooltip => 'Intercanviar mapa actiu';

  @override
  String get osmAttribution => '© OpenStreetMap · OpenFreeMap';

  @override
  String get mapStyleTooltip => 'Estil del mapa';

  @override
  String get mapLayersTooltip => 'Capes del mapa';

  @override
  String get mapStyleTitle => 'Estil del mapa';

  @override
  String get mapLayersTitle => 'Capes visibles';

  @override
  String get styleDark => 'Fosc';

  @override
  String get styleFiord => 'Fiord';

  @override
  String get stylePositron => 'Positron';

  @override
  String get styleBright => 'Bright';

  @override
  String get styleLiberty => 'Liberty';

  @override
  String get layerStreetNames => 'Noms de carrers';

  @override
  String get layerPlaceNames => 'Toponímia i poblacions';

  @override
  String get layerWaterNames => 'Noms d\'aigua';

  @override
  String get layerPois => 'Punts d\'interès';

  @override
  String get layerBuildings => 'Edificis';

  @override
  String get layerBoundaries => 'Fronteres';

  @override
  String get layerLandcover => 'Coberta natural';

  @override
  String get layerLanduse => 'Ús del sòl';

  @override
  String get layerParks => 'Parcs i espais naturals';

  @override
  String get layerWater => 'Masses d\'aigua';
}
