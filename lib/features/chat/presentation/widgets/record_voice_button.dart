import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:vchat/core/constants/app_constants.dart';
import 'package:vchat/core/extensions/theme_extensions.dart';
import 'package:vchat/core/themes/app_dimens.dart';

class RecordVoiceButton extends StatelessWidget {
  const RecordVoiceButton({super.key, required this.onLongPress});

  final void Function() onLongPress;

  @override
  Widget build(BuildContext context) {
    final chatColors = context.chatColors;
    const size = AppSizes.sendButton;

    return Material(
      type: MaterialType.transparency,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        width: size,
        height: size,
        decoration: ShapeDecoration(
          shape: const CircleBorder(),
          gradient: chatColors.sentBubbleGradient,
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onLongPress: onLongPress,
          child: Center(
            child: SvgPicture.asset(
              AppConstants.recordVoiceSvg,
              colorFilter: ColorFilter.mode(
                chatColors.onSentBubble,
                BlendMode.srcIn,
              ),
              width: AppSizes.iconMd,
              height: AppSizes.iconMd,
            ),
          ),
        ),
      ),
    );
  }
}
