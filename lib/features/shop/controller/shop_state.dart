abstract class ShopState {}

class ShopInitial extends ShopState {}

class ShopLoaded extends ShopState {}

class ShopPurchaseSuccess extends ShopState {
  final String itemName;
  ShopPurchaseSuccess({required this.itemName});
}

class ShopPurchaseFailed extends ShopState {
  final String message;
  ShopPurchaseFailed({required this.message});
}

class ShopItemEquipped extends ShopState {
  final String itemName;
  ShopItemEquipped({required this.itemName});
}
