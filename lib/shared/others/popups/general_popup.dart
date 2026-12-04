import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:vchat/core/constants/app_constants.dart';
import 'package:vchat/l10n/app_localizations.dart';
import 'package:vchat/core/extensions/theme_extensions.dart';
import 'package:vchat/core/themes/app_dimens.dart';
import 'package:vchat/shared/presentation/widgets/app_button.dart';
import 'package:vchat/shared/presentation/widgets/text/body_text.dart';
import 'package:vchat/shared/presentation/widgets/text/title_text.dart';

Future<bool?> showGeneralPopup({
  required BuildContext context,
  required String? title,
  required String? message,
  String? confirmLabel,
  String? cancelLabel,
  bool singleButton = false,
  bool barrierDismissible = true,
}) async {
  return await showDialog<bool?>(
    barrierDismissible: barrierDismissible,
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.lg,
            children: [
              TitleText.large(title ?? l10n.confirmDialogTitle),
              Lottie.asset(AppConstants.lottieError, height: 100),
              BodyText.medium(
                message ?? l10n.confirmDialogMessage,
                color: context.colors.onSurfaceVariant,
                textAlign: TextAlign.center,
              ),
              AppButton.primary(
                label: confirmLabel ?? l10n.okButtonLabel,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              if (!singleButton)
                AppButton.secondary(
                  label: cancelLabel ?? l10n.cancelButtonLabel,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
            ],
          ),
        ),
      );
    },
  );
}
