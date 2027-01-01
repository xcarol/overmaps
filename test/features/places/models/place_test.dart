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
        bboxSpan: 0.06,
      );

      final fromMap = Place.fromJson(place.toJson());
      final fromString = Place.deserialize(place.serialize());

      expect(fromMap, equals(place));
      expect(fromString, equals(place));
      expect(fromString.hashCode, equals(place.hashCode));
    });

    test('reads legacy PlaceAttributes JSON format with string coordinates',
        () {
      const legacyJson =
          '{"name": "Barcelona", "lat": "41.3828939", "lon": "2.1774322", "place_id": "R347950"}';

      final place = Place.deserialize(legacyJson);

      expect(place.name, 'Barcelona');
      expect(place.displayName, 'Barcelona');
      expect(place.lat, closeTo(41.3828939, 1e-7));
      expect(place.lon, closeTo(2.1774322, 1e-7));
      expect(place.placeId, 'R347950');
    });

    test(
        'fromNominatimJson builds OSM prefixed placeId and falls back to display_name',
        () {
      final relation = Place.fromNominatimJson({
        'name': 'Barcelona',
        'display_name': 'Barcelona, Catalunya, Espanya',
        'lat': '41.3828939',
        'lon': '2.1774322',
        'osm_type': 'relation',
        'osm_id': 347950,
        'boundingbox': ['41.3200040', '41.4695761', '2.0523333', '2.2280099'],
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
      expect(relation.bboxSpan, closeTo(0.1756766, 1e-6));
      expect(way.placeId, 'W1234');
      expect(way.bboxSpan, isNull);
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

    test('parses GeometryCollection and filters degenerate or sub-span rings',
        () {
      final boundary = GeoBoundary.fromGeoJson(
        {
          'type': 'GeometryCollection',
          'geometries': [
            {
              'type': 'Point',
              'coordinates': [2.1744, 41.4036],
            },
            {
              'type': 'Polygon',
              'coordinates': [
                [
                  [2.0, 41.0],
                  [2.5, 41.0],
                  [2.5, 41.5],
                  [2.0, 41.0],
                ],
                // Degenerate collapsed hole (< 3 distinct vertices)
                [
                  [2.1, 41.1],
                  [2.1, 41.1],
                  [2.1, 41.1],
                ],
              ],
            },
            // Micro-islet smaller than minRingSpan
            {
              'type': 'Polygon',
              'coordinates': [
                [
                  [3.0, 42.0],
                  [3.0001, 42.0],
                  [3.0001, 42.0001],
                  [3.0, 42.0],
                ],
              ],
            },
          ],
        },
        minRingSpan: 0.001,
      );

      expect(boundary.polygons, hasLength(1));
      expect(boundary.polygons.first.holes, isEmpty);
    });
  });
}
