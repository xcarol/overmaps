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

  String _formatZoom(double rawValue) => rawValue.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(min, max);

    return RotatedBox(
      quarterTurns: 3,
      child: Semantics(
        label: 'Zoom',
        child: Slider(
          value: clamped,
          min: min,
          max: max,
          label: _formatZoom(clamped),
          semanticFormatterCallback: _formatZoom,
          activeColor: colorScheme.primary,
          inactiveColor: colorScheme.outline,
          thumbColor: colorScheme.onSurface,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
