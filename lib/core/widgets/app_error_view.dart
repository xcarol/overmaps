import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_spacing.dart';

class AppErrorView extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final String? imageAsset;
  final IconData? icon;
  final double iconSize;
  final double imageHeight;

  const AppErrorView({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.imageAsset,
    this.icon,
    this.iconSize = 56.0,
    this.imageHeight = 120.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      liveRegion: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (imageAsset != null && imageAsset!.isNotEmpty)
                Image.asset(
                  imageAsset!,
                  height: imageHeight,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                )
              else
                Icon(
                  icon ?? Icons.error_outline_rounded,
                  size: iconSize,
                  color: colorScheme.error,
                ),
              AppSpacing.gapLg,
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (message != null && message!.isNotEmpty) ...[
                AppSpacing.gapSm,
                Text(
                  message!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (onRetry != null) ...[
                AppSpacing.gapLg,
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(retryLabel ?? 'Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
