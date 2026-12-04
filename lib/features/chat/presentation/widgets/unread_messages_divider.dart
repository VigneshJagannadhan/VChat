import 'package:flutter/material.dart';
import 'package:vchat/core/extensions/theme_extensions.dart';
import 'package:vchat/core/themes/app_dimens.dart';
import 'package:vchat/l10n/app_localizations.dart';
import 'package:vchat/shared/presentation/widgets/text/label_text.dart';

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
