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

  factory GeoBoundary.fromGeoJson(Object? geoJson) {
    return switch (geoJson) {
      {'type': 'Polygon', 'coordinates': final List<Object?> rings} =>
        _parseSinglePolygon(rings),
      {'type': 'MultiPolygon', 'coordinates': final List<Object?> polygons} =>
        _parseMultiPolygon(polygons),
      _ => const GeoBoundary.empty(),
    };
  }

  static GeoBoundary _parseSinglePolygon(List<Object?> rawRings) {
    final polygon = _parsePolygonRings(rawRings);
    if (polygon == null) return const GeoBoundary.empty();
    return GeoBoundary(polygons: [polygon]);
  }

  static GeoBoundary _parseMultiPolygon(List<Object?> rawPolygons) {
    final result = <GeoPolygon>[];
    for (final rawRings in rawPolygons) {
      if (rawRings is! List<Object?>) continue;
      final polygon = _parsePolygonRings(rawRings);
      if (polygon != null) result.add(polygon);
    }
    return GeoBoundary(polygons: result);
  }

  static GeoPolygon? _parsePolygonRings(List<Object?> rawRings) {
    if (rawRings.isEmpty) return null;
    final outer = _parseRing(rawRings.first);
    if (outer.isEmpty) return null;

    final holes = <List<LatLng>>[];
    for (var i = 1; i < rawRings.length; i++) {
      final hole = _parseRing(rawRings[i]);
      if (hole.isNotEmpty) holes.add(hole);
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
    return points;
  }
}

@immutable
class Place {
  final String name;
  final String displayName;
  final double lat;
  final double lon;
  final String placeId;

  const Place({
    required this.name,
    required this.displayName,
    required this.lat,
    required this.lon,
    required this.placeId,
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'display_name': displayName,
      'lat': lat,
      'lon': lon,
      'place_id': placeId,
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

  static double _parseCoordinate(Object? value) {
    return switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s) ?? 0.0,
      _ => 0.0,
    };
  }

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
          placeId == other.placeId;

  @override
  int get hashCode => Object.hash(name, displayName, lat, lon, placeId);

  @override
  String toString() =>
      'Place(name: $name, placeId: $placeId, lat: $lat, lon: $lon)';
}
