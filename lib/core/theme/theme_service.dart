import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/custom_colors.dart';

class ThemeService with ChangeNotifier {
  static final ThemeService _instance = ThemeService._internal();

  factory ThemeService() => _instance;

  ThemeService._internal();

  ThemeMode get themeMode => ThemeMode.dark;

  ColorScheme _darkColorScheme = darkColorSchemeDefault;
  CustomColors _darkCustomColors = darkCustomColorsDefault;

  ColorScheme get darkColorScheme => _darkColorScheme;
  CustomColors get darkCustomColors => _darkCustomColors;

  ScrollbarThemeData get darkScrollbarTheme => ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.dragged)) {
            return _darkColorScheme.onSurfaceVariant.withValues(alpha: 0.85);
          }
          return _darkColorScheme.onSurfaceVariant.withValues(alpha: 0.65);
        }),
        thickness: WidgetStateProperty.all(5.0),
        radius: AppRadius.radiusSm,
        thumbVisibility: WidgetStateProperty.all(false),
        trackVisibility: WidgetStateProperty.all(false),
        interactive: true,
      );

  void init() {
    _darkColorScheme = darkColorSchemeDefault;
    _darkCustomColors = darkCustomColorsDefault;
    notifyListeners();
  }

  static const ColorScheme darkColorSchemeDefault = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF10B981),
    onPrimary: Color(0xFF121212),
    primaryContainer: Color(0xFF121212),
    onPrimaryContainer: Color(0xFFF5F5F5),
    secondary: Color(0xFF333333),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFF262626),
    onSecondaryContainer: Color(0xFFE5E5E5),
    tertiary: Color(0xFFE5BA73),
    onTertiary: Color(0xFF333333),
    tertiaryContainer: Color(0xFF3D321F),
    onTertiaryContainer: Color(0xFFFCEBC7),
    error: Color(0xFFF87171),
    onError: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    surfaceContainerLow: Color(0xFF171717),
    onSurface: Color(0xFFF5F5F5),
    onSurfaceVariant: Color(0xFF9E9E9E),
    surfaceContainerHighest: Color(0xFF2B2B2B),
    outline: Color(0xFF757575),
    outlineVariant: Color(0xFF2E2E2E),
  );

  static const CustomColors darkCustomColorsDefault = CustomColors(
    appBarBackground: Color(0xFF121212),
    appBarText: Color(0xFFF5F5F5),
    chipCardBackground: Color(0xFF2B2B2B),
    dividerColor: Color(0xFF333333),
    destructiveAction: Color(0xFFF87171),
    mapOneBoundary: Color(0xFF2DD4BF),
    mapTwoBoundary: Color(0xFFE5BA73),
    floatingPanelBackground: Color(0xE61E1E1E),
  );
}
