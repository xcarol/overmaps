import 'package:flutter/semantics.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/services/error_service.dart';
import 'package:overmaps/core/theme/app_breakpoints.dart';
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

  Widget _buildStyleErrorBanner(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final customColors = theme.extension<CustomColors>()!;
    final loc = AppLocalizations.of(context)!;

    return FocusTraversalOrder(
      order: const NumericFocusOrder(1.0),
      child: Semantics(
        container: true,
        liveRegion: true,
        sortKey: const OrdinalSortKey(1.0),
        child: Material(
          color: customColors.floatingPanelBackground,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.chip,
            side: BorderSide(color: colorScheme.error),
          ),
          clipBehavior: Clip.antiAlias,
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
                Flexible(
                  child: Text(
                    loc.errorMessageGeneric,
                    softWrap: true,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface,
                    ),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return Consumer<StackedMapsModel>(
      builder: (context, model, _) {
        final frontColor =
            _resolveBoundaryColor(customColors, model.frontColorRole);
        final backColor =
            _resolveBoundaryColor(customColors, model.backColorRole);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide =
                constraints.maxWidth > AppBreakpoints.largeScreenMinWidth;
            final inset = isWide ? AppSpacing.md : AppSpacing.sm;
            final bottomClearance = model.showTools ? 216.0 : 140.0;
            final availableZoomHeight =
                constraints.maxHeight - AppSpacing.xxxl - bottomClearance;
            final showZoomSlider =
                model.showTools && availableZoomHeight >= 112.0;
            final zoomSliderHeight =
                (availableZoomHeight - AppSpacing.lg).clamp(96.0, 180.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  child: ExcludeFocus(
                    child: Opacity(
                      opacity: StackedMapsModel.opaque,
                      child: OverMap(
                        camera: model.backCamera,
                        syncRevision: model.backCameraRevision,
                        boundary: model.backBoundary,
                        boundaryColor: backColor,
                        markerPoint:
                            GeoPoint(model.backPlace.lat, model.backPlace.lon),
                        vectorStyle: _vectorStyle,
                        minZoom: StackedMapsModel.minZoom,
                        maxZoom: StackedMapsModel.maxZoom,
                        interactive: false,
                      ),
                    ),
                  ),
                ),
                FocusTraversalOrder(
                  order: const NumericFocusOrder(4.0),
                  child: Semantics(
                    sortKey: const OrdinalSortKey(4.0),
                    child: Opacity(
                      opacity: model.frontMapOpacity,
                      child: OverMap(
                        camera: model.frontCamera,
                        syncRevision: model.frontCameraRevision,
                        boundary: model.frontBoundary,
                        boundaryColor: frontColor,
                        markerPoint: GeoPoint(
                          model.frontPlace.lat,
                          model.frontPlace.lon,
                        ),
                        vectorStyle: _vectorStyle,
                        minZoom: StackedMapsModel.minZoom,
                        maxZoom: StackedMapsModel.maxZoom,
                        interactive: true,
                        onCameraGesture: model.updateFrontCameraFromGesture,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: inset,
                  left: inset,
                  right: inset,
                  child: SafeArea(
                    bottom: false,
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              FocusTraversalOrder(
                                order: const NumericFocusOrder(5.0),
                                child: Semantics(
                                  sortKey: const OrdinalSortKey(5.0),
                                  child: const OsmAttributionBadge(),
                                ),
                              ),
                              if (_hasStyleError) ...[
                                AppSpacing.gapMd,
                                Flexible(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 420.0,
                                    ),
                                    child: _buildStyleErrorBanner(context),
                                  ),
                                ),
                              ],
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: FocusTraversalOrder(
                                  order: const NumericFocusOrder(5.0),
                                  child: Semantics(
                                    sortKey: const OrdinalSortKey(5.0),
                                    child: const OsmAttributionBadge(),
                                  ),
                                ),
                              ),
                              if (_hasStyleError) ...[
                                AppSpacing.gapXs,
                                _buildStyleErrorBanner(context),
                              ],
                            ],
                          ),
                  ),
                ),
                if (showZoomSlider)
                  Positioned(
                    right: inset,
                    top: AppSpacing.xxxl,
                    bottom: bottomClearance,
                    child: SafeArea(
                      child: Center(
                        child: FocusTraversalOrder(
                          order: const NumericFocusOrder(3.0),
                          child: Semantics(
                            sortKey: const OrdinalSortKey(3.0),
                            child: Material(
                              color: customColors.floatingPanelBackground,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.chip,
                                side: BorderSide(
                                  color: customColors.dividerColor,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Padding(
                                padding: AppSpacing.edgeInsetsVSm,
                                child: SizedBox(
                                  height: zoomSliderHeight,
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
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
