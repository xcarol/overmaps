import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:overmaps/core/services/preferences_service.dart';
import 'package:overmaps/features/map_overlay/models/map_camera_state.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';
import 'package:overmaps/features/places/services/places_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StackedMapsModel model;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesService().init(force: true);
    final placesService = PlacesService(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    model = StackedMapsModel(placesService: placesService)..init();
  });

  tearDown(() {
    model.dispose();
  });

  group('StackedMapsModel.normalizeBearing', () {
    test('normalizes arbitrary angles into [-180, 180]', () {
      expect(StackedMapsModel.normalizeBearing(0), 0.0);
      expect(StackedMapsModel.normalizeBearing(-0.0), 0.0);
      expect(StackedMapsModel.normalizeBearing(180), 180.0);
      expect(StackedMapsModel.normalizeBearing(-180), -180.0);
      expect(StackedMapsModel.normalizeBearing(190), -170.0);
      expect(StackedMapsModel.normalizeBearing(-190), 170.0);
      expect(StackedMapsModel.normalizeBearing(540), 180.0);
      expect(StackedMapsModel.normalizeBearing(-360), 0.0);
    });
  });

  group('Dual rotation', () {
    test('gesture rotates only front map and creates relative delta', () {
      model.updateActiveMapBearingFromGesture(35.0);

      expect(model.frontBearing, 35.0);
      expect(model.backBearing, 0.0);
      expect(model.relativeBearingDelta, 35.0);
    });

    test('coupled slider preserves delta including wrap-around at ±180°', () {
      model.updateActiveMapBearingFromGesture(170.0);
      expect(model.backBearing, 0.0);
      expect(model.relativeBearingDelta, 170.0);

      model.updateBearingFromSlider(-170.0);
      expect(model.frontBearing, -170.0);
      expect(model.backBearing, 20.0);
      expect(model.relativeBearingDelta, 170.0);

      model.updateBearingFromSlider(150.0);
      expect(model.frontBearing, 150.0);
      expect(model.backBearing, -20.0);
      expect(model.relativeBearingDelta, 170.0);
    });

    test('uncoupled slider rotates only front map', () {
      model.setRotationCoupled(false);
      model.updateBearingFromSlider(45.0);

      expect(model.frontBearing, 45.0);
      expect(model.backBearing, 0.0);
      expect(model.relativeBearingDelta, 45.0);
    });

    test('resetBearings zeroes both maps and increments camera revisions', () {
      model.updateActiveMapBearingFromGesture(30.0);
      model.updateBearingFromSlider(70.0);
      final frontRev = model.frontCameraRevision;
      final backRev = model.backCameraRevision;

      model.resetBearings();

      expect(model.frontBearing, 0.0);
      expect(model.backBearing, 0.0);
      expect(model.frontCamera.bearing, 0.0);
      expect(model.backCamera.bearing, 0.0);
      expect(model.frontCameraRevision, frontRev + 1);
      expect(model.backCameraRevision, backRev + 1);
    });
  });

  group('Opacity & map switching', () {
    test('does not swap maps while opacity stays on same side of 0.5', () {
      final initialFront = model.frontPlace;
      final initialBack = model.backPlace;

      model.setOpacity(0.4);

      expect(model.frontPlace, initialFront);
      expect(model.backPlace, initialBack);
      expect(model.frontColorRole, MapColorRole.mapOne);
    });

    test('swaps places, bearings, color roles, and cameras when crossing 0.5',
        () {
      final initialFront = model.frontPlace;
      final initialBack = model.backPlace;
      model.updateActiveMapBearingFromGesture(25.0);

      model.setOpacity(0.8);

      expect(model.frontPlace, initialBack);
      expect(model.backPlace, initialFront);
      expect(model.frontBearing, 0.0);
      expect(model.backBearing, 25.0);
      expect(model.frontColorRole, MapColorRole.mapTwo);
      expect(model.backColorRole, MapColorRole.mapOne);
      expect(model.frontMapOpacity, closeTo(0.8, 1e-6));
    });

    test('toggleActiveMap crosses midpoint cleanly', () {
      final initialFront = model.frontPlace;
      model.toggleActiveMap();

      expect(model.opacity, greaterThan(StackedMapsModel.halfOpacity));
      expect(model.frontPlace, isNot(initialFront));

      model.toggleActiveMap();
      expect(model.opacity, lessThanOrEqualTo(StackedMapsModel.halfOpacity));
      expect(model.frontPlace, initialFront);
    });

    test('persists state across re-initialization', () async {
      model.setZoom(14.5);
      model.setShowTools(true);
      model.setRotationCoupled(false);
      model.updateBearingFromSlider(60.0);
      model.setOpacity(0.75);
      await Future<void>.delayed(Duration.zero);

      final reloaded = StackedMapsModel(
        placesService: PlacesService(
          client: MockClient((_) async => http.Response('[]', 200)),
        ),
      )..init();
      addTearDown(reloaded.dispose);

      expect(reloaded.zoom, 14.5);
      expect(reloaded.showTools, isTrue);
      expect(reloaded.isRotationCoupled, isFalse);
      expect(reloaded.opacity, 0.75);
      expect(reloaded.backBearing, 60.0);
      expect(reloaded.frontBearing, 0.0);
      expect(reloaded.frontColorRole, MapColorRole.mapTwo);
    });
  });
}
