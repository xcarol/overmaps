import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:overmaps/features/places/models/place.dart';

void main() {
  group('Place', () {
    test('round-trips toJson/fromJson and serialize/deserialize', () {
      const place = Place(
        name: "L'Hospitalet",
        displayName: "L'Hospitalet de Llobregat, \"Catalunya\"",
        lat: 41.35967,
        lon: 2.09969,
        placeId: 'R347949',
      );

      final fromMap = Place.fromJson(place.toJson());
      final fromString = Place.deserialize(place.serialize());

      expect(fromMap, equals(place));
      expect(fromString, equals(place));
      expect(fromString.hashCode, equals(place.hashCode));
    });

    test('reads legacy PlaceAttributes JSON format with string coordinates', () {
      const legacyJson =
          '{"name": "Barcelona", "lat": "41.3828939", "lon": "2.1774322", "place_id": "R347950"}';

      final place = Place.deserialize(legacyJson);

      expect(place.name, 'Barcelona');
      expect(place.displayName, 'Barcelona');
      expect(place.lat, closeTo(41.3828939, 1e-7));
      expect(place.lon, closeTo(2.1774322, 1e-7));
      expect(place.placeId, 'R347950');
    });

    test('fromNominatimJson builds OSM prefixed placeId and falls back to display_name', () {
      final relation = Place.fromNominatimJson({
        'name': 'Barcelona',
        'display_name': 'Barcelona, Catalunya, Espanya',
        'lat': '41.3828939',
        'lon': '2.1774322',
        'osm_type': 'relation',
        'osm_id': 347950,
      });
      final way = Place.fromNominatimJson({
        'display_name': 'Carrer Major, Girona',
        'lat': 41.98,
        'lon': 2.82,
        'osm_type': 'way',
        'osm_id': '1234',
      });
      final node = Place.fromNominatimJson({
        'name': 'Peak',
        'lat': '42.0',
        'lon': '1.0',
        'osm_type': 'node',
        'osm_id': 56,
      });

      expect(relation.placeId, 'R347950');
      expect(way.placeId, 'W1234');
      expect(way.name, 'Carrer Major');
      expect(node.placeId, 'N56');
    });
  });

  group('GeoBoundary.fromGeoJson', () {
    test('parses Polygon with interior hole and optional altitude values', () {
      final boundary = GeoBoundary.fromGeoJson({
        'type': 'Polygon',
        'coordinates': [
          [
            [0.0, 0.0, 10.0],
            [10.0, 0.0],
            [10.0, 10.0],
            [0.0, 10.0],
            [0.0, 0.0],
          ],
          [
            [2.0, 2.0],
            [4.0, 2.0],
            [4.0, 4.0],
            [2.0, 2.0],
          ],
        ],
      });

      expect(boundary.isNotEmpty, isTrue);
      expect(boundary.polygons, hasLength(1));
      expect(boundary.polygons.first.outerRing, hasLength(5));
      expect(
        boundary.polygons.first.outerRing.first,
        equals(const LatLng(0.0, 0.0)),
      );
      expect(boundary.polygons.first.holes, hasLength(1));
      expect(boundary.polygons.first.holes.first, hasLength(4));
      expect(
        boundary.polygons.first.holes.first[1],
        equals(const LatLng(2.0, 4.0)),
      );
    });

    test('parses MultiPolygon with multiple polygons and holes', () {
      final boundary = GeoBoundary.fromGeoJson({
        'type': 'MultiPolygon',
        'coordinates': [
          [
            [
              [1.0, 1.0],
              [5.0, 1.0],
              [5.0, 5.0],
              [1.0, 1.0],
            ],
            [
              [2.0, 2.0],
              [3.0, 2.0],
              [2.0, 3.0],
              [2.0, 2.0],
            ],
          ],
          [
            [
              [10.0, 10.0],
              [12.0, 10.0],
              [12.0, 12.0],
              [10.0, 10.0],
            ],
          ],
        ],
      });

      expect(boundary.polygons, hasLength(2));
      expect(boundary.polygons[0].holes, hasLength(1));
      expect(boundary.polygons[1].holes, isEmpty);
      expect(
        boundary.polygons[1].outerRing.first,
        equals(const LatLng(10.0, 10.0)),
      );
    });

    test('returns empty boundary for unsupported or null GeoJSON', () {
      expect(GeoBoundary.fromGeoJson(null).isEmpty, isTrue);
      expect(
        GeoBoundary.fromGeoJson({
          'type': 'Point',
          'coordinates': [2.17, 41.38],
        }).isEmpty,
        isTrue,
      );
      expect(
        GeoBoundary.fromGeoJson({
          'type': 'LineString',
          'coordinates': [
            [0, 0],
            [1, 1],
          ],
        }).isEmpty,
        isTrue,
      );
    });
  });
}
