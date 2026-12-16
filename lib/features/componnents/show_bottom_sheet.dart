import 'package:dont_tap/core/extensions.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:flutter/material.dart';
import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/features/componnents/custom_button.dart';

import '../../../../core/app_sized_box.dart';

Future<dynamic> showAppBottomSheet({
  required BuildContext context,
  required String title,
  required Widget body,
  String? buttonTitle,
  VoidCallback? onTap,
}) async {
  return await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    isScrollControlled: true,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backGround2,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 12.w,
                  height: 0.6.h,
                  decoration: BoxDecoration(
                    color: AppColors.textSub.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              AppSizedBox.h3,
              if (title.isNotEmpty) ...[
                Text(title, style: AppTextStyle.subHeadline),
                const SizedBox(height: 20),
              ],
              body,
              AppSizedBox.h2,
              if (buttonTitle != null && onTap != null) ...[
                AppSizedBox.h1,
                CustomButton(text: buttonTitle, onTap: onTap),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
