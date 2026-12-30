import 'package:material_ui/material_ui.dart';

class OpacitySlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const OpacitySlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final labelPercent = (value * 200 - 100).round().abs();

    return Slider(
      value: value.clamp(0.0, 1.0),
      min: 0.0,
      max: 1.0,
      divisions: 100,
      label: '$labelPercent%',
      activeColor: colorScheme.primary,
      inactiveColor: colorScheme.secondary,
      thumbColor: colorScheme.onSurface,
      onChanged: onChanged,
    );
  }
}
