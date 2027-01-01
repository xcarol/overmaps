import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:overmaps/features/places/models/place.dart';
import 'package:overmaps/features/places/services/places_service.dart';

void main() {
  const samplePlace = Place(
    name: 'Barcelona',
    displayName: 'Barcelona, Catalunya',
    lat: 41.3828939,
    lon: 2.1774322,
    placeId: 'R347950',
  );

  group('PlacesService.searchPlaces', () {
    test('returns empty list without calling HTTP when query has < 3 chars',
        () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('[]', 200);
      });
      final service = PlacesService(client: client);

      final result = await service.searchPlaces('  ab ', 'ca');

      expect(result, isEmpty);
      expect(calls, 0);
    });

    test('sends Nominatim search query params and User-Agent header', () async {
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode([
            {
              'name': 'Girona',
              'display_name': 'Girona, Catalunya',
              'lat': '41.9794',
              'lon': '2.8214',
              'osm_type': 'relation',
              'osm_id': 345271,
            },
          ]),
          200,
        );
      });
      final service = PlacesService(client: client);

      final results = await service.searchPlaces('  Girona  ', 'ca');

      expect(results, hasLength(1));
      expect(results.first.name, 'Girona');
      expect(results.first.placeId, 'R345271');
      expect(capturedRequest.url.host, 'nominatim.openstreetmap.org');
      expect(capturedRequest.url.path, '/search');
      expect(capturedRequest.url.queryParameters['format'], 'json');
      expect(capturedRequest.url.queryParameters['q'], 'Girona');
      expect(capturedRequest.url.queryParameters['limit'], '10');
      if (!kIsWeb) {
        expect(
          capturedRequest.headers['User-Agent'],
          startsWith('Overmaps/'),
        );
      }
    });

    test('throws on non-200 HTTP response', () async {
      final client = MockClient((_) async => http.Response('Forbidden', 403));
      final service = PlacesService(client: client);

      expect(
        service.searchPlaces('Barcelona', 'en'),
        throwsException,
      );
    });
  });

  group('PlacesService.getPlaceBoundary', () {
    test('returns empty boundary without HTTP call when placeId is empty',
        () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('[]', 200);
      });
      final service = PlacesService(client: client);

      const emptyIdPlace = Place(
        name: 'Nowhere',
        displayName: 'Nowhere',
        lat: 0,
        lon: 0,
        placeId: '',
      );
      final boundary = await service.getPlaceBoundary(emptyIdPlace);

      expect(boundary.isEmpty, isTrue);
      expect(calls, 0);
    });

    test('requests GeoJSON with threshold and caches result in memory',
        () async {
      var calls = 0;
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        calls++;
        capturedRequest = request;
        return http.Response(
          jsonEncode([
            {
              'geojson': {
                'type': 'Polygon',
                'coordinates': [
                  [
                    [2.0, 41.0],
                    [2.2, 41.0],
                    [2.2, 41.5],
                    [2.0, 41.0],
                  ],
                ],
              },
            },
          ]),
          200,
        );
      });
      final service = PlacesService(client: client);

      final first = await service.getPlaceBoundary(samplePlace);
      final second = await service.getPlaceBoundary(samplePlace);

      expect(first.polygons, hasLength(1));
      expect(second.polygons, hasLength(1));
      expect(calls, 1);
      expect(capturedRequest.url.path, '/lookup');
      expect(capturedRequest.url.queryParameters['osm_ids'], 'R347950');
      expect(capturedRequest.url.queryParameters['polygon_geojson'], '1');
      expect(
        capturedRequest.url.queryParameters['polygon_threshold'],
        '0.0005',
      );
      if (!kIsWeb) {
        expect(
          capturedRequest.headers['User-Agent'],
          startsWith('Overmaps/'),
        );
      }
    });

    test('throws on HTTP error without caching the failure', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('Server error', 500);
      });
      final service = PlacesService(client: client);

      await expectLater(
        service.getPlaceBoundary(samplePlace),
        throwsException,
      );
      await expectLater(
        service.getPlaceBoundary(samplePlace),
        throwsException,
      );
      expect(calls, 2);
    });

    test(
        'omits polygon_threshold for small monuments and scales it for countries',
        () async {
      final capturedUrls = <Uri>[];
      final client = MockClient((request) async {
        capturedUrls.add(request.url);
        return http.Response(
          jsonEncode([
            {
              'geojson': {
                'type': 'Polygon',
                'coordinates': [
                  [
                    [2.1740, 41.4032],
                    [2.1748, 41.4032],
                    [2.1748, 41.4040],
                    [2.1740, 41.4032],
                  ],
                ],
              },
            },
          ]),
          200,
        );
      });
      final service = PlacesService(client: client);

      const sagradaFamilia = Place(
        name: 'Basílica de la Sagrada Família',
        displayName: 'Basílica de la Sagrada Família, Barcelona',
        lat: 41.4036,
        lon: 2.1744,
        placeId: 'R9194723',
        bboxSpan: 0.0017,
      );
      const norway = Place(
        name: 'Norge',
        displayName: 'Norge',
        lat: 64.5783,
        lon: 17.8882,
        placeId: 'R2978650',
        bboxSpan: 23.2,
      );

      await service.getPlaceBoundary(sagradaFamilia);
      await service.getPlaceBoundary(norway);

      expect(capturedUrls, hasLength(2));
      expect(
        capturedUrls[0].queryParameters.containsKey('polygon_threshold'),
        isFalse,
      );
      expect(capturedUrls[1].queryParameters['polygon_threshold'], '0.0008');
    });
  });
}
