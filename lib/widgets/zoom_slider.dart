import 'package:material_ui/material_ui.dart';
import 'package:overmaps/models/stacked_maps_model.dart';

class ZoomSlider extends RotatedBox {
  ZoomSlider(
    StackedMapsModel mapsModel,
    BuildContext context,
    void Function(double) onChanged, {
    super.key,
  }) : super(
          quarterTurns: 3,
          child: Slider(
            value: mapsModel.zoom,
            min: StackedMapsModel.minZoom,
            max: StackedMapsModel.maxZoom,
            thumbColor: Theme.of(context).colorScheme.inversePrimary,
            activeColor: Theme.of(context).colorScheme.secondary,
            inactiveColor: Theme.of(context).colorScheme.secondary,
            label: (((mapsModel.zoom) * 100) / StackedMapsModel.maxZoom)
                .round()
                .toString(),
            divisions: StackedMapsModel.maxZoom.toInt() * 100,
            onChanged: onChanged,
          ),
        );
}
