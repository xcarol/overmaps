import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:overmaps/l10n/app_localizations.dart';
import 'package:overmaps/models/place.dart';
import 'package:xml/xml.dart';

class PlacesService {
  Map<String, String> get _headers => kIsWeb
      ? const <String, String>{}
      : const <String, String>{
          'User-Agent': 'Overmaps/1.0 (https://github.com/xcarol/overmaps)',
        };

  void _recordCrashlyticsError(Exception exception) {
    final bool supportsCrashlytics = !kIsWeb &&
        Firebase.apps.isNotEmpty &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (supportsCrashlytics) {
      FirebaseCrashlytics.instance
          .recordFlutterError(FlutterErrorDetails(exception: exception));
    }
  }

  String acceptedLanguages(String currentLocale) {
    final languages = <String>[
      currentLocale,
      for (final locale in AppLocalizations.supportedLocales)
        '${locale.languageCode};q=0.5',
    ];
    return languages.join(',');
  }

  Future<dynamic> searchPlaces(
    String search,
    String currentLocale,
  ) async {
    if (search.trim().isEmpty || search.trim().length < 3) {
      return [];
    }

    final searchPlaceUri = Uri.https(
      'nominatim.openstreetmap.org',
      '/search',
      {
        'format': 'json',
        'accept-language': acceptedLanguages(currentLocale),
        'q': search,
        'limit': '10',
      },
    );
    final response = await http.get(searchPlaceUri, headers: _headers);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      Exception exception = Exception(
        [
          'searchPlaces',
          'Error: ${response.statusCode} for the request of a place search :[${searchPlaceUri.toString()}]',
        ],
      );
      _recordCrashlyticsError(exception);
      throw exception;
    }
  }

  Future<Map<String, dynamic>> getPlaceDetails(
    String osmId,
  ) async {
    final placeDetailsUri = Uri.https(
      'nominatim.openstreetmap.org',
      '/lookup',
      {
        'format': 'json',
        'osm_ids': osmId,
        'polygon_kml': '1',
      },
    );
    final response = await http.get(placeDetailsUri, headers: _headers);

    if (response.statusCode == 200) {
      List places = json.decode(response.body);
      if (places.length == 1) {
        return places.firstOrNull;
      } else {
        return <String, dynamic>{};
      }
    } else {
      Exception exception = Exception(
        [
          'getPlaceDetails',
          'Error: ${response.statusCode} for the request of a place details: [${placeDetailsUri.toString()}]',
        ],
      );
      _recordCrashlyticsError(exception);
      throw exception;
    }
  }

  List<String> getPlacePolygon(
    Map<String, dynamic> poligon,
  ) {
    List<String> polygonCoordinates = [];

    XmlDocument geokml =
        XmlDocument.parse(poligon['geokml'] ?? '<root></root>');

    for (XmlElement element in geokml.findAllElements('coordinates')) {
      polygonCoordinates.add(element.innerText);
    }

    return polygonCoordinates;
  }

  Future<List<String>> getPlaceBoundaryPolygons(
    Place place,
  ) async {
    return getPlacePolygon(await getPlaceDetails(place.placeId));
  }
}
