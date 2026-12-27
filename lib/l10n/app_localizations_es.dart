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
  String get errorSearchPlaces => '\'Error obteniendo los lugres!\'';

  @override
  String get errorRetrieveBoundaries => '\'Error obteniendo el contorno!\'';
}
