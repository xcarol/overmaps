import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

@immutable
class GeoPolygon {
  final List<LatLng> outerRing;
  final List<List<LatLng>> holes;

  const GeoPolygon({
    required this.outerRing,
    this.holes = const [],
  });
}

@immutable
class GeoBoundary {
  final List<GeoPolygon> polygons;

  const GeoBoundary({required this.polygons});

  const GeoBoundary.empty() : polygons = const [];

  bool get isEmpty => polygons.isEmpty;
  bool get isNotEmpty => polygons.isNotEmpty;

  factory GeoBoundary.fromGeoJson(
    Object? geoJson, {
    double minRingSpan = 0.0,
  }) {
    final polygons = _extractPolygons(geoJson, minRingSpan: minRingSpan);
    if (polygons.isEmpty && minRingSpan > 0.0) {
      return GeoBoundary(
        polygons: _extractPolygons(geoJson, minRingSpan: 0.0),
      );
    }
    return GeoBoundary(polygons: polygons);
  }

  static List<GeoPolygon> _extractPolygons(
    Object? geoJson, {
    required double minRingSpan,
  }) {
    return switch (geoJson) {
      {'type': 'Polygon', 'coordinates': final List<Object?> rings} =>
        _parseSinglePolygon(rings, minRingSpan: minRingSpan),
      {'type': 'MultiPolygon', 'coordinates': final List<Object?> polygons} =>
        _parseMultiPolygon(polygons, minRingSpan: minRingSpan),
      {
        'type': 'GeometryCollection',
        'geometries': final List<Object?> geometries,
      } =>
        [
          for (final geometry in geometries)
            ..._extractPolygons(geometry, minRingSpan: minRingSpan),
        ],
      _ => const [],
    };
  }

  static List<GeoPolygon> _parseSinglePolygon(
    List<Object?> rawRings, {
    required double minRingSpan,
  }) {
    final polygon = _parsePolygonRings(rawRings, minRingSpan: minRingSpan);
    if (polygon == null) return const [];
    return [polygon];
  }

  static List<GeoPolygon> _parseMultiPolygon(
    List<Object?> rawPolygons, {
    required double minRingSpan,
  }) {
    final result = <GeoPolygon>[];
    for (final rawRings in rawPolygons) {
      if (rawRings is! List<Object?>) continue;
      final polygon = _parsePolygonRings(rawRings, minRingSpan: minRingSpan);
      if (polygon != null) result.add(polygon);
    }
    return result;
  }

  static GeoPolygon? _parsePolygonRings(
    List<Object?> rawRings, {
    required double minRingSpan,
  }) {
    if (rawRings.isEmpty) return null;
    final outer = _parseRing(rawRings.first);
    if (outer.isEmpty) return null;
    if (minRingSpan > 0.0 && _ringMaxSpan(outer) < minRingSpan) return null;

    final holes = <List<LatLng>>[];
    for (var i = 1; i < rawRings.length; i++) {
      final hole = _parseRing(rawRings[i]);
      if (hole.isNotEmpty &&
          (minRingSpan <= 0.0 || _ringMaxSpan(hole) >= minRingSpan)) {
        holes.add(hole);
      }
    }
    return GeoPolygon(outerRing: outer, holes: holes);
  }

  static List<LatLng> _parseRing(Object? rawRing) {
    if (rawRing is! List<Object?>) return const [];
    final points = <LatLng>[];
    for (final coord in rawRing) {
      if (coord case [final num lon, final num lat, ...]) {
        points.add(LatLng(lat.toDouble(), lon.toDouble()));
      }
    }
    // Discard degenerate rings collapsed by PostGIS simplification so they do not render as stray dots.
    if (!_hasAtLeastThreeDistinctPoints(points)) return const [];
    return points;
  }

  static const double _distinctCoordEpsilon = 1e-7;

  static bool _hasAtLeastThreeDistinctPoints(List<LatLng> points) {
    if (points.length < 3) return false;
    final first = points.first;
    LatLng? second;
    for (var i = 1; i < points.length; i++) {
      final p = points[i];
      if (_samePoint(p, first)) continue;
      if (second == null) {
        second = p;
      } else if (!_samePoint(p, second)) {
        return true;
      }
    }
    return false;
  }

  static bool _samePoint(LatLng a, LatLng b) =>
      (a.latitude - b.latitude).abs() <= _distinctCoordEpsilon &&
      (a.longitude - b.longitude).abs() <= _distinctCoordEpsilon;

  static double _ringMaxSpan(List<LatLng> points) {
    if (points.isEmpty) return 0.0;
    var minLat = points.first.latitude;
    var maxLat = minLat;
    var minLon = points.first.longitude;
    var maxLon = minLon;
    for (var i = 1; i < points.length; i++) {
      final lat = points[i].latitude;
      final lon = points[i].longitude;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lon < minLon) minLon = lon;
      if (lon > maxLon) maxLon = lon;
    }
    final latSpan = maxLat - minLat;
    final rawLonSpan = maxLon - minLon;
    final lonSpan = rawLonSpan > 180.0 ? 360.0 - rawLonSpan : rawLonSpan;
    return latSpan >= lonSpan ? latSpan : lonSpan;
  }
}

@immutable
class Place {
  final String name;
  final String displayName;
  final double lat;
  final double lon;
  final String placeId;
  final double? bboxSpan;

  const Place({
    required this.name,
    required this.displayName,
    required this.lat,
    required this.lon,
    required this.placeId,
    this.bboxSpan,
  });

  factory Place.fromNominatimJson(Map<String, dynamic> json) {
    final displayName = (json['display_name'] as String?)?.trim() ?? '';
    final rawName = (json['name'] as String?)?.trim();
    final name = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : displayName.split(',').first.trim();

    return Place(
      name: name,
      displayName: displayName,
      lat: _parseCoordinate(json['lat']),
      lon: _parseCoordinate(json['lon']),
      placeId: _extractOsmPlaceId(json),
      bboxSpan: parseBoundingBoxSpan(json['boundingbox']),
    );
  }

  factory Place.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?) ?? '';
    final displayName = (json['display_name'] as String?) ?? name;
    final rawPlaceId = json['place_id'];

    return Place(
      name: name,
      displayName: displayName,
      lat: _parseCoordinate(json['lat']),
      lon: _parseCoordinate(json['lon']),
      placeId: rawPlaceId?.toString() ?? '',
      bboxSpan: _tryParseNonNegativeDouble(json['bbox_span']) ??
          parseBoundingBoxSpan(json['boundingbox']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'display_name': displayName,
      'lat': lat,
      'lon': lon,
      'place_id': placeId,
      if (bboxSpan != null) 'bbox_span': bboxSpan,
    };
  }

  String serialize() => jsonEncode(toJson());

  static Place deserialize(String serializedPlace) {
    final decoded = jsonDecode(serializedPlace);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Serialized Place must be a JSON object.');
    }
    return Place.fromJson(decoded);
  }

  static double? parseBoundingBoxSpan(Object? rawBoundingBox) {
    if (rawBoundingBox
        case [
          final Object? minLatRaw,
          final Object? maxLatRaw,
          final Object? minLonRaw,
          final Object? maxLonRaw,
          ...,
        ]) {
      final minLat = _tryParseDouble(minLatRaw);
      final maxLat = _tryParseDouble(maxLatRaw);
      final minLon = _tryParseDouble(minLonRaw);
      final maxLon = _tryParseDouble(maxLonRaw);
      if (minLat == null ||
          maxLat == null ||
          minLon == null ||
          maxLon == null) {
        return null;
      }
      final latSpan = (maxLat - minLat).abs();
      final rawLonSpan = (maxLon - minLon).abs();
      final lonSpan = rawLonSpan > 180.0 ? 360.0 - rawLonSpan : rawLonSpan;
      return latSpan >= lonSpan ? latSpan : lonSpan;
    }
    return null;
  }

  static double? _tryParseDouble(Object? value) {
    final parsed = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  static double? _tryParseNonNegativeDouble(Object? value) {
    final parsed = _tryParseDouble(value);
    if (parsed == null || parsed < 0.0) return null;
    return parsed;
  }

  static double _parseCoordinate(Object? value) =>
      _tryParseDouble(value) ?? 0.0;

  static String _extractOsmPlaceId(Map<String, dynamic> json) {
    final osmId = json['osm_id'];
    if (osmId == null) {
      return json['place_id']?.toString() ?? '';
    }
    final prefix = switch (json['osm_type']) {
      'node' => 'N',
      'way' => 'W',
      'relation' => 'R',
      _ => '',
    };
    return '$prefix$osmId';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Place &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          displayName == other.displayName &&
          lat == other.lat &&
          lon == other.lon &&
          placeId == other.placeId &&
          bboxSpan == other.bboxSpan;

  @override
  int get hashCode =>
      Object.hash(name, displayName, lat, lon, placeId, bboxSpan);

  @override
  String toString() =>
      'Place(name: $name, placeId: $placeId, lat: $lat, lon: $lon, bboxSpan: $bboxSpan)';
}
