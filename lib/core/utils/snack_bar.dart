import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_spacing.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class SnackMessage {
  static void showSnackBar(
    String message, {
    BuildContext? context,
  }) {
    final scaffold =
        (context != null ? ScaffoldMessenger.maybeOf(context) : null) ??
            scaffoldMessengerKey.currentState;

    if (scaffold == null) {
      debugPrint(
        'SnackMessage: ScaffoldMessenger is null, cannot show "$message"',
      );
      return;
    }

    scaffold.clearSnackBars();
    scaffold.showSnackBar(
      SnackBar(
        content: Builder(
          builder: (innerContext) {
            final theme = Theme.of(innerContext);
            final colorScheme = theme.colorScheme;
            final okLabel =
                MaterialLocalizations.of(innerContext).okButtonLabel;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                AppSpacing.gapSm,
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
                    padding: AppSpacing.edgeInsetsHSm,
                    foregroundColor: colorScheme.primary,
                  ),
                  onPressed: scaffold.hideCurrentSnackBar,
                  child: Text(okLabel),
                ),
              ],
            );
          },
        ),
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static void showActionSnackBar({
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    BuildContext? context,
    bool showCloseIcon = true,
  }) {
    final scaffold =
        (context != null ? ScaffoldMessenger.maybeOf(context) : null) ??
            scaffoldMessengerKey.currentState;

    if (scaffold == null) {
      debugPrint(
        'SnackMessage: ScaffoldMessenger is null, cannot show "$message"',
      );
      return;
    }

    scaffold.clearSnackBars();
    scaffold.showSnackBar(
      SnackBar(
        content: Builder(
          builder: (innerContext) {
            final theme = Theme.of(innerContext);
            final colorScheme = theme.colorScheme;
            final closeTooltip =
                MaterialLocalizations.of(innerContext).closeButtonTooltip;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                AppSpacing.gapSm,
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.xxxl, AppSpacing.xxxl),
                    padding: AppSpacing.edgeInsetsHSm,
                    foregroundColor: colorScheme.primary,
                  ),
                  onPressed: () {
                    scaffold.hideCurrentSnackBar();
                    onAction();
                  },
                  child: Text(actionLabel),
                ),
                if (showCloseIcon) ...[
                  AppSpacing.gapXxs,
                  IconButton(
                    tooltip: closeTooltip,
                    padding: AppSpacing.edgeInsetsAllZero,
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.xxxl,
                      minHeight: AppSpacing.xxxl,
                    ),
                    icon: Icon(
                      Icons.close,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onPressed: scaffold.hideCurrentSnackBar,
                  ),
                ],
              ],
            );
          },
        ),
        duration: const Duration(seconds: 8),
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }
}
