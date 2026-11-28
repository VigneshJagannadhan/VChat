import 'package:flutter/material.dart';
import 'package:vignesh_project_01/core/extensions/theme_extensions.dart';
import 'package:vignesh_project_01/core/themes/app_dimens.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';
import 'package:vignesh_project_01/shared/presentation/widgets/text/label_text.dart';

/// Full-width band above the first unread message: "3 unread messages".
class UnreadMessagesDivider extends StatelessWidget {
  const UnreadMessagesDivider({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: ColoredBox(
        color: context.colors.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Center(
            child: LabelText.medium(
              AppLocalizations.of(context)!.unreadMessagesLabel(count),
              color: context.colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
