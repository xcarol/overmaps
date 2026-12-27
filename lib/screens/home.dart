import 'package:material_ui/material_ui.dart';
import 'package:overmaps/features/places/models/place.dart';
import 'package:overmaps/features/places/screens/search_place_screen.dart';
import 'package:overmaps/models/app_model.dart';
import 'package:overmaps/models/stacked_maps_model.dart';
import 'package:overmaps/screens/stacked_maps.dart';
import 'package:overmaps/widgets/opacity_slider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Future<SharedPreferences> appPreferences = SharedPreferences.getInstance();
  Future<SharedPreferences> mapsPreferences = SharedPreferences.getInstance();

  final IconData showToolsIcon = Icons.arrow_drop_up;
  final IconData hideToolsIcon = Icons.arrow_drop_down;
  final Color _rightBoundaryColor = StackedMapsModel.colorBlue;
  final Color _leftBoundaryColor = StackedMapsModel.colorRed;
  late String _rightName =
      Provider.of<AppModel>(context, listen: false).rightPlaceName;
  late String _leftName =
      Provider.of<AppModel>(context, listen: false).leftPlaceName;
  late IconData _showHideToolsIcon =
      Provider.of<StackedMapsModel>(context, listen: false).showTools
          ? hideToolsIcon
          : showToolsIcon;

  bool get isLeftPlaceInFront =>
      Provider.of<StackedMapsModel>(context, listen: false).opacity <=
      StackedMapsModel.halfOpacity;
  bool get isRightPlaceInFront =>
      Provider.of<StackedMapsModel>(context, listen: false).opacity >
      StackedMapsModel.halfOpacity;

  Alignment get rightAlignment =>
      isRightPlaceInFront ? Alignment.topRight : Alignment.topLeft;
  Alignment get leftAlignment =>
      isRightPlaceInFront ? Alignment.bottomLeft : Alignment.bottomRight;
  Text get rightNameText => Text(
        isRightPlaceInFront ? _rightName : _leftName,
        overflow: TextOverflow.ellipsis,
      );
  Text get leftNameText => Text(
        isRightPlaceInFront ? _leftName : _rightName,
        overflow: TextOverflow.ellipsis,
      );

  Row get toolsRow => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 24,
            child: AspectRatio(
              aspectRatio: 1.0,
              child: IconButton(
                onPressed: showHideTools,
                icon: Icon(_showHideToolsIcon),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      );

  Row get mapNamesRow => Row(children: [
        IconButton(onPressed: searchLeftPlace, icon: const Icon(Icons.search)),
        Expanded(
          child: Column(
            children: [
              Align(alignment: rightAlignment, child: rightNameText),
              Align(alignment: leftAlignment, child: leftNameText),
            ],
          ),
        ),
        IconButton(onPressed: searchRightPlace, icon: const Icon(Icons.search)),
      ]);

  OpacitySlider get sliderRow => OpacitySlider(
      Provider.of<StackedMapsModel>(context, listen: false),
      context,
      sliderMoved);

  void setBackPlace(Place place, Color boundaryColor) {
    Provider.of<StackedMapsModel>(context, listen: false).updateBackMap = true;
    Provider.of<StackedMapsModel>(context, listen: false).backPlace = place;
    Provider.of<StackedMapsModel>(context, listen: false)
        .backPlaceBoundaryColor = boundaryColor;
  }

  void setFrontPlace(Place place, Color boundaryColor) {
    Provider.of<StackedMapsModel>(context, listen: false).updateFrontMap = true;
    Provider.of<StackedMapsModel>(context, listen: false).frontPlace = place;
    Provider.of<StackedMapsModel>(context, listen: false)
        .frontPlaceBoundaryColor = boundaryColor;
  }

  void searchPlaceScreen(String currentPlace, ValueChanged<Place> selectedPlace) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchPlaceScreen(
          currentPlace: currentPlace,
          onPlaceSelected: selectedPlace,
        ),
      ),
    );
  }

  void showHideTools() {
    setState(() {
      if (_showHideToolsIcon == showToolsIcon) {
        _showHideToolsIcon = hideToolsIcon;
        Provider.of<StackedMapsModel>(context, listen: false).showTools = true;
      } else {
        _showHideToolsIcon = showToolsIcon;
        Provider.of<StackedMapsModel>(context, listen: false).showTools = false;
      }
    });
  }

  void searchLeftPlace() {
    searchPlaceScreen(_leftName, (Place place) {
      setState(() {
        if (isLeftPlaceInFront) {
          setFrontPlace(place, _leftBoundaryColor);
        } else {
          setBackPlace(place, _leftBoundaryColor);
        }
        _leftName = place.name;
      });
      Navigator.pop(context);
    });
  }

  void searchRightPlace() {
    searchPlaceScreen(_rightName, (Place place) {
      setState(() {
        if (isRightPlaceInFront) {
          setFrontPlace(place, _rightBoundaryColor);
        } else {
          setBackPlace(place, _rightBoundaryColor);
        }
        _rightName = place.name;
      });
      Navigator.pop(context);
    });
  }

  void sliderMoved(double opacity) {
    setState(() {
      Provider.of<StackedMapsModel>(context, listen: false).opacity = opacity;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: Future.wait([
          appPreferences,
          mapsPreferences,
        ]),
        builder: (context, snapshot) {
          if (snapshot.data == null) {
            return const Scaffold();
          }

          Provider.of<StackedMapsModel>(context, listen: false)
              .initPreferences(snapshot.data![0]);
          Provider.of<AppModel>(context, listen: false)
              .initPreferences(snapshot.data![1]);

          if (isRightPlaceInFront &&
              Provider.of<AppModel>(context, listen: false).rightPlaceName !=
                  Provider.of<StackedMapsModel>(context, listen: false)
                      .frontPlace
                      .name) {
            Provider.of<AppModel>(context, listen: false).rightPlaceName =
                Provider.of<StackedMapsModel>(context, listen: false)
                    .frontPlace
                    .name;
            Provider.of<AppModel>(context, listen: false).leftPlaceName =
                Provider.of<StackedMapsModel>(context, listen: false)
                    .backPlace
                    .name;
          }

          List<Widget> footerRows = [
            toolsRow,
          ];

          if (Provider.of<StackedMapsModel>(context, listen: false).showTools ==
              false) {
            footerRows.add(mapNamesRow);
            footerRows.add(sliderRow);
          }

          return Scaffold(
              appBar: AppBar(
                title: const Text('Overmaps'),
              ),
              body: const StackedMaps(),
              persistentFooterButtons: [Column(children: footerRows)]);
        });
  }
}
