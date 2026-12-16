import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/shop/data/models/shop_item_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ShopItemCard extends StatelessWidget {
  final ShopItemModel item;
  final bool isOwned;
  final bool isEquipped;
  final VoidCallback onPressed;

  const ShopItemCard({
    super.key,
    required this.item,
    required this.isOwned,
    required this.isEquipped,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isEquipped
        ? AppColors.neonCyan
        : (isOwned
              ? AppColors.purpleAccent.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.1));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: isEquipped ? 2 : 1.2),
        boxShadow: isEquipped
            ? [
                BoxShadow(
                  color: AppColors.neonCyan.withValues(alpha: 0.2),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [item.previewPrimary, item.previewSecondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(item.icon, color: Colors.white, size: 24),
              ),
              const Spacer(),
              if (isEquipped)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.neonCyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'EQUIPPED'.tr(),
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.smallHint.copyWith(
                        fontSize: 9.5,
                        color: AppColors.neonCyan,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.name.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.smallHeadline.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              item.description.tr(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.smallBody.copyWith(color: AppColors.textSub),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: isEquipped ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: isEquipped
                    ? AppColors.cardSurfaceLight
                    : (isOwned ? AppColors.purpleAccent : AppColors.neonGold),
                disabledBackgroundColor: AppColors.cardSurfaceLight,
                foregroundColor: isOwned ? Colors.white : AppColors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isEquipped
                    ? 'Selected'.tr()
                    : (isOwned
                          ? 'Equip'.tr()
                          : '${item.price} ${'Coins'.tr()}'),
                style: AppTextStyle.body.copyWith(
                  color: isEquipped
                      ? AppColors.textSub
                      : (isOwned ? Colors.white : AppColors.black),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
