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
}
