import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/core/theme/app_typography.dart';
import 'package:overmaps/core/theme/theme_service.dart';

abstract final class AppTheme {
  static ThemeData buildDarkTheme(ThemeService themeService) {
    final colorScheme = themeService.darkColorScheme;
    final customColors = themeService.darkCustomColors;
    final textTheme = AppTypography.createTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      scrollbarTheme: themeService.darkScrollbarTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: customColors.appBarBackground,
        foregroundColor: customColors.appBarText,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: customColors.appBarText),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: customColors.appBarText,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 1.0,
        margin: AppSpacing.edgeInsetsAllXs,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.card,
        ),
        clipBehavior: Clip.none,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        elevation: 6.0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        modalBackgroundColor: colorScheme.surfaceContainerHighest,
        elevation: 8.0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.bottomSheet,
        ),
        showDragHandle: false,
        dragHandleColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.button,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.button,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.button,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.button,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.outline,
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withValues(alpha: 0.16),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderSm),
        backgroundColor: colorScheme.surfaceContainerHighest,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        actionTextColor: colorScheme.primary,
        elevation: 4.0,
      ),
      dividerTheme: DividerThemeData(
        color: customColors.dividerColor,
        space: AppSpacing.lg,
        thickness: 1.0,
      ),
      extensions: <ThemeExtension<dynamic>>[
        customColors,
      ],
    );
  }
}
