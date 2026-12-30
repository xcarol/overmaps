import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_radius.dart';
import 'package:overmaps/core/theme/app_spacing.dart';
import 'package:overmaps/core/theme/custom_colors.dart';
import 'package:overmaps/core/utils/ui_utils.dart';
import 'package:overmaps/l10n/app_localizations.dart';

class OsmAttributionBadge extends StatelessWidget {
  const OsmAttributionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final customColors = theme.extension<CustomColors>()!;
    final loc = AppLocalizations.of(context)!;

    return IgnorePointer(
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(UiUtils.clampedTextScale(context)),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: customColors.floatingPanelBackground,
            borderRadius: AppRadius.borderFull,
            border: Border.all(color: customColors.dividerColor),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              loc.osmAttribution,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
