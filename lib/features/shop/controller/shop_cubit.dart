import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../data/models/shop_item_model.dart';
import '../data/shop_catalog.dart';
import 'shop_state.dart';

@injectable
class ShopCubit extends Cubit<ShopState> {
  final AppPreferences _prefs;
  final SoundService _soundService;

  ShopCubit(this._prefs, this._soundService) : super(ShopInitial());

  static ShopCubit get(BuildContext context) => context.read<ShopCubit>();

  ShopCategory selectedCategory = ShopCategory.skin;

  int get coins => _prefs.coins;
  String get selectedSkin => _prefs.selectedSkin;
  String get selectedTheme => _prefs.selectedTheme;
  String get selectedEffect => _prefs.selectedEffect;

  void selectCategory(ShopCategory category) {
    selectedCategory = category;
    emit(ShopLoaded());
  }

  List<ShopItemModel> get currentItems {
    switch (selectedCategory) {
      case ShopCategory.powerUp:
        return ShopCatalog.powerUps;
      case ShopCategory.skin:
        return ShopCatalog.skins;
      case ShopCategory.theme:
        return ShopCatalog.themes;
      case ShopCategory.effect:
        return ShopCatalog.effects;
    }
  }

  int inventoryCount(ShopItemModel item) {
    if (item.category != ShopCategory.powerUp) return 0;
    return _prefs.getPowerUpCount(item.id);
  }

  bool isOwned(ShopItemModel item) {
    switch (item.category) {
      case ShopCategory.powerUp:
        return false; // Consumables can be purchased multiple times
      case ShopCategory.skin:
        return _prefs.purchasedSkins.contains(item.id);
      case ShopCategory.theme:
        return _prefs.purchasedThemes.contains(item.id);
      case ShopCategory.effect:
        return _prefs.purchasedEffects.contains(item.id);
    }
  }

  bool isEquipped(ShopItemModel item) {
    switch (item.category) {
      case ShopCategory.powerUp:
        return false;
      case ShopCategory.skin:
        return _prefs.selectedSkin == item.id;
      case ShopCategory.theme:
        return _prefs.selectedTheme == item.id;
      case ShopCategory.effect:
        return _prefs.selectedEffect == item.id;
    }
  }

  Future<void> onItemPressed(ShopItemModel item) async {
    if (isOwned(item)) {
      await _equip(item);
      await _soundService.playSound(GameSoundType.tap);
      await _soundService.vibrateLight();
      emit(ShopItemEquipped(itemName: item.name));
      return;
    }

    if (_prefs.coins < item.price) {
      await _soundService.playSound(GameSoundType.error);
      await _soundService.vibrateError();
      emit(
        ShopPurchaseFailed(
          message: 'not_enough_coins'.tr(
            namedArgs: {'amount': '${item.price - _prefs.coins}'},
          ),
        ),
      );
      return;
    }

    final spent = await _prefs.spendCoins(item.price);
    if (!spent) {
      emit(ShopPurchaseFailed(message: 'purchase_failed'.tr()));
      return;
    }

    switch (item.category) {
      case ShopCategory.powerUp:
        await _prefs.addPowerUp(item.id);
      case ShopCategory.skin:
        await _prefs.addPurchasedSkin(item.id);
      case ShopCategory.theme:
        await _prefs.addPurchasedTheme(item.id);
      case ShopCategory.effect:
        await _prefs.addPurchasedEffect(item.id);
    }
    if (item.category != ShopCategory.powerUp) {
      await _equip(item);
    }
    await _soundService.playSound(GameSoundType.coin);
    await _soundService.vibrateSuccess();
    emit(ShopPurchaseSuccess(itemName: item.name));
  }

  Future<void> _equip(ShopItemModel item) async {
    switch (item.category) {
      case ShopCategory.powerUp:
        break;
      case ShopCategory.skin:
        await _prefs.setSelectedSkin(item.id);
      case ShopCategory.theme:
        await _prefs.setSelectedTheme(item.id);
      case ShopCategory.effect:
        await _prefs.setSelectedEffect(item.id);
    }
  }
}
