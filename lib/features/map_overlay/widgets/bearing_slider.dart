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

  String _formatDegrees(double rawValue) => '${rawValue.round()}°';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final clamped =
        value.clamp(StackedMapsModel.minBearing, StackedMapsModel.maxBearing);
    final isRotated = clamped.abs() > 0.5;
    final sliderLabel =
        isCoupled ? loc.coupledRotationTooltip : loc.individualRotationTooltip;

    return Row(
      children: [
        Semantics(
          toggled: isCoupled,
          child: IconButton(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.xxxl,
              minHeight: AppSpacing.xxxl,
            ),
            tooltip: sliderLabel,
            icon: Icon(
              isCoupled ? Icons.link : Icons.link_off,
              color: isCoupled
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            onPressed: onToggleCoupled,
          ),
        ),
        Expanded(
          child: Semantics(
            label: sliderLabel,
            child: Slider(
              value: clamped,
              min: StackedMapsModel.minBearing,
              max: StackedMapsModel.maxBearing,
              divisions: 360,
              label: _formatDegrees(clamped),
              semanticFormatterCallback: _formatDegrees,
              activeColor: colorScheme.primary,
              inactiveColor: colorScheme.outline,
              thumbColor: colorScheme.onSurface,
              onChanged: onChanged,
            ),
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
          onPressed: isRotated ? onReset : null,
        ),
      ],
    );
  }
}
