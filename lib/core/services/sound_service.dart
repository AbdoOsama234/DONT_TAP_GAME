import 'dart:developer';

import 'package:dont_tap/core/app_assets.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';

enum GameSoundType { tap, success, error, coin, levelComplete, tick }

@singleton
class SoundService {
  final AppPreferences _prefs;
  final Map<GameSoundType, AudioPlayer> _players = {};

  SoundService(this._prefs);

  bool get isSoundEnabled => _prefs.soundEnabled;
  bool get isVibrationEnabled => _prefs.vibrationEnabled;

  String _assetForType(GameSoundType type) {
    switch (type) {
      case GameSoundType.tap:
        return AppAssets.tapSound;
      case GameSoundType.success:
        return AppAssets.successSound;
      case GameSoundType.error:
        return AppAssets.errorSound;
      case GameSoundType.coin:
        return AppAssets.coinSound;
      case GameSoundType.levelComplete:
        return AppAssets.levelCompleteSound;
      case GameSoundType.tick:
        return AppAssets.tickSound;
    }
  }

  Future<void> playSound(GameSoundType type) async {
    if (!isSoundEnabled) return;
    try {
      final player = _players.putIfAbsent(type, AudioPlayer.new);
      await player.setAsset(_assetForType(type));
      await player.seek(Duration.zero);
      // Do not await full playback duration so UI/gameplay remains instant.
      player.play().catchError((Object e) {
        log('SoundService play($type) skipped: $e');
      });
    } catch (e) {
      // Gracefully ignore audio errors on unsupported platforms or test runners.
      log('SoundService playSound($type) skipped: $e');
    }
  }

  Future<void> vibrateLight() async {
    if (!isVibrationEnabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> vibrateSuccess() async {
    if (!isVibrationEnabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  Future<void> vibrateError() async {
    if (!isVibrationEnabled) return;
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  @disposeMethod
  Future<void> dispose() async {
    for (final player in _players.values) {
      try {
        await player.dispose();
      } catch (_) {}
    }
    _players.clear();
  }
}
