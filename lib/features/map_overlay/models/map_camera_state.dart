import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

enum MapColorRole {
  mapOne,
  mapTwo;

  MapColorRole get opposite =>
      this == MapColorRole.mapOne ? MapColorRole.mapTwo : MapColorRole.mapOne;
}

@immutable
class GeoPoint {
  final double lat;
  final double lon;

  const GeoPoint(this.lat, this.lon);

  factory GeoPoint.fromLatLng(LatLng latLng) =>
      GeoPoint(latLng.latitude, latLng.longitude);

  LatLng toLatLng() => LatLng(lat, lon);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoPoint &&
          runtimeType == other.runtimeType &&
          lat == other.lat &&
          lon == other.lon;

  @override
  int get hashCode => Object.hash(lat, lon);

  @override
  String toString() => 'GeoPoint(lat: $lat, lon: $lon)';
}

@immutable
class MapCameraState {
  final GeoPoint center;
  final double zoom;
  final double bearing;

  const MapCameraState({
    required this.center,
    required this.zoom,
    required this.bearing,
  });

  MapCameraState copyWith({
    GeoPoint? center,
    double? zoom,
    double? bearing,
  }) {
    return MapCameraState(
      center: center ?? this.center,
      zoom: zoom ?? this.zoom,
      bearing: bearing ?? this.bearing,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapCameraState &&
          runtimeType == other.runtimeType &&
          center == other.center &&
          zoom == other.zoom &&
          bearing == other.bearing;

  @override
  int get hashCode => Object.hash(center, zoom, bearing);

  @override
  String toString() =>
      'MapCameraState(center: $center, zoom: $zoom, bearing: $bearing)';
}
