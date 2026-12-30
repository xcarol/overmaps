import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/services/error_service.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/core/theme/custom_colors.dart';
import 'package:overmaps/features/map_overlay/models/map_camera_state.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';
import 'package:overmaps/features/map_overlay/widgets/osm_attribution_badge.dart';
import 'package:overmaps/features/map_overlay/widgets/over_map.dart';
import 'package:overmaps/features/map_overlay/widgets/zoom_slider.dart';
import 'package:overmaps/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class StackedMapsScreen extends StatefulWidget {
  const StackedMapsScreen({super.key});

  @override
  State<StackedMapsScreen> createState() => _StackedMapsScreenState();
}

class _StackedMapsScreenState extends State<StackedMapsScreen> {
  vt.Style? _vectorStyle;
  bool _hasStyleError = false;

  @override
  void initState() {
    super.initState();
    _loadVectorStyle();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loc = AppLocalizations.of(context)!;
      final model = Provider.of<StackedMapsModel>(context, listen: false);
      model.loadBoundaries(
        errorMessage: loc.errorRetrieveBoundaries,
        networkErrorMessage: loc.networkErrorMessage,
      );
    });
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
        _hasStyleError = false;
      });
    } catch (error, stackTrace) {
      ErrorService.log(
        error,
        stackTrace: stackTrace,
        userMessage: 'Failed to load vector map style',
      );
      if (!mounted) return;
      setState(() {
        _hasStyleError = true;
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

  Color _resolveBoundaryColor(CustomColors customColors, MapColorRole role) {
    return switch (role) {
      MapColorRole.mapOne => customColors.mapOneBoundary,
      MapColorRole.mapTwo => customColors.mapTwoBoundary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final customColors = theme.extension<CustomColors>()!;
    final loc = AppLocalizations.of(context)!;

    return Consumer<StackedMapsModel>(
      builder: (context, model, _) {
        final frontColor =
            _resolveBoundaryColor(customColors, model.frontColorRole);
        final backColor =
            _resolveBoundaryColor(customColors, model.backColorRole);

        return Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: StackedMapsModel.opaque,
              child: OverMap(
                camera: model.backCamera,
                syncRevision: model.backCameraRevision,
                boundary: model.backBoundary,
                boundaryColor: backColor,
                markerPoint: GeoPoint(model.backPlace.lat, model.backPlace.lon),
                vectorStyle: _vectorStyle,
                minZoom: StackedMapsModel.minZoom,
                maxZoom: StackedMapsModel.maxZoom,
                interactive: false,
              ),
            ),
            Opacity(
              opacity: model.frontMapOpacity,
              child: OverMap(
                camera: model.frontCamera,
                syncRevision: model.frontCameraRevision,
                boundary: model.frontBoundary,
                boundaryColor: frontColor,
                markerPoint:
                    GeoPoint(model.frontPlace.lat, model.frontPlace.lon),
                vectorStyle: _vectorStyle,
                minZoom: StackedMapsModel.minZoom,
                maxZoom: StackedMapsModel.maxZoom,
                interactive: true,
                onCameraGesture: model.updateFrontCameraFromGesture,
              ),
            ),
            const Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.sm,
              child: SafeArea(
                bottom: false,
                child: OsmAttributionBadge(),
              ),
            ),
            if (_hasStyleError)
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: SafeArea(
                  bottom: false,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: customColors.floatingPanelBackground,
                      borderRadius: AppRadius.chip,
                      border: Border.all(color: colorScheme.error),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.md,
                        right: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.wifi_off,
                            size: 16,
                            color: colorScheme.error,
                          ),
                          AppSpacing.gapXs,
                          Text(
                            loc.errorMessageGeneric,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: AppSpacing.xxxl,
                              minHeight: AppSpacing.xxxl,
                            ),
                            tooltip: loc.retry,
                            icon: Icon(
                              Icons.refresh,
                              color: colorScheme.primary,
                            ),
                            onPressed: _loadVectorStyle,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (model.showTools)
              Positioned(
                right: AppSpacing.sm,
                top: AppSpacing.xxxl,
                bottom: 200.0,
                child: SafeArea(
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: customColors.floatingPanelBackground,
                        borderRadius: AppRadius.chip,
                        border: Border.all(color: customColors.dividerColor),
                      ),
                      child: Padding(
                        padding: AppSpacing.edgeInsetsVSm,
                        child: SizedBox(
                          height: 180.0,
                          width: AppSpacing.xxxl,
                          child: ZoomSlider(
                            value: model.zoom,
                            onChanged: model.setZoom,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
