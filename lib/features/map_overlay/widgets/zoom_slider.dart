import 'package:material_ui/material_ui.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';

class ZoomSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const ZoomSlider({
    super.key,
    required this.value,
    this.min = StackedMapsModel.minZoom,
    this.max = StackedMapsModel.maxZoom,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(min, max);

    return RotatedBox(
      quarterTurns: 3,
      child: Slider(
        value: clamped,
        min: min,
        max: max,
        label: clamped.toStringAsFixed(1),
        activeColor: colorScheme.primary,
        inactiveColor: colorScheme.secondary,
        thumbColor: colorScheme.onSurface,
        onChanged: onChanged,
      ),
    );
  }
}
