import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_spacing.dart';

class AppEmptyState extends StatelessWidget {
  final String? imageAsset;
  final IconData? icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? customAction;
  final double iconSize;
  final double imageHeight;

  const AppEmptyState({
    super.key,
    this.imageAsset,
    this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.customAction,
    this.iconSize = 56.0,
    this.imageHeight = 120.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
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
                icon ?? Icons.inbox_outlined,
                size: iconSize,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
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
            if (customAction != null) ...[
              AppSpacing.gapLg,
              customAction!,
            ] else if (actionLabel != null && onAction != null) ...[
              AppSpacing.gapLg,
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
