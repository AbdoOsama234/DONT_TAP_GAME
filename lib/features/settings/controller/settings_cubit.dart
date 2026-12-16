import 'package:dont_tap/core/services/monetization_service.dart';
import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'settings_state.dart';

@injectable
class SettingsCubit extends Cubit<SettingsState> {
  final AppPreferences _prefs;
  final SoundService _soundService;
  final MonetizationService _monetizationService;

  SettingsCubit(this._prefs, this._soundService, this._monetizationService)
    : super(SettingsInitial());

  static SettingsCubit get(BuildContext context) =>
      context.read<SettingsCubit>();

  bool get soundEnabled => _prefs.soundEnabled;
  bool get vibrationEnabled => _prefs.vibrationEnabled;
  bool get removeAdsPurchased => _monetizationService.isRemoveAdsPurchased;
  bool get isAdsConfigured => _monetizationService.isAdsConfigured;
  String get currentLang => _prefs.lang;

  Future<void> toggleSound(bool enabled) async {
    await _prefs.setSoundEnabled(enabled);
    if (enabled) {
      await _soundService.playSound(GameSoundType.tap);
    }
    emit(SettingsUpdated());
  }

  Future<void> toggleVibration(bool enabled) async {
    await _prefs.setVibrationEnabled(enabled);
    if (enabled) {
      await _soundService.vibrateLight();
    }
    emit(SettingsUpdated());
  }

  Future<void> purchaseRemoveAds() async {
    final result = await _monetizationService.purchaseRemoveAds();
    emit(
      SettingsMonetizationFeedback(
        message: result.message,
        success: result.success,
      ),
    );
    emit(SettingsUpdated());
  }

  Future<void> restorePurchases() async {
    final result = await _monetizationService.restorePurchases();
    emit(
      SettingsMonetizationFeedback(
        message: result.message,
        success: result.success,
      ),
    );
    emit(SettingsUpdated());
  }
}
