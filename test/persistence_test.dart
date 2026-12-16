import 'package:dont_tap/core/services/monetization_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppPreferences persistence', () {
    late AppPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      prefs = AppPreferences(sp);
    });

    test('persists best score only when higher', () async {
      expect(prefs.bestScore, 0);
      await prefs.setBestScore(120);
      expect(prefs.bestScore, 120);
      await prefs.setBestScore(80);
      expect(prefs.bestScore, 120);
      await prefs.setBestScore(250);
      expect(prefs.bestScore, 250);
    });

    test('persists coin additions and spending safely', () async {
      expect(prefs.coins, 0);
      await prefs.addCoins(150);
      expect(prefs.coins, 150);

      final failSpend = await prefs.spendCoins(200);
      expect(failSpend, isFalse);
      expect(prefs.coins, 150);

      final okSpend = await prefs.spendCoins(100);
      expect(okSpend, isTrue);
      expect(prefs.coins, 50);
    });

    test('persists level unlocking, completion, and stars', () async {
      expect(prefs.unlockedLevel, 1);
      expect(prefs.completedLevels, isEmpty);

      await prefs.markLevelCompleted(1);
      await prefs.setLevelStars(1, 3);
      await prefs.setUnlockedLevel(2);

      expect(prefs.completedLevels, contains(1));
      expect(prefs.levelStars[1], 3);
      expect(prefs.unlockedLevel, 2);

      // Lower star rating does not overwrite higher star rating
      await prefs.setLevelStars(1, 1);
      expect(prefs.levelStars[1], 3);
    });

    test('persists shop skins, themes, effects, and settings', () async {
      expect(prefs.purchasedSkins, contains('classic'));
      expect(prefs.selectedSkin, 'classic');

      await prefs.addPurchasedSkin('neon_pulse');
      await prefs.setSelectedSkin('neon_pulse');
      expect(prefs.purchasedSkins, contains('neon_pulse'));
      expect(prefs.selectedSkin, 'neon_pulse');

      await prefs.setSoundEnabled(false);
      await prefs.setVibrationEnabled(false);
      expect(prefs.soundEnabled, isFalse);
      expect(prefs.vibrationEnabled, isFalse);
    });

    test(
      'monetization service respects removeAds and frequency cap offline',
      () async {
        final monetization = LocalMonetizationService(prefs);
        expect(monetization.isAdsConfigured, isFalse);
        expect(monetization.isRemoveAdsPurchased, isFalse);

        // Interstitial does not trigger every game
        monetization.recordCompletedGame();
        final early = await monetization.showInterstitialIfEligible();
        expect(early.success, isFalse);

        await monetization.purchaseRemoveAds();
        expect(prefs.removeAdsPurchased, isTrue);
        expect(monetization.isRemoveAdsPurchased, isTrue);
      },
    );
  });
}
