// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter/material.dart' as _i409;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../data/storage/local/app_prefs.dart' as _i74;
import '../../features/achievements/data/achievement_service.dart' as _i801;
import '../../features/daily_challenge/controller/daily_challenge_cubit.dart'
    as _i701;
import '../../features/daily_challenge/data/daily_mission_service.dart'
    as _i802;
import '../../features/game/controller/game_cubit.dart' as _i811;
import '../../features/levels/controller/level_cubit.dart' as _i512;
import '../../features/settings/controller/settings_cubit.dart' as _i614;
import '../../features/shop/controller/shop_cubit.dart' as _i403;
import '../app_cubit/app_cubit.dart' as _i962;
import '../services/monetization_service.dart' as _i311;
import '../services/sensor_service.dart' as _i211;
import '../services/sound_service.dart' as _i104;
import 'module/di_module.dart' as _i495;

// initializes the registration of main-scope dependencies inside of GetIt
Future<_i174.GetIt> $initGetIt(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) async {
  final gh = _i526.GetItHelper(getIt, environment, environmentFilter);
  final dIModule = _$DIModule();
  await gh.factoryAsync<_i460.SharedPreferences>(
    () => dIModule.prefs,
    preResolve: true,
  );
  gh.factory<_i409.Key>(() => dIModule.getKey());
  gh.lazySingleton<_i211.SensorService>(
    () => _i211.AccelerometerSensorService(),
  );
  gh.singleton<_i74.AppPreferences>(
    () => _i74.AppPreferences(gh<_i460.SharedPreferences>()),
  );
  gh.singleton<_i962.AppCubit>(() => _i962.AppCubit(gh<_i74.AppPreferences>()));
  gh.singleton<_i104.SoundService>(
    () => _i104.SoundService(gh<_i74.AppPreferences>()),
  );
  gh.singleton<_i311.MonetizationService>(
    () => _i311.LocalMonetizationService(gh<_i74.AppPreferences>()),
  );
  gh.singleton<_i802.DailyMissionService>(
    () => _i802.DailyMissionService(
      gh<_i74.AppPreferences>(),
      gh<_i104.SoundService>(),
    ),
  );
  gh.singleton<_i801.AchievementService>(
    () => _i801.AchievementService(
      gh<_i74.AppPreferences>(),
      gh<_i104.SoundService>(),
    ),
  );
  gh.factory<_i512.LevelCubit>(
    () => _i512.LevelCubit(gh<_i74.AppPreferences>()),
  );
  gh.factory<_i403.ShopCubit>(
    () => _i403.ShopCubit(gh<_i74.AppPreferences>(), gh<_i104.SoundService>()),
  );
  gh.factory<_i614.SettingsCubit>(
    () => _i614.SettingsCubit(
      gh<_i74.AppPreferences>(),
      gh<_i104.SoundService>(),
      gh<_i311.MonetizationService>(),
    ),
  );
  gh.factory<_i701.DailyChallengeCubit>(
    () => _i701.DailyChallengeCubit(
      gh<_i74.AppPreferences>(),
      gh<_i104.SoundService>(),
    ),
  );
  gh.factory<_i811.GameCubit>(
    () => _i811.GameCubit(
      gh<_i74.AppPreferences>(),
      gh<_i104.SoundService>(),
      gh<_i211.SensorService>(),
      gh<_i311.MonetizationService>(),
      gh<_i802.DailyMissionService>(),
      gh<_i801.AchievementService>(),
    ),
  );
  return getIt;
}

class _$DIModule extends _i495.DIModule {}
