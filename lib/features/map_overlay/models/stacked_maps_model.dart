import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:overmaps/core/services/error_service.dart';
import 'package:overmaps/core/services/preferences_service.dart';
import 'package:overmaps/features/map_overlay/models/map_camera_state.dart';
import 'package:overmaps/features/map_overlay/models/map_style_config.dart';
import 'package:overmaps/features/places/models/place.dart';
import 'package:overmaps/features/places/services/places_service.dart';

class _PrefKeys {
  static const String showTools = 'showTools';
  static const String zoom = 'zoom';
  static const String legacyBearing = 'bearing';
  static const String frontBearing = 'frontBearing';
  static const String backBearing = 'backBearing';
  static const String isRotationCoupled = 'isRotationCoupled';
  static const String opacity = 'opacity';
  static const String frontPlace = 'frontPlace';
  static const String backPlace = 'backPlace';
  static const String frontColorRole = 'frontColorRole';
  static const String mapStyle = 'mapStyle';
  static const String hiddenMapLayers = 'hiddenMapLayers';
}

class StackedMapsModel extends ChangeNotifier {
  static const double defaultZoom = 11.0;
  static const double minZoom = 2.0;
  static const double maxZoom = 21.0;
  static const double defaultBearing = 0.0;
  static const double minBearing = -180.0;
  static const double maxBearing = 180.0;
  static const double halfOpacity = 0.5;
  static const double initialOpacity = 0.3;
  static const double opaque = 1.0;
  static const double _epsilon = 1e-4;

  static const Place defaultFrontPlace = Place(
    name: 'Barcelona',
    displayName: 'Barcelona',
    lat: 41.3828939,
    lon: 2.1774322,
    placeId: 'R347950',
    bboxSpan: 0.16,
  );

  static const Place defaultBackPlace = Place(
    name: 'Sydney',
    displayName: 'Sydney',
    lat: -33.8698439,
    lon: 151.2082848,
    placeId: 'R5750005',
    bboxSpan: 0.75,
  );

  final PreferencesService _preferencesService;
  final PlacesService _placesService;
  final bool _ownsPlacesService;

  StackedMapsModel({
    PreferencesService? preferencesService,
    PlacesService? placesService,
  })  : _preferencesService = preferencesService ?? PreferencesService(),
        _placesService = placesService ?? PlacesService(),
        _ownsPlacesService = placesService == null;

  Place _frontPlace = defaultFrontPlace;
  Place _backPlace = defaultBackPlace;
  double _zoom = defaultZoom;
  double _frontBearing = defaultBearing;
  double _backBearing = defaultBearing;
  bool _isRotationCoupled = true;
  double _opacity = initialOpacity;
  bool _showTools = false;
  MapColorRole _frontColorRole = MapColorRole.mapOne;
  MapStyleOption _mapStyle = MapStyleOption.dark;
  Set<MapLayerOption> _hiddenLayers = Set.of(
    MapLayerOption.defaultHiddenLayers,
  );

  MapCameraState _frontCamera = const MapCameraState(
    center: GeoPoint(41.3828939, 2.1774322),
    zoom: defaultZoom,
    bearing: defaultBearing,
  );
  MapCameraState _backCamera = const MapCameraState(
    center: GeoPoint(-33.8698439, 151.2082848),
    zoom: defaultZoom,
    bearing: defaultBearing,
  );

  int _frontCameraRevision = 0;
  int _backCameraRevision = 0;

  GeoBoundary _frontBoundary = const GeoBoundary.empty();
  GeoBoundary _backBoundary = const GeoBoundary.empty();
  bool _isLoadingFrontBoundary = false;
  bool _isLoadingBackBoundary = false;
  bool _isDisposed = false;

  static double normalizeBearing(double degrees) {
    final normalized = ((degrees + 180.0) % 360.0 + 360.0) % 360.0 - 180.0;
    if (normalized == -180.0 && degrees > 0) {
      return 180.0;
    }
    return normalized == -0.0 ? 0.0 : normalized;
  }

  Place get frontPlace => _frontPlace;
  Place get backPlace => _backPlace;
  double get zoom => _zoom;
  double get frontBearing => _frontBearing;
  double get backBearing => _backBearing;
  bool get isRotationCoupled => _isRotationCoupled;
  double get opacity => _opacity;
  bool get showTools => _showTools;
  MapColorRole get frontColorRole => _frontColorRole;
  MapColorRole get backColorRole => _frontColorRole.opposite;
  MapStyleOption get mapStyle => _mapStyle;
  Set<MapLayerOption> get hiddenLayers => Set.unmodifiable(_hiddenLayers);
  bool isLayerVisible(MapLayerOption layer) => !_hiddenLayers.contains(layer);

  MapCameraState get frontCamera => _frontCamera;
  MapCameraState get backCamera => _backCamera;
  int get frontCameraRevision => _frontCameraRevision;
  int get backCameraRevision => _backCameraRevision;

  GeoBoundary get frontBoundary => _frontBoundary;
  GeoBoundary get backBoundary => _backBoundary;
  bool get isLoadingFrontBoundary => _isLoadingFrontBoundary;
  bool get isLoadingBackBoundary => _isLoadingBackBoundary;

  bool get isLeftPlaceInFront => _opacity <= halfOpacity;
  bool get isRightPlaceInFront => _opacity > halfOpacity;
  Place get leftPlace => isLeftPlaceInFront ? _frontPlace : _backPlace;
  Place get rightPlace => isRightPlaceInFront ? _frontPlace : _backPlace;
  MapColorRole get leftColorRole =>
      isLeftPlaceInFront ? _frontColorRole : backColorRole;
  MapColorRole get rightColorRole =>
      isRightPlaceInFront ? _frontColorRole : backColorRole;
  double get frontMapOpacity =>
      _opacity > halfOpacity ? _opacity : opaque - _opacity;
  double get relativeBearingDelta =>
      normalizeBearing(_frontBearing - _backBearing);

  void init() {
    if (_preferencesService.isInitialized) {
      _showTools = _preferencesService.getBool(_PrefKeys.showTools) ?? false;
      _zoom = (_preferencesService.getDouble(_PrefKeys.zoom) ?? defaultZoom)
          .clamp(minZoom, maxZoom);

      final legacyBearing =
          _preferencesService.getDouble(_PrefKeys.legacyBearing) ??
              defaultBearing;
      _frontBearing = normalizeBearing(
        _preferencesService.getDouble(_PrefKeys.frontBearing) ?? legacyBearing,
      );
      _backBearing = normalizeBearing(
        _preferencesService.getDouble(_PrefKeys.backBearing) ?? legacyBearing,
      );
      _isRotationCoupled =
          _preferencesService.getBool(_PrefKeys.isRotationCoupled) ?? true;
      _opacity =
          (_preferencesService.getDouble(_PrefKeys.opacity) ?? initialOpacity)
              .clamp(0.0, 1.0);
      _frontPlace =
          _readPlace(_PrefKeys.frontPlace, fallback: defaultFrontPlace);
      _backPlace = _readPlace(_PrefKeys.backPlace, fallback: defaultBackPlace);

      final roleIndex = _preferencesService.getInt(_PrefKeys.frontColorRole);
      if (roleIndex != null &&
          roleIndex >= 0 &&
          roleIndex < MapColorRole.values.length) {
        _frontColorRole = MapColorRole.values[roleIndex];
      }

      _mapStyle = MapStyleOption.fromId(
        _preferencesService.getString(_PrefKeys.mapStyle),
      );
      _hiddenLayers = MapLayerOption.fromHiddenIds(
        _preferencesService.getStringList(_PrefKeys.hiddenMapLayers),
      );
    }

    _frontCamera = MapCameraState(
      center: GeoPoint(_frontPlace.lat, _frontPlace.lon),
      zoom: _zoom,
      bearing: _frontBearing,
    );
    _backCamera = MapCameraState(
      center: GeoPoint(_backPlace.lat, _backPlace.lon),
      zoom: _zoom,
      bearing: _backBearing,
    );
    _frontCameraRevision++;
    _backCameraRevision++;
  }

  Place _readPlace(String key, {required Place fallback}) {
    final raw = _preferencesService.getString(key);
    if (raw == null || raw.isEmpty) return fallback;
    try {
      return Place.deserialize(raw);
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        userMessage: 'Failed to deserialize persisted place for $key',
        reportToCrashlytics: false,
      );
      return fallback;
    }
  }

  void updateActiveMapBearingFromGesture(double newBearing) {
    final normalized = normalizeBearing(newBearing);
    if ((normalized - _frontBearing).abs() <= _epsilon) return;

    _frontBearing = normalized;
    _frontCamera = _frontCamera.copyWith(bearing: _frontBearing);
    _persistDouble(_PrefKeys.frontBearing, _frontBearing);
    _notifySafely();
  }

  void updateFrontCameraFromGesture(MapCameraState gestureCamera) {
    final clampedZoom = gestureCamera.zoom.clamp(minZoom, maxZoom);
    final normalizedBearing = normalizeBearing(gestureCamera.bearing);

    final zoomChanged = (clampedZoom - _zoom).abs() > _epsilon;
    final bearingChanged = (normalizedBearing - _frontBearing).abs() > _epsilon;
    final centerChanged = gestureCamera.center != _frontCamera.center;

    if (!zoomChanged && !bearingChanged && !centerChanged) return;

    _frontCamera = MapCameraState(
      center: gestureCamera.center,
      zoom: clampedZoom,
      bearing: normalizedBearing,
    );

    if (bearingChanged) {
      _frontBearing = normalizedBearing;
      _persistDouble(_PrefKeys.frontBearing, _frontBearing);
    }

    if (zoomChanged) {
      _zoom = clampedZoom;
      _persistDouble(_PrefKeys.zoom, _zoom);
    }

    if ((clampedZoom - _backCamera.zoom).abs() > _epsilon) {
      _backCamera = _backCamera.copyWith(zoom: clampedZoom);
      _backCameraRevision++;
    }

    _notifySafely();
  }

  void updateBearingFromSlider(double newSliderValue) {
    final target = normalizeBearing(newSliderValue);
    if ((target - _frontBearing).abs() <= _epsilon) return;

    if (_isRotationCoupled) {
      final delta = target - _frontBearing;
      _frontBearing = target;
      _backBearing = normalizeBearing(_backBearing + delta);
      _frontCamera = _frontCamera.copyWith(bearing: _frontBearing);
      _backCamera = _backCamera.copyWith(bearing: _backBearing);
      _frontCameraRevision++;
      _backCameraRevision++;
      _persistDouble(_PrefKeys.frontBearing, _frontBearing);
      _persistDouble(_PrefKeys.backBearing, _backBearing);
    } else {
      _frontBearing = target;
      _frontCamera = _frontCamera.copyWith(bearing: _frontBearing);
      _frontCameraRevision++;
      _persistDouble(_PrefKeys.frontBearing, _frontBearing);
    }

    _notifySafely();
  }

  void setRotationCoupled(bool coupled) {
    if (_isRotationCoupled == coupled) return;
    _isRotationCoupled = coupled;
    _persistBool(_PrefKeys.isRotationCoupled, coupled);
    _notifySafely();
  }

  void toggleRotationCoupled() => setRotationCoupled(!_isRotationCoupled);

  void resetBearings() {
    if (_frontBearing.abs() <= _epsilon && _backBearing.abs() <= _epsilon) {
      return;
    }
    _frontBearing = defaultBearing;
    _backBearing = defaultBearing;
    _frontCamera = _frontCamera.copyWith(bearing: defaultBearing);
    _backCamera = _backCamera.copyWith(bearing: defaultBearing);
    _frontCameraRevision++;
    _backCameraRevision++;
    _persistDouble(_PrefKeys.frontBearing, _frontBearing);
    _persistDouble(_PrefKeys.backBearing, _backBearing);
    _notifySafely();
  }

  void setZoom(double newZoom) {
    final clamped = newZoom.clamp(minZoom, maxZoom);
    if ((clamped - _zoom).abs() <= _epsilon) return;

    _zoom = clamped;
    _frontCamera = _frontCamera.copyWith(zoom: clamped);
    _backCamera = _backCamera.copyWith(zoom: clamped);
    _frontCameraRevision++;
    _backCameraRevision++;
    _persistDouble(_PrefKeys.zoom, clamped);
    _notifySafely();
  }

  void setOpacity(double newOpacity) {
    final clamped = newOpacity.clamp(0.0, 1.0);
    if ((clamped - _opacity).abs() <= _epsilon) return;

    final crossedMidpoint =
        (_opacity <= halfOpacity && clamped > halfOpacity) ||
            (_opacity > halfOpacity && clamped <= halfOpacity);

    _opacity = clamped;
    _persistDouble(_PrefKeys.opacity, clamped);

    if (crossedMidpoint) {
      _swapFrontAndBack();
    }

    _notifySafely();
  }

  void switchMaps() {
    _swapFrontAndBack();
    _notifySafely();
  }

  void toggleActiveMap() {
    final targetOpacity = _opacity <= halfOpacity
        ? (opaque - _opacity).clamp(0.55, 1.0)
        : (opaque - _opacity).clamp(0.0, 0.45);
    setOpacity(targetOpacity);
  }

  void setShowTools(bool value) {
    if (_showTools == value) return;
    _showTools = value;
    _persistBool(_PrefKeys.showTools, value);
    _notifySafely();
  }

  void toggleShowTools() => setShowTools(!_showTools);

  void setMapStyle(MapStyleOption style) {
    if (_mapStyle == style) return;
    _mapStyle = style;
    _persistString(_PrefKeys.mapStyle, style.id);
    _notifySafely();
  }

  void setLayerVisible(MapLayerOption layer, bool visible) {
    final changed =
        visible ? _hiddenLayers.remove(layer) : _hiddenLayers.add(layer);
    if (!changed) return;
    _persistStringList(
      _PrefKeys.hiddenMapLayers,
      _hiddenLayers.map((e) => e.id).toList()..sort(),
    );
    _notifySafely();
  }

  void _swapFrontAndBack() {
    final tmpPlace = _frontPlace;
    _frontPlace = _backPlace;
    _backPlace = tmpPlace;

    final tmpBearing = _frontBearing;
    _frontBearing = _backBearing;
    _backBearing = tmpBearing;

    final tmpColorRole = _frontColorRole;
    _frontColorRole = tmpColorRole.opposite;

    final tmpBoundary = _frontBoundary;
    _frontBoundary = _backBoundary;
    _backBoundary = tmpBoundary;

    final tmpLoading = _isLoadingFrontBoundary;
    _isLoadingFrontBoundary = _isLoadingBackBoundary;
    _isLoadingBackBoundary = tmpLoading;

    final tmpCamera = _frontCamera;
    _frontCamera = _backCamera;
    _backCamera = tmpCamera;

    _frontCameraRevision++;
    _backCameraRevision++;

    _persistString(_PrefKeys.frontPlace, _frontPlace.serialize());
    _persistString(_PrefKeys.backPlace, _backPlace.serialize());
    _persistDouble(_PrefKeys.frontBearing, _frontBearing);
    _persistDouble(_PrefKeys.backBearing, _backBearing);
    _persistInt(_PrefKeys.frontColorRole, _frontColorRole.index);
  }

  Future<void> setLeftPlace(
    Place place, {
    String? errorMessage,
    String? networkErrorMessage,
  }) {
    if (isLeftPlaceInFront) {
      return _setFrontPlace(
        place,
        errorMessage: errorMessage,
        networkErrorMessage: networkErrorMessage,
      );
    }
    return _setBackPlace(
      place,
      errorMessage: errorMessage,
      networkErrorMessage: networkErrorMessage,
    );
  }

  Future<void> setRightPlace(
    Place place, {
    String? errorMessage,
    String? networkErrorMessage,
  }) {
    if (isRightPlaceInFront) {
      return _setFrontPlace(
        place,
        errorMessage: errorMessage,
        networkErrorMessage: networkErrorMessage,
      );
    }
    return _setBackPlace(
      place,
      errorMessage: errorMessage,
      networkErrorMessage: networkErrorMessage,
    );
  }

  Future<void> _setFrontPlace(
    Place place, {
    String? errorMessage,
    String? networkErrorMessage,
  }) {
    _frontPlace = place;
    _frontBoundary = const GeoBoundary.empty();
    _frontCamera =
        _frontCamera.copyWith(center: GeoPoint(place.lat, place.lon));
    _frontCameraRevision++;
    _persistString(_PrefKeys.frontPlace, place.serialize());
    _notifySafely();
    return _fetchBoundaryForPlace(
      place,
      errorMessage: errorMessage,
      networkErrorMessage: networkErrorMessage,
    );
  }

  Future<void> _setBackPlace(
    Place place, {
    String? errorMessage,
    String? networkErrorMessage,
  }) {
    _backPlace = place;
    _backBoundary = const GeoBoundary.empty();
    _backCamera = _backCamera.copyWith(center: GeoPoint(place.lat, place.lon));
    _backCameraRevision++;
    _persistString(_PrefKeys.backPlace, place.serialize());
    _notifySafely();
    return _fetchBoundaryForPlace(
      place,
      errorMessage: errorMessage,
      networkErrorMessage: networkErrorMessage,
    );
  }

  Future<void> loadBoundaries({
    String? errorMessage,
    String? networkErrorMessage,
  }) {
    return Future.wait([
      _fetchBoundaryForPlace(
        _frontPlace,
        errorMessage: errorMessage,
        networkErrorMessage: networkErrorMessage,
      ),
      _fetchBoundaryForPlace(
        _backPlace,
        errorMessage: errorMessage,
        networkErrorMessage: networkErrorMessage,
      ),
    ]);
  }

  Future<void> _fetchBoundaryForPlace(
    Place place, {
    String? errorMessage,
    String? networkErrorMessage,
  }) async {
    if (place.placeId.isEmpty) return;

    _setLoadingForPlaceId(place.placeId, true);
    _notifySafely();

    try {
      final boundary = await _placesService.getPlaceBoundary(place);
      if (_isDisposed) return;

      // Match by placeId so results land on the right slot even if switchMaps() ran mid-flight.
      if (_frontPlace.placeId == place.placeId) {
        _frontBoundary = boundary;
      }
      if (_backPlace.placeId == place.placeId) {
        _backBoundary = boundary;
      }
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        userMessage: errorMessage,
        networkErrorMessage: networkErrorMessage,
        showSnackBar: errorMessage != null,
      );
    } finally {
      _setLoadingForPlaceId(place.placeId, false);
      _notifySafely();
    }
  }

  void _setLoadingForPlaceId(String placeId, bool loading) {
    if (_frontPlace.placeId == placeId) {
      _isLoadingFrontBoundary = loading;
    }
    if (_backPlace.placeId == placeId) {
      _isLoadingBackBoundary = loading;
    }
  }

  void _persistBool(String key, bool value) {
    if (_preferencesService.isInitialized) {
      unawaited(_preferencesService.setBool(key, value));
    }
  }

  void _persistDouble(String key, double value) {
    if (_preferencesService.isInitialized) {
      unawaited(_preferencesService.setDouble(key, value));
    }
  }

  void _persistInt(String key, int value) {
    if (_preferencesService.isInitialized) {
      unawaited(_preferencesService.setInt(key, value));
    }
  }

  void _persistString(String key, String value) {
    if (_preferencesService.isInitialized) {
      unawaited(_preferencesService.setString(key, value));
    }
  }

  void _persistStringList(String key, List<String> value) {
    if (_preferencesService.isInitialized) {
      unawaited(_preferencesService.setStringList(key, value));
    }
  }

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_ownsPlacesService) {
      _placesService.dispose();
    }
    super.dispose();
  }
}
