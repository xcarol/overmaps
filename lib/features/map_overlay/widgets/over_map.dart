import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/features/map_overlay/models/map_camera_state.dart';
import 'package:overmaps/features/map_overlay/models/map_style_config.dart';
import 'package:overmaps/features/places/models/place.dart';

class OverMap extends StatefulWidget {
  static String get defaultStyleUrl => MapStyleOption.dark.styleUrl;

  final MapCameraState camera;
  final int syncRevision;
  final GeoBoundary boundary;
  final Color boundaryColor;
  final GeoPoint markerPoint;
  final vt.Style? vectorStyle;
  final vt.Theme? vectorTheme;
  final double minZoom;
  final double maxZoom;
  final bool interactive;
  final ValueChanged<MapCameraState>? onCameraGesture;

  const OverMap({
    super.key,
    required this.camera,
    required this.syncRevision,
    required this.boundary,
    required this.boundaryColor,
    required this.markerPoint,
    this.vectorStyle,
    this.vectorTheme,
    this.minZoom = 2.0,
    this.maxZoom = 21.0,
    this.interactive = true,
    this.onCameraGesture,
  });

  @override
  State<OverMap> createState() => _OverMapState();
}

class _OverMapState extends State<OverMap> {
  final MapController _mapController = MapController();
  bool _isMapReady = false;

  @override
  void didUpdateWidget(covariant OverMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isMapReady && widget.syncRevision != oldWidget.syncRevision) {
      _applyCamera(widget.camera);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _applyCamera(MapCameraState target) {
    try {
      _mapController.moveAndRotate(
        target.center.toLatLng(),
        target.zoom,
        target.bearing,
      );
    } on StateError {
      // Ignore camera updates before FlutterMap attaches the controller.
    }
  }

  void _handleMapEvent(MapEvent event) {
    if (!widget.interactive || widget.onCameraGesture == null) return;
    if (event is! MapEventWithMove) return;

    switch (event.source) {
      case MapEventSource.mapController:
      case MapEventSource.fitCamera:
      case MapEventSource.interactiveFlagsChanged:
      case MapEventSource.nonRotatedSizeChange:
        return;
      default:
        widget.onCameraGesture!(
          MapCameraState(
            center: GeoPoint.fromLatLng(event.camera.center),
            zoom: event.camera.zoom,
            bearing: event.camera.rotation,
          ),
        );
    }
  }

  List<Polygon> _buildPolygons() {
    final fillColor = widget.boundaryColor.withValues(alpha: 0.12);
    return [
      for (final polygon in widget.boundary.polygons)
        if (polygon.outerRing.isNotEmpty)
          Polygon(
            points: polygon.outerRing,
            holePointsList: polygon.holes.isEmpty ? null : polygon.holes,
            color: fillColor,
            borderColor: widget.boundaryColor,
            borderStrokeWidth: 2.0,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final style = widget.vectorStyle;
    final polygons = _buildPolygons();

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: widget.camera.center.toLatLng(),
        initialZoom: widget.camera.zoom,
        initialRotation: widget.camera.bearing,
        minZoom: widget.minZoom,
        maxZoom: widget.maxZoom,
        backgroundColor: colorScheme.surface,
        interactionOptions: InteractionOptions(
          flags:
              widget.interactive ? InteractiveFlag.all : InteractiveFlag.none,
        ),
        onMapReady: () {
          _isMapReady = true;
          _applyCamera(widget.camera);
        },
        onMapEvent: _handleMapEvent,
      ),
      children: [
        if (style != null)
          vt.VectorTileLayer(
            key: ValueKey((widget.vectorTheme ?? style.theme).id),
            theme: widget.vectorTheme ?? style.theme,
            tileProviders: style.providers,
            rasterSources: style.rasterSources,
            sprites: style.sprites,
            glyphs: style.glyphs,
          ),
        if (polygons.isNotEmpty) PolygonLayer(polygons: polygons),
        MarkerLayer(
          markers: [
            Marker(
              point: widget.markerPoint.toLatLng(),
              width: AppSpacing.md,
              height: AppSpacing.md,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.boundaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.surface,
                    width: AppSpacing.xxs,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
