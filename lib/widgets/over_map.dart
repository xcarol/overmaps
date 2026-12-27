import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class OverMapCameraPosition {
  final LatLng target;
  final double zoom;
  final double bearing;

  const OverMapCameraPosition({
    required this.target,
    required this.zoom,
    required this.bearing,
  });
}

class OverMap extends StatefulWidget {
  static const String defaultStyleUrl =
      'https://tiles.openfreemap.org/styles/fiord';

  final String place;
  final LatLng coordinates;
  final List<Polyline> boundaries;
  final List<Marker> markers;
  final double mapZoom;
  final double mapBearing;
  final double minZoom;
  final double maxZoom;
  final vt.Style? vectorStyle;
  final void Function(MapController controller) onMapCreated;
  final void Function(OverMapCameraPosition position, bool hasGesture)
      onCameraMove;

  const OverMap({
    super.key,
    required this.place,
    required this.coordinates,
    required this.boundaries,
    required this.markers,
    required this.mapZoom,
    required this.mapBearing,
    this.minZoom = 2.0,
    this.maxZoom = 21.0,
    this.vectorStyle,
    required this.onMapCreated,
    required this.onCameraMove,
  });

  @override
  State<OverMap> createState() => _OverMapState();

  static void _runIfReady(
    MapController? controller,
    void Function(MapController controller) action,
  ) {
    if (controller == null) return;
    try {
      action(controller);
    } on StateError {
      // Ignore camera commands issued before FlutterMap attaches the controller.
    }
  }

  static void bearing(
    MapController? controller,
    OverMapCameraPosition cameraPosition,
    double newBearing,
  ) {
    _runIfReady(controller, (c) => c.rotate(newBearing));
  }

  static void zoom(
    MapController? controller,
    OverMapCameraPosition cameraPosition,
    double newZoom,
  ) {
    _runIfReady(controller, (c) {
      if ((c.camera.zoom - newZoom).abs() > 1e-4) {
        c.move(c.camera.center, newZoom);
      }
    });
  }

  static void zoomByCameraPosition(
    MapController? controller,
    OverMapCameraPosition position,
  ) {
    _runIfReady(controller, (c) {
      if ((c.camera.zoom - position.zoom).abs() > 1e-4) {
        c.move(c.camera.center, position.zoom);
      }
    });
  }

  static void setCameraPosition(
    MapController? controller,
    OverMapCameraPosition position,
  ) {
    _runIfReady(
      controller,
      (c) => c.moveAndRotate(position.target, position.zoom, position.bearing),
    );
  }
}

class _OverMapState extends State<OverMap> {
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.vectorStyle;
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: widget.coordinates,
        initialZoom: widget.mapZoom,
        initialRotation: widget.mapBearing,
        minZoom: widget.minZoom,
        maxZoom: widget.maxZoom,
        backgroundColor: const Color(0xFF1E1E1E),
        onMapReady: () => widget.onMapCreated(_mapController),
        onPositionChanged: (MapCamera camera, bool hasGesture) {
          widget.onCameraMove(
            OverMapCameraPosition(
              target: camera.center,
              zoom: camera.zoom,
              bearing: camera.rotation,
            ),
            hasGesture,
          );
        },
      ),
      children: [
        if (style != null)
          vt.VectorTileLayer(
            theme: style.theme,
            tileProviders: style.providers,
            rasterSources: style.rasterSources,
            sprites: style.sprites,
            glyphs: style.glyphs,
          ),
        PolylineLayer(polylines: widget.boundaries),
        MarkerLayer(markers: widget.markers),
      ],
    );
  }
}
