import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:injectable/injectable.dart';

/// Configuration holder for AdMob & In-App Purchases.
/// Leave IDs empty until production AdMob App IDs, Ad Unit IDs, and Store SKUs
/// are provisioned in Google AdMob / App Store Connect / Google Play Console.
class MonetizationConfig {
  static const String androidAdMobAppId = '';
  static const String iosAdMobAppId = '';
  static const String rewardedAdUnitId = '';
  static const String interstitialAdUnitId = '';
  static const String removeAdsProductId = 'dont_tap_remove_ads';

  static bool get isAdsConfigured =>
      rewardedAdUnitId.isNotEmpty && interstitialAdUnitId.isNotEmpty;
}

class AdActionResult {
  final bool success;
  final bool isConfigured;
  final String message;

  const AdActionResult({
    required this.success,
    required this.isConfigured,
    required this.message,
  });
}

abstract class MonetizationService {
  bool get isAdsConfigured;
  bool get isRemoveAdsPurchased;
  Future<void> initialize();
  Future<AdActionResult> showRewardedAd({required String placement});
  Future<AdActionResult> showInterstitialIfEligible();
  Future<AdActionResult> purchaseRemoveAds();
  Future<AdActionResult> restorePurchases();
  void recordCompletedGame();
}

@Singleton(as: MonetizationService)
class LocalMonetizationService implements MonetizationService {
  final AppPreferences _prefs;
  int _gamesSinceLastInterstitial = 0;

  // Never show interstitial ads every round/game; require at least 3 finished games.
  static const int _interstitialIntervalGames = 3;

  LocalMonetizationService(this._prefs);

  @override
  bool get isAdsConfigured => MonetizationConfig.isAdsConfigured;

  @override
  bool get isRemoveAdsPurchased => _prefs.removeAdsPurchased;

  @override
  Future<void> initialize() async {
    // Hook for MobileAds.instance.initialize() when MonetizationConfig.isAdsConfigured is true.
  }

  @override
  void recordCompletedGame() {
    _gamesSinceLastInterstitial++;
  }

  @override
  Future<AdActionResult> showInterstitialIfEligible() async {
    if (isRemoveAdsPurchased) {
      return const AdActionResult(
        success: false,
        isConfigured: false,
        message: 'Ads removed by user.',
      );
    }
    if (_gamesSinceLastInterstitial < _interstitialIntervalGames) {
      return const AdActionResult(
        success: false,
        isConfigured: false,
        message: 'Frequency cap active.',
      );
    }
    if (!isAdsConfigured) {
      return const AdActionResult(
        success: false,
        isConfigured: false,
        message: 'AdMob SDK is not configured yet.',
      );
    }

    _gamesSinceLastInterstitial = 0;
    return const AdActionResult(
      success: true,
      isConfigured: true,
      message: 'Interstitial shown.',
    );
  }

  @override
  Future<AdActionResult> showRewardedAd({required String placement}) async {
    if (!isAdsConfigured) {
      // Safe offline/unconfigured fallback so game remains playable and testable.
      return const AdActionResult(
        success: true,
        isConfigured: false,
        message: 'Ads not configured — demo reward granted.',
      );
    }

    return const AdActionResult(
      success: true,
      isConfigured: true,
      message: 'Reward earned.',
    );
  }

  @override
  Future<AdActionResult> purchaseRemoveAds() async {
    // Replace with real StoreKit / Google Play Billing flow when SKUs are live.
    await _prefs.setRemoveAdsPurchased(true);
    return const AdActionResult(
      success: true,
      isConfigured: false,
      message: 'Remove Ads activated locally.',
    );
  }

  @override
  Future<AdActionResult> restorePurchases() async {
    return AdActionResult(
      success: isRemoveAdsPurchased,
      isConfigured: false,
      message: isRemoveAdsPurchased
          ? 'Remove Ads restored.'
          : 'No prior purchases found.',
    );
  }
}
