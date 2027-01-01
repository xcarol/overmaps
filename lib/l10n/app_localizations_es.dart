// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get findPlace => 'Busca un lugar...';

  @override
  String get errorSearchPlaces => 'Error obteniendo los lugares';

  @override
  String get errorRetrieveBoundaries => 'Error obteniendo el contorno';

  @override
  String get retry => 'Reintentar';

  @override
  String get errorMessageGeneric =>
      'Se ha producido un error. Inténtalo de nuevo más tarde.';

  @override
  String get networkErrorMessage =>
      'No se pudo conectar con el servidor. Comprueba tu conexión a internet.';

  @override
  String get emptySearchTitle => 'No se encontraron resultados';

  @override
  String get emptySearchMessage =>
      'Prueba con otro nombre de ciudad, región o país.';

  @override
  String get searchMinCharsHint =>
      'Escribe al menos 3 caracteres para buscar un lugar.';

  @override
  String get resetBearingTooltip => 'Restablecer orientación al norte';

  @override
  String get coupledRotationTooltip => 'Rotación conjunta de ambos mapas';

  @override
  String get individualRotationTooltip => 'Rotación individual del mapa activo';

  @override
  String get switchActiveMapTooltip => 'Intercambiar mapa activo';

  @override
  String get osmAttribution => '© OpenStreetMap · OpenFreeMap';

  @override
  String get mapStyleTooltip => 'Estilo del mapa';

  @override
  String get mapLayersTooltip => 'Capas del mapa';

  @override
  String get mapStyleTitle => 'Estilo del mapa';

  @override
  String get mapLayersTitle => 'Capas visibles';

  @override
  String get styleDark => 'Oscuro';

  @override
  String get styleFiord => 'Fiord';

  @override
  String get stylePositron => 'Positron';

  @override
  String get styleBright => 'Bright';

  @override
  String get styleLiberty => 'Liberty';

  @override
  String get layerStreetNames => 'Nombres de calles';

  @override
  String get layerPlaceNames => 'Toponimia y poblaciones';

  @override
  String get layerWaterNames => 'Nombres de agua';

  @override
  String get layerPois => 'Puntos de interés';

  @override
  String get layerBuildings => 'Edificios';

  @override
  String get layerBoundaries => 'Fronteras';

  @override
  String get layerLandcover => 'Cubierta natural';

  @override
  String get layerLanduse => 'Uso del suelo';

  @override
  String get layerParks => 'Parques y espacios naturales';

  @override
  String get layerWater => 'Masas de agua';
}
