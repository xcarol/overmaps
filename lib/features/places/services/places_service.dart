import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:overmaps/core/services/error_service.dart';
import 'package:overmaps/features/places/models/place.dart';
import 'package:overmaps/l10n/app_localizations.dart';

class PlacesService {
  static const int _maxCacheEntries = 50;
  static const Duration _requestTimeout = Duration(seconds: 12);
  static const String _userAgent =
      'Overmaps/1.0 (https://github.com/xcarol/overmaps)';
  static const double _noSimplificationMaxSpanDegrees = 0.25;
  static const double _defaultUnknownSpanThreshold = 0.0005;

  static final LinkedHashMap<String, GeoBoundary> _sharedBoundaryCache =
      LinkedHashMap<String, GeoBoundary>();

  final http.Client _client;
  final bool _ownsClient;
  final LinkedHashMap<String, GeoBoundary> _boundaryCache;

  PlacesService({
    http.Client? client,
    LinkedHashMap<String, GeoBoundary>? boundaryCache,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _boundaryCache = boundaryCache ??
            (client == null
                ? _sharedBoundaryCache
                : LinkedHashMap<String, GeoBoundary>());

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  Map<String, String> _headers([String? currentLocale]) {
    if (kIsWeb) {
      return const {'Accept': 'application/json'};
    }
    return {
      'User-Agent': _userAgent,
      'Accept': 'application/json',
      if (currentLocale != null && currentLocale.isNotEmpty)
        'Accept-Language': acceptedLanguages(currentLocale),
    };
  }

  String acceptedLanguages(String currentLocale) {
    final languages = <String>[
      currentLocale,
      for (final locale in AppLocalizations.supportedLocales)
        '${locale.languageCode};q=0.5',
    ];
    return languages.join(',');
  }

  Future<List<Place>> searchPlaces(
    String search,
    String currentLocale,
  ) async {
    final trimmed = search.trim();
    if (trimmed.length < 3) {
      return const <Place>[];
    }

    final searchPlaceUri = Uri.https(
      'nominatim.openstreetmap.org',
      '/search',
      {
        'format': 'json',
        'accept-language': acceptedLanguages(currentLocale),
        'q': trimmed,
        'limit': '10',
      },
    );

    try {
      final response = await _client
          .get(searchPlaceUri, headers: _headers(currentLocale))
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw Exception(
          'searchPlaces HTTP ${response.statusCode} for [$searchPlaceUri]',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List<Object?>) {
        throw const FormatException('Expected JSON array from Nominatim.');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Place.fromNominatimJson)
          .toList();
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        userMessage: 'searchPlaces failed',
      );
      rethrow;
    }
  }

  Future<GeoBoundary> getPlaceBoundary(Place place) async {
    final osmId = place.placeId;
    if (osmId.isEmpty) {
      return const GeoBoundary.empty();
    }

    final cached = _boundaryCache.remove(osmId);
    if (cached != null) {
      // Re-insert at the end to mark this entry as most recently used.
      _boundaryCache[osmId] = cached;
      return cached;
    }

    final threshold = polygonThresholdFor(place);
    final placeDetailsUri = Uri.https(
      'nominatim.openstreetmap.org',
      '/lookup',
      {
        'format': 'json',
        'osm_ids': osmId,
        'polygon_geojson': '1',
        if (threshold != null) 'polygon_threshold': _formatThreshold(threshold),
      },
    );

    try {
      final response = await _client
          .get(placeDetailsUri, headers: _headers())
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw Exception(
          'getPlaceBoundary HTTP ${response.statusCode} for [$placeDetailsUri]',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List<Object?> || decoded.isEmpty) {
        return const GeoBoundary.empty();
      }

      final first = decoded.first;
      if (first is! Map<String, dynamic>) {
        return const GeoBoundary.empty();
      }

      final boundary = GeoBoundary.fromGeoJson(
        first['geojson'],
        minRingSpan: (threshold ?? 0.0) * 0.5,
      );
      _cacheBoundary(osmId, boundary);
      return boundary;
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        userMessage: 'getPlaceBoundary failed',
      );
      rethrow;
    }
  }

  static double? polygonThresholdFor(Place place) {
    final id = place.placeId;
    // OSM ways and nodes contain at most 2,000 nodes by protocol specification, so never simplify them.
    if (id.startsWith('W') || id.startsWith('N')) {
      return null;
    }
    final span = place.bboxSpan;
    if (span == null) {
      return _defaultUnknownSpanThreshold;
    }
    return polygonThresholdForSpan(span);
  }

  static double? polygonThresholdForSpan(double spanDegrees) {
    if (spanDegrees < _noSimplificationMaxSpanDegrees) {
      return null;
    }
    return (spanDegrees / 8000.0).clamp(0.00005, 0.0008);
  }

  static String _formatThreshold(double threshold) {
    final fixed = threshold.toStringAsFixed(6);
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  void _cacheBoundary(String osmId, GeoBoundary boundary) {
    if (_boundaryCache.length >= _maxCacheEntries) {
      _boundaryCache.remove(_boundaryCache.keys.first);
    }
    _boundaryCache[osmId] = boundary;
  }
}
