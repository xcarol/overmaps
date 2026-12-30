import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';
import 'package:overmaps/l10n/app_localizations.dart';

class BearingSlider extends StatelessWidget {
  final double value;
  final bool isCoupled;
  final ValueChanged<double> onChanged;
  final VoidCallback onToggleCoupled;
  final VoidCallback onReset;

  const BearingSlider({
    super.key,
    required this.value,
    required this.isCoupled,
    required this.onChanged,
    required this.onToggleCoupled,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final clamped =
        value.clamp(StackedMapsModel.minBearing, StackedMapsModel.maxBearing);
    final isRotated = clamped.abs() > 0.5;

    return Row(
      children: [
        IconButton(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.xxxl,
            minHeight: AppSpacing.xxxl,
          ),
          tooltip: isCoupled
              ? loc.coupledRotationTooltip
              : loc.individualRotationTooltip,
          icon: Icon(
            isCoupled ? Icons.link : Icons.link_off,
            color: isCoupled
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          onPressed: onToggleCoupled,
        ),
        Expanded(
          child: Slider(
            value: clamped,
            min: StackedMapsModel.minBearing,
            max: StackedMapsModel.maxBearing,
            divisions: 360,
            label: '${clamped.round()}°',
            activeColor: colorScheme.primary,
            inactiveColor: colorScheme.secondary,
            thumbColor: colorScheme.onSurface,
            onChanged: onChanged,
          ),
        ),
        IconButton(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.xxxl,
            minHeight: AppSpacing.xxxl,
          ),
          tooltip: loc.resetBearingTooltip,
          icon: Icon(
            Icons.explore_outlined,
            color: isRotated
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          onPressed: onReset,
        ),
      ],
    );
  }
}
