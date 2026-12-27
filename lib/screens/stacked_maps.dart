import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/utils/snack_bar.dart';
import 'package:overmaps/l10n/app_localizations.dart';
import 'package:overmaps/models/place.dart';
import 'package:overmaps/models/stacked_maps_model.dart';
import 'package:overmaps/services/places_service.dart';
import 'package:overmaps/widgets/bearing_slider.dart';
import 'package:overmaps/widgets/opacity_slider.dart';
import 'package:overmaps/widgets/over_map.dart';
import 'package:overmaps/widgets/zoom_slider.dart';
import 'package:provider/provider.dart';

// ignore: constant_identifier_names
const MAX_POLYGONS = 10000;
// ignore: constant_identifier_names
const MIN_COORDINATES = 100;

class StackedMaps extends StatefulWidget {
  const StackedMaps({super.key});

  @override
  State createState() => _StackedMapsState();
}

class _StackedMapsState extends State<StackedMaps> {
  late double _opacity =
      Provider.of<StackedMapsModel>(context, listen: false).opacity;
  late double _zoom =
      Provider.of<StackedMapsModel>(context, listen: false).zoom;
  late double _bearing =
      Provider.of<StackedMapsModel>(context, listen: false).bearing;

  MapController? _frontController;
  MapController? _backController;

  vt.Style? _vectorStyle;
  String? _styleError;

  List<Polyline> _frontPlacePolyline = [];
  List<Polyline> _backPlacePolyline = [];
  bool _frontBoundaryRequested = false;
  bool _backBoundaryRequested = false;

  List<Marker> _frontPlaceMarker = [];
  List<Marker> _backPlaceMarker = [];

  late OverMapCameraPosition _frontCameraPosition = OverMapCameraPosition(
    target: LatLng(
      Provider.of<StackedMapsModel>(context, listen: false).frontPlace.lat,
      Provider.of<StackedMapsModel>(context, listen: false).frontPlace.lon,
    ),
    zoom: _zoom,
    bearing: _bearing,
  );
  late OverMapCameraPosition _backCameraPosition = OverMapCameraPosition(
    target: LatLng(
      Provider.of<StackedMapsModel>(context, listen: false).backPlace.lat,
      Provider.of<StackedMapsModel>(context, listen: false).backPlace.lon,
    ),
    zoom: _zoom,
    bearing: _bearing,
  );

  @override
  void initState() {
    super.initState();
    _loadVectorStyle();
  }

  Future<void> _loadVectorStyle() async {
    try {
      final style = await const vt.StyleReader(
        uri: OverMap.defaultStyleUrl,
      ).read();
      if (!mounted) {
        style.dispose();
        return;
      }
      setState(() {
        _vectorStyle = style;
        _styleError = null;
      });
    } catch (e) {
      debugPrint('Failed to load vector map style: $e');
      if (!mounted) return;
      setState(() {
        _styleError = e.toString();
      });
    }
  }

  @override
  void dispose() {
    final style = _vectorStyle;
    _vectorStyle = null;
    super.dispose();
    // Dispose after child VectorTileLayer widgets finish unmounting.
    if (style != null) {
      Future.microtask(style.dispose);
    }
  }

  Opacity get tools => Opacity(
      opacity: 1.0,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BearingSlider(
                    Provider.of<StackedMapsModel>(context, listen: false),
                    context, (double bearing) {
                  setState(() {
                    Provider.of<StackedMapsModel>(context, listen: false)
                        .bearing = bearing;
                    _bearing = bearing;
                    _frontCameraPosition = OverMapCameraPosition(
                      target: _frontCameraPosition.target,
                      zoom: _frontCameraPosition.zoom,
                      bearing: _bearing,
                    );
                    _backCameraPosition = OverMapCameraPosition(
                      target: _backCameraPosition.target,
                      zoom: _backCameraPosition.zoom,
                      bearing: _bearing,
                    );
                  });
                  OverMap.bearing(
                      _frontController, _frontCameraPosition, _bearing);
                  OverMap.bearing(
                      _backController, _backCameraPosition, _bearing);
                }),
                OpacitySlider(
                    Provider.of<StackedMapsModel>(context, listen: false),
                    context, (double opacity) {
                  setState(() {
                    Provider.of<StackedMapsModel>(context, listen: false)
                        .opacity = opacity;
                  });
                }),
              ],
            ),
          ),
          ZoomSlider(
            Provider.of<StackedMapsModel>(context, listen: false),
            context,
            (double zoom) {
              setState(() {
                Provider.of<StackedMapsModel>(context, listen: false).zoom =
                    zoom;
                _zoom = zoom;
                _frontCameraPosition = OverMapCameraPosition(
                  target: _frontCameraPosition.target,
                  zoom: _zoom,
                  bearing: _frontCameraPosition.bearing,
                );
                _backCameraPosition = OverMapCameraPosition(
                  target: _backCameraPosition.target,
                  zoom: _zoom,
                  bearing: _backCameraPosition.bearing,
                );
              });
              OverMap.zoom(_frontController, _frontCameraPosition, _zoom);
              OverMap.zoom(_backController, _backCameraPosition, _zoom);
            },
          ),
        ],
      ));

  OverMap frontMap(StackedMapsModel map) => OverMap(
        place: map.frontPlace.name,
        coordinates: LatLng(map.frontPlace.lat, map.frontPlace.lon),
        boundaries: _frontPlacePolyline,
        markers: _frontPlaceMarker,
        mapZoom: _zoom,
        mapBearing: _bearing,
        minZoom: StackedMapsModel.minZoom,
        maxZoom: StackedMapsModel.maxZoom,
        vectorStyle: _vectorStyle,
        onMapCreated: frontMapCreated,
        onCameraMove: frontCameraMove,
      );

  OverMap backMap(StackedMapsModel map) => OverMap(
        place: map.backPlace.name,
        coordinates: LatLng(map.backPlace.lat, map.backPlace.lon),
        boundaries: _backPlacePolyline,
        markers: _backPlaceMarker,
        mapZoom: _zoom,
        mapBearing: _bearing,
        minZoom: StackedMapsModel.minZoom,
        maxZoom: StackedMapsModel.maxZoom,
        vectorStyle: _vectorStyle,
        onMapCreated: backMapCreated,
        onCameraMove: backCameraMove,
      );

  double get frontMapOpacity => (_opacity > StackedMapsModel.halfOpacity
      ? _opacity
      : StackedMapsModel.opaque - _opacity);

  List<Widget> stackedMaps(Widget frontMap, Widget backMap) => [
        Opacity(opacity: StackedMapsModel.opaque, child: backMap),
        Opacity(opacity: frontMapOpacity, child: frontMap),
      ];

  bool needSwitchMaps(StackedMapsModel map) {
    return (_opacity > StackedMapsModel.halfOpacity &&
            map.opacity <= StackedMapsModel.halfOpacity) ||
        (_opacity <= StackedMapsModel.halfOpacity &&
            map.opacity > StackedMapsModel.halfOpacity);
  }

  void backMapCreated(MapController controller) {
    setState(() {
      _backController = controller;
    });
  }

  void backCameraMove(OverMapCameraPosition position, bool hasGesture) {
    _backCameraPosition = position;
  }

  void frontMapCreated(MapController controller) {
    setState(() {
      _frontController = controller;
    });
  }

  void frontCameraMove(OverMapCameraPosition position, bool hasGesture) {
    _frontCameraPosition = position;
    if (!hasGesture) return;

    final clampedZoom =
        position.zoom.clamp(StackedMapsModel.minZoom, StackedMapsModel.maxZoom);
    if ((clampedZoom - _zoom).abs() > 1e-4) {
      setState(() {
        _zoom = clampedZoom;
        Provider.of<StackedMapsModel>(context, listen: false).zoom =
            clampedZoom;
      });
      OverMap.zoomByCameraPosition(
        _backController,
        OverMapCameraPosition(
          target: position.target,
          zoom: clampedZoom,
          bearing: position.bearing,
        ),
      );
    }
  }

  Future<List<Polyline>> getMapBoundary(
    Place place,
    Color boundaryColor,
  ) async {
    PlacesService placesService = PlacesService();

    List<String> polygons = await placesService.getPlaceBoundaryPolygons(place);
    List<Polyline> boundaries = [];

    for (int n = 0; n < polygons.length; n++) {
      List<LatLng> polylinePoints = List.empty(growable: true);
      List<String> coordinates = polygons[n].split(' ');

      if (polygons.length > MAX_POLYGONS &&
          coordinates.length < MIN_COORDINATES) {
        continue;
      }

      for (String coordinatePair in coordinates) {
        List<String> latLng = coordinatePair.split(',');
        if (latLng.length == 2) {
          polylinePoints
              .add(LatLng(double.parse(latLng[1]), double.parse(latLng[0])));
        }
      }

      if (polylinePoints.isNotEmpty) {
        boundaries.add(Polyline(
          points: polylinePoints,
          strokeWidth: 2,
          color: boundaryColor,
        ));
      }
    }

    return boundaries;
  }

  OverMapCameraPosition updateCameraLocation(
    OverMapCameraPosition cameraPosition,
    LatLng location,
  ) {
    return OverMapCameraPosition(
      target: location,
      bearing: cameraPosition.bearing,
      zoom: cameraPosition.zoom,
    );
  }

  void setCameraPosition(
    MapController? controller,
    OverMapCameraPosition position,
  ) {
    OverMap.setCameraPosition(controller, position);
  }

  void switchMaps() {
    OverMapCameraPosition copyCameraPosition = _frontCameraPosition;
    _frontCameraPosition = _backCameraPosition;
    _backCameraPosition = copyCameraPosition;

    OverMap.setCameraPosition(_frontController, _frontCameraPosition);
    OverMap.setCameraPosition(_backController, _backCameraPosition);

    final copyPlacePolyline = _backPlacePolyline;
    _backPlacePolyline = _frontPlacePolyline;
    _frontPlacePolyline = copyPlacePolyline;

    final copyBoundaryRequested = _backBoundaryRequested;
    _backBoundaryRequested = _frontBoundaryRequested;
    _frontBoundaryRequested = copyBoundaryRequested;

    final copyPlaceMarker = _backPlaceMarker;
    _backPlaceMarker = _frontPlaceMarker;
    _frontPlaceMarker = copyPlaceMarker;

    Provider.of<StackedMapsModel>(context, listen: false).switchMaps();
  }

  void setFrontMapBoundary(StackedMapsModel map) async {
    final errorMessage = AppLocalizations.of(context)!.errorRetrieveBoundaries;
    _frontBoundaryRequested = true;
    _frontPlacePolyline = [];

    List<Polyline> boundary = await getMapBoundary(
      map.frontPlace,
      map.frontPlaceBoundaryColor,
    ).catchError((error) {
      if (mounted) {
        SnackMessage.showSnackBar(errorMessage, context: context);
      }
      return <Polyline>[];
    });
    if (!mounted) return;
    setState(() {
      _frontPlacePolyline = boundary;
    });
  }

  void setBackMapBoundary(StackedMapsModel map) async {
    final errorMessage = AppLocalizations.of(context)!.errorRetrieveBoundaries;
    _backBoundaryRequested = true;
    _backPlacePolyline = [];

    List<Polyline> boundary = await getMapBoundary(
      map.backPlace,
      map.backPlaceBoundaryColor,
    ).catchError((error) {
      if (mounted) {
        SnackMessage.showSnackBar(errorMessage, context: context);
      }
      return <Polyline>[];
    });
    if (!mounted) return;
    setState(() {
      _backPlacePolyline = boundary;
    });
  }

  void setFrontMapMarker(StackedMapsModel map) {
    Future(
      () {
        if (!mounted) return;
        setState(() {
          _frontPlaceMarker = [
            Marker(
              point: LatLng(map.frontPlace.lat, map.frontPlace.lon),
              width: 32,
              height: 32,
              child: Icon(
                Icons.location_on,
                color: map.frontPlaceBoundaryColor,
              ),
            )
          ];
        });
      },
    );
  }

  void setBackMapMarker(StackedMapsModel map) {
    Future(
      () {
        if (!mounted) return;
        setState(() {
          _backPlaceMarker = [
            Marker(
              point: LatLng(map.backPlace.lat, map.backPlace.lon),
              width: 32,
              height: 32,
              child: Icon(
                Icons.location_on,
                color: map.backPlaceBoundaryColor,
              ),
            )
          ];
        });
      },
    );
  }

  void updateBackMap(StackedMapsModel map) {
    _backCameraPosition = updateCameraLocation(
      _backCameraPosition,
      LatLng(map.backPlace.lat, map.backPlace.lon),
    );

    setCameraPosition(_backController, _backCameraPosition);
    setBackMapBoundary(map);
    setBackMapMarker(map);

    map.resetUpdateBackMap();
  }

  void updateFrontMap(StackedMapsModel map) {
    _frontCameraPosition = updateCameraLocation(
      _frontCameraPosition,
      LatLng(map.frontPlace.lat, map.frontPlace.lon),
    );

    setCameraPosition(_frontController, _frontCameraPosition);
    setFrontMapBoundary(map);
    setFrontMapMarker(map);

    map.resetUpdateFrontMap();
  }

  void update(StackedMapsModel map) {
    if (!_frontBoundaryRequested) {
      setFrontMapBoundary(map);
    }

    if (!_backBoundaryRequested) {
      setBackMapBoundary(map);
    }

    if (_frontPlaceMarker.isEmpty) {
      setFrontMapMarker(map);
    }

    if (_backPlaceMarker.isEmpty) {
      setBackMapMarker(map);
    }

    if (needSwitchMaps(map)) {
      switchMaps();
    }

    if (map.updateFrontMap) {
      updateFrontMap(map);
    }

    if (map.updateBackMap) {
      updateBackMap(map);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StackedMapsModel>(builder: (context, stackedMap, child) {
      update(stackedMap);

      _opacity = stackedMap.opacity;

      List<Widget> children = stackedMaps(
        frontMap(stackedMap),
        backMap(stackedMap),
      );

      if (_styleError != null) {
        children.add(
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: IgnorePointer(
              child: Material(
                color: const Color(0xCC1E1E1E),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Map style error: $_styleError',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        );
      }

      if (stackedMap.showTools == true) {
        children.add(tools);
      }

      return Row(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.centerRight,
              children: children,
            ),
          )
        ],
      );
    });
  }
}
