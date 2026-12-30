import 'package:material_ui/material_ui.dart';

@immutable
class CustomColors extends ThemeExtension<CustomColors> {
  final Color appBarBackground;
  final Color appBarText;
  final Color chipCardBackground;
  final Color dividerColor;
  final Color destructiveAction;
  final Color mapOneBoundary;
  final Color mapTwoBoundary;
  final Color floatingPanelBackground;

  const CustomColors({
    required this.appBarBackground,
    required this.appBarText,
    required this.chipCardBackground,
    required this.dividerColor,
    required this.destructiveAction,
    required this.mapOneBoundary,
    required this.mapTwoBoundary,
    required this.floatingPanelBackground,
  });

  @override
  CustomColors copyWith({
    Color? appBarBackground,
    Color? appBarText,
    Color? chipCardBackground,
    Color? dividerColor,
    Color? destructiveAction,
    Color? mapOneBoundary,
    Color? mapTwoBoundary,
    Color? floatingPanelBackground,
  }) {
    return CustomColors(
      appBarBackground: appBarBackground ?? this.appBarBackground,
      appBarText: appBarText ?? this.appBarText,
      chipCardBackground: chipCardBackground ?? this.chipCardBackground,
      dividerColor: dividerColor ?? this.dividerColor,
      destructiveAction: destructiveAction ?? this.destructiveAction,
      mapOneBoundary: mapOneBoundary ?? this.mapOneBoundary,
      mapTwoBoundary: mapTwoBoundary ?? this.mapTwoBoundary,
      floatingPanelBackground:
          floatingPanelBackground ?? this.floatingPanelBackground,
    );
  }

  @override
  CustomColors lerp(ThemeExtension<CustomColors>? other, double t) {
    if (other is! CustomColors) {
      return this;
    }
    return CustomColors(
      appBarBackground:
          Color.lerp(appBarBackground, other.appBarBackground, t)!,
      appBarText: Color.lerp(appBarText, other.appBarText, t)!,
      chipCardBackground:
          Color.lerp(chipCardBackground, other.chipCardBackground, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
      destructiveAction:
          Color.lerp(destructiveAction, other.destructiveAction, t)!,
      mapOneBoundary: Color.lerp(mapOneBoundary, other.mapOneBoundary, t)!,
      mapTwoBoundary: Color.lerp(mapTwoBoundary, other.mapTwoBoundary, t)!,
      floatingPanelBackground: Color.lerp(
        floatingPanelBackground,
        other.floatingPanelBackground,
        t,
      )!,
    );
  }
}
