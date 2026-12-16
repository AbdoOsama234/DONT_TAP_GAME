import 'package:flutter/material.dart';
import 'package:dont_tap/features/componnents/icon_button.dart' show AppIcon;

import '../../core/app_colors.dart';
import '../../core/text_style.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onTap,
    this.showBack = true,
  });

  final String title;
  final List<Widget>? actions;
  final VoidCallback? onTap;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: AppTextStyle.subHeadline.copyWith(color: AppColors.textMain),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leadingWidth: showBack ? 60 : 0,
      automaticallyImplyLeading: false,
      leading: showBack
          ? Padding(
              padding: const EdgeInsetsDirectional.all(8),
              child: AppIcon(
                onTap: () {
                  if (onTap != null) {
                    onTap!();
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
            )
          : null,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
