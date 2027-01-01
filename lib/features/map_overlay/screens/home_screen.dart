import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_breakpoints.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/core/theme/custom_colors.dart';
import 'package:overmaps/core/utils/ui_utils.dart';
import 'package:overmaps/features/map_overlay/models/map_camera_state.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';
import 'package:overmaps/features/map_overlay/screens/stacked_maps_screen.dart';
import 'package:overmaps/features/map_overlay/widgets/bearing_slider.dart';
import 'package:overmaps/features/map_overlay/widgets/map_appearance_menus.dart';
import 'package:overmaps/features/map_overlay/widgets/opacity_slider.dart';
import 'package:overmaps/features/places/models/place.dart';
import 'package:overmaps/features/places/screens/search_place_screen.dart';
import 'package:overmaps/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Color _resolveColor(CustomColors customColors, MapColorRole role) {
    return switch (role) {
      MapColorRole.mapOne => customColors.mapOneBoundary,
      MapColorRole.mapTwo => customColors.mapTwoBoundary,
    };
  }

  void _openSearch(
    BuildContext context, {
    required String currentPlace,
    required ValueChanged<Place> onSelected,
  }) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => SearchPlaceScreen(
          currentPlace: currentPlace,
          onPlaceSelected: onSelected,
        ),
      ),
    );
  }

  Widget _buildPlaceButton(
    BuildContext context, {
    required String name,
    required String hint,
    required Color boundaryColor,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: name,
        hint: hint,
        child: InkWell(
          borderRadius: AppRadius.button,
          onTap: onPressed,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.button,
              border: Border.all(
                color: isActive
                    ? colorScheme.primary.withValues(alpha: 0.65)
                    : Colors.transparent,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
              child: Padding(
                padding: AppSpacing.edgeInsetsHSm,
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: boundaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox(
                          width: AppSpacing.md,
                          height: AppSpacing.md,
                        ),
                      ),
                    ),
                    AppSpacing.gapSm,
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                          color: isActive
                              ? colorScheme.onSurface
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    AppSpacing.gapXs,
                    ExcludeSemantics(
                      child: Icon(
                        Icons.search,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Overmaps'),
        actions: const [
          MapStyleMenuButton(),
          MapLayersMenuButton(),
        ],
      ),
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const StackedMapsScreen(),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >
                        AppBreakpoints.largeScreenMinWidth;
                    final panelMargin = isWide ? AppSpacing.md : AppSpacing.sm;

                    return Padding(
                      padding: EdgeInsets.all(panelMargin),
                      child: Center(
                        heightFactor: 1.0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppBreakpoints.maxContentWidth,
                          ),
                          child: FocusTraversalOrder(
                            order: const NumericFocusOrder(2.0),
                            child: Semantics(
                              sortKey: const OrdinalSortKey(2.0),
                              child: Consumer<StackedMapsModel>(
                                builder: (context, model, _) {
                                  final leftColor = _resolveColor(
                                    customColors,
                                    model.leftColorRole,
                                  );
                                  final rightColor = _resolveColor(
                                    customColors,
                                    model.rightColorRole,
                                  );

                                  return MediaQuery(
                                    data: MediaQuery.of(context).copyWith(
                                      textScaler:
                                          UiUtils.clampedTextScaler(context),
                                    ),
                                    child: Material(
                                      color:
                                          customColors.floatingPanelBackground,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: AppRadius.dialog,
                                        side: BorderSide(
                                          color: customColors.dividerColor,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: AppSpacing.xs,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              children: [
                                                _buildPlaceButton(
                                                  context,
                                                  name: model.leftPlace.name,
                                                  hint: loc.findPlace,
                                                  boundaryColor: leftColor,
                                                  isActive:
                                                      model.isLeftPlaceInFront,
                                                  onPressed: () => _openSearch(
                                                    context,
                                                    currentPlace:
                                                        model.leftPlace.name,
                                                    onSelected: (place) {
                                                      Navigator.pop(context);
                                                      model.setLeftPlace(
                                                        place,
                                                        errorMessage: loc
                                                            .errorRetrieveBoundaries,
                                                        networkErrorMessage: loc
                                                            .networkErrorMessage,
                                                      );
                                                    },
                                                  ),
                                                ),
                                                IconButton(
                                                  constraints:
                                                      const BoxConstraints(
                                                    minWidth: AppSpacing.xxxl,
                                                    minHeight: AppSpacing.xxxl,
                                                  ),
                                                  tooltip: loc
                                                      .switchActiveMapTooltip,
                                                  icon: const Icon(
                                                    Icons.swap_horiz,
                                                  ),
                                                  color: colorScheme.primary,
                                                  onPressed:
                                                      model.toggleActiveMap,
                                                ),
                                                _buildPlaceButton(
                                                  context,
                                                  name: model.rightPlace.name,
                                                  hint: loc.findPlace,
                                                  boundaryColor: rightColor,
                                                  isActive:
                                                      model.isRightPlaceInFront,
                                                  onPressed: () => _openSearch(
                                                    context,
                                                    currentPlace:
                                                        model.rightPlace.name,
                                                    onSelected: (place) {
                                                      Navigator.pop(context);
                                                      model.setRightPlace(
                                                        place,
                                                        errorMessage: loc
                                                            .errorRetrieveBoundaries,
                                                        networkErrorMessage: loc
                                                            .networkErrorMessage,
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: OpacitySlider(
                                                    value: model.opacity,
                                                    semanticLabel:
                                                        '${model.leftPlace.name} / ${model.rightPlace.name}',
                                                    onChanged: model.setOpacity,
                                                  ),
                                                ),
                                                Semantics(
                                                  toggled: model.showTools,
                                                  child: IconButton(
                                                    constraints:
                                                        const BoxConstraints(
                                                      minWidth: AppSpacing.xxxl,
                                                      minHeight:
                                                          AppSpacing.xxxl,
                                                    ),
                                                    tooltip:
                                                        MaterialLocalizations
                                                                .of(context)
                                                            .moreButtonTooltip,
                                                    icon: Icon(
                                                      model.showTools
                                                          ? Icons.expand_more
                                                          : Icons.tune,
                                                      color: model.showTools
                                                          ? colorScheme.primary
                                                          : colorScheme
                                                              .onSurfaceVariant,
                                                    ),
                                                    onPressed:
                                                        model.toggleShowTools,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (model.showTools)
                                              BearingSlider(
                                                value: model.frontBearing,
                                                isCoupled:
                                                    model.isRotationCoupled,
                                                onChanged: model
                                                    .updateBearingFromSlider,
                                                onToggleCoupled:
                                                    model.toggleRotationCoupled,
                                                onReset: model.resetBearings,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
