import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_app_bar.dart';
import 'package:dont_tap/features/componnents/show_flutter_snackbar.dart';
import 'package:dont_tap/features/shop/controller/shop_cubit.dart';
import 'package:dont_tap/features/shop/controller/shop_state.dart';
import 'package:dont_tap/features/shop/data/models/shop_item_model.dart';
import 'package:dont_tap/features/shop/view/widgets/shop_item_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ShopCubit>(),
      child: const _ShopView(),
    );
  }
}

class _ShopView extends StatelessWidget {
  const _ShopView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShopCubit, ShopState>(
      listener: (context, state) {
        if (state is ShopPurchaseSuccess) {
          AppSnackBar.show(
            message: 'unlocked_and_equipped'.tr(
              namedArgs: {'item': state.itemName.tr()},
            ),
            type: ToastType.success,
          );
        } else if (state is ShopPurchaseFailed) {
          AppSnackBar.show(message: state.message, type: ToastType.error);
        } else if (state is ShopItemEquipped) {
          AppSnackBar.show(
            message: 'equipped_item'.tr(
              namedArgs: {'item': state.itemName.tr()},
            ),
            type: ToastType.info,
          );
        }
      },
      builder: (context, state) {
        final cubit = ShopCubit.get(context);
        final items = cubit.currentItems;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Shop'.tr(),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.neonGold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.neonGold,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${cubit.coins}',
                          style: AppTextStyle.subTitle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: Column(
              children: [
                // Category Tabs
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                  child: Row(
                    children: [
                      _CategoryTab(
                        label: 'Power-Ups'.tr(),
                        selected: cubit.selectedCategory == ShopCategory.powerUp,
                        onTap: () => cubit.selectCategory(ShopCategory.powerUp),
                      ),
                      const SizedBox(width: 8),
                      _CategoryTab(
                        label: 'Skins'.tr(),
                        selected: cubit.selectedCategory == ShopCategory.skin,
                        onTap: () => cubit.selectCategory(ShopCategory.skin),
                      ),
                      const SizedBox(width: 8),
                      _CategoryTab(
                        label: 'Themes'.tr(),
                        selected: cubit.selectedCategory == ShopCategory.theme,
                        onTap: () => cubit.selectCategory(ShopCategory.theme),
                      ),
                      const SizedBox(width: 8),
                      _CategoryTab(
                        label: 'Effects'.tr(),
                        selected: cubit.selectedCategory == ShopCategory.effect,
                        onTap: () => cubit.selectCategory(ShopCategory.effect),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.78,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ShopItemCard(
                        item: item,
                        isOwned: cubit.isOwned(item),
                        isEquipped: cubit.isEquipped(item),
                        onPressed: () => cubit.onItemPressed(item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.purpleAccent : AppColors.cardSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.neonCyan.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyle.subTitle.copyWith(
              color: selected ? Colors.white : AppColors.textSub,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
