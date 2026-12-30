import 'package:material_ui/material_ui.dart';

class OpacitySlider extends StatelessWidget {
  final double value;
  final String? semanticLabel;
  final ValueChanged<double> onChanged;

  const OpacitySlider({
    super.key,
    required this.value,
    this.semanticLabel,
    required this.onChanged,
  });

  String _formatPercent(double rawValue) =>
      '${(rawValue * 200 - 100).round().abs()}%';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: semanticLabel,
      child: Slider(
        value: value.clamp(0.0, 1.0),
        min: 0.0,
        max: 1.0,
        divisions: 100,
        label: _formatPercent(value),
        semanticFormatterCallback: _formatPercent,
        activeColor: colorScheme.primary,
        inactiveColor: colorScheme.outline,
        thumbColor: colorScheme.onSurface,
        onChanged: onChanged,
      ),
    );
  }
}
