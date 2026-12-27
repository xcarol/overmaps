import 'package:material_ui/material_ui.dart';
import 'package:overmaps/models/stacked_maps_model.dart';

class TiltSlider extends RotatedBox {
  TiltSlider(
    StackedMapsModel mapsModel,
    BuildContext context,
    void Function(double) onChanged, {
    super.key,
  }) : super(
          quarterTurns: 3,
          child: Slider(
            value: mapsModel.tilt,
            min: StackedMapsModel.minTilt,
            max: StackedMapsModel.maxTilt,
            thumbColor: Theme.of(context).colorScheme.inversePrimary,
            activeColor: Theme.of(context).colorScheme.secondary,
            inactiveColor: Theme.of(context).colorScheme.secondary,
            label: (((mapsModel.tilt) * 100) / StackedMapsModel.maxTilt)
                .round()
                .toString(),
            divisions: StackedMapsModel.maxTilt.toInt() * 100,
            onChanged: onChanged,
          ),
        );
}
