import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/core/theme/custom_colors.dart';
import 'package:overmaps/features/map_overlay/models/map_style_config.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';
import 'package:overmaps/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

String _styleLabel(AppLocalizations loc, MapStyleOption option) {
  return switch (option) {
    MapStyleOption.dark => loc.styleDark,
    MapStyleOption.fiord => loc.styleFiord,
    MapStyleOption.positron => loc.stylePositron,
    MapStyleOption.bright => loc.styleBright,
    MapStyleOption.liberty => loc.styleLiberty,
  };
}

String _layerLabel(AppLocalizations loc, MapLayerOption layer) {
  return switch (layer) {
    MapLayerOption.streetNames => loc.layerStreetNames,
    MapLayerOption.placeNames => loc.layerPlaceNames,
    MapLayerOption.waterNames => loc.layerWaterNames,
    MapLayerOption.pois => loc.layerPois,
    MapLayerOption.buildings => loc.layerBuildings,
    MapLayerOption.boundaries => loc.layerBoundaries,
    MapLayerOption.landcover => loc.layerLandcover,
    MapLayerOption.landuse => loc.layerLanduse,
    MapLayerOption.parks => loc.layerParks,
    MapLayerOption.water => loc.layerWater,
  };
}

MenuStyle _buildMenuStyle(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  final customColors = Theme.of(context).extension<CustomColors>()!;

  return MenuStyle(
    backgroundColor:
        WidgetStatePropertyAll(colorScheme.surfaceContainerHighest),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: AppRadius.chip,
        side: BorderSide(color: customColors.dividerColor),
      ),
    ),
    padding: const WidgetStatePropertyAll(AppSpacing.edgeInsetsVSm),
  );
}

Widget _buildMenuHeader(BuildContext context, String title) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final customColors = theme.extension<CustomColors>()!;

  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Text(
          title,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Divider(height: 1, color: customColors.dividerColor),
    ],
  );
}

class MapStyleMenuButton extends StatelessWidget {
  const MapStyleMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;

    return Consumer<StackedMapsModel>(
      builder: (context, model, _) {
        return MenuAnchor(
          alignmentOffset: const Offset(0, AppSpacing.xs),
          style: _buildMenuStyle(context),
          builder: (context, controller, _) {
            return IconButton(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.xxxl,
                minHeight: AppSpacing.xxxl,
              ),
              tooltip: loc.mapStyleTooltip,
              icon: Icon(
                Icons.palette_outlined,
                color: controller.isOpen ? colorScheme.primary : null,
              ),
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
            );
          },
          menuChildren: [
            _buildMenuHeader(context, loc.mapStyleTitle),
            for (final option in MapStyleOption.values)
              MenuItemButton(
                leadingIcon: Icon(
                  option.isDark
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: model.mapStyle == option
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                trailingIcon: model.mapStyle == option
                    ? Icon(Icons.check, color: colorScheme.primary)
                    : null,
                onPressed: () => model.setMapStyle(option),
                child: Text(
                  _styleLabel(loc, option),
                  style: TextStyle(
                    color: model.mapStyle == option
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class MapLayersMenuButton extends StatelessWidget {
  const MapLayersMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;

    return Consumer<StackedMapsModel>(
      builder: (context, model, _) {
        return MenuAnchor(
          alignmentOffset: const Offset(0, AppSpacing.xs),
          style: _buildMenuStyle(context),
          builder: (context, controller, _) {
            return IconButton(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.xxxl,
                minHeight: AppSpacing.xxxl,
              ),
              tooltip: loc.mapLayersTooltip,
              icon: Icon(
                Icons.layers_outlined,
                color: controller.isOpen ? colorScheme.primary : null,
              ),
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
            );
          },
          menuChildren: [
            _buildMenuHeader(context, loc.mapLayersTitle),
            for (final layer in MapLayerOption.values)
              CheckboxMenuButton(
                value: model.isLayerVisible(layer),
                closeOnActivate: false,
                onChanged: (checked) {
                  model.setLayerVisible(layer, checked ?? true);
                },
                child: Text(
                  _layerLabel(loc, layer),
                  style: TextStyle(color: colorScheme.onSurface),
                ),
              ),
          ],
        );
      },
    );
  }
}
