import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/network_info.dart';
import 'features/characters/data/datasources/character_local_data_source.dart';
import 'features/characters/data/datasources/character_remote_data_source.dart';
import 'features/characters/data/datasources/dual_api_remote_data_source.dart';
import 'features/characters/data/datasources/dual_local_data_source.dart';
import 'features/characters/data/datasources/hive_local_data_source.dart';
import 'features/characters/data/datasources/shared_prefs_local_data_source.dart';
import 'features/characters/data/datasources/swapi_dev_remote_data_source.dart';
import 'features/characters/data/datasources/swapi_info_remote_data_source.dart';
import 'features/characters/data/repositories/character_repository_impl.dart';
import 'features/characters/domain/repositories/character_repository.dart';
import 'features/characters/domain/usecases/get_character_detail.dart';
import 'features/characters/domain/usecases/get_characters.dart';
import 'features/characters/domain/usecases/get_favorites.dart';
import 'features/characters/domain/usecases/search_characters.dart';
import 'features/characters/domain/usecases/toggle_favorite.dart';
import 'features/characters/presentation/cubit/character_cubit.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Initialize all dependencies.
/// Call this once before runApp().
Future<void> init() async {
  // ═══════════════════════════════════════════
  //  PRESENTATION LAYER
  // ═══════════════════════════════════════════

  // Cubit — use registerFactory so a new instance is created each time
  sl.registerFactory(
    () => CharacterCubit(
      getCharacters: sl(),
      getCharacterDetail: sl(),
      searchCharacters: sl(),
      toggleFavorite: sl(),
      getFavorites: sl(),
    ),
  );

  // ═══════════════════════════════════════════
  //  DOMAIN LAYER — Use Cases
  // ═══════════════════════════════════════════

  sl.registerLazySingleton(() => GetCharacters(sl()));
  sl.registerLazySingleton(() => GetCharacterDetail(sl()));
  sl.registerLazySingleton(() => SearchCharacters(sl()));
  sl.registerLazySingleton(() => ToggleFavorite(sl()));
  sl.registerLazySingleton(() => GetFavorites(sl()));

  // ═══════════════════════════════════════════
  //  DATA LAYER — Repository
  // ═══════════════════════════════════════════

  sl.registerLazySingleton<CharacterRepository>(
    () => CharacterRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // ═══════════════════════════════════════════
  //  DATA LAYER — Remote Data Sources
  // ═══════════════════════════════════════════

  // Dual API source (fallback: swapi.dev → swapi.info)
  sl.registerLazySingleton<CharacterRemoteDataSource>(
    () => DualApiRemoteDataSource(
      swapiDev: sl<SwapiDevRemoteDataSource>(),
      swapiInfo: sl<SwapiInfoRemoteDataSource>(),
      strategy: ApiStrategy.fallback,
    ),
  );

  sl.registerLazySingleton(
    () => SwapiDevRemoteDataSource(dio: sl()),
  );
  sl.registerLazySingleton(
    () => SwapiInfoRemoteDataSource(dio: sl()),
  );

  // ═══════════════════════════════════════════
  //  DATA LAYER — Local Data Sources
  // ═══════════════════════════════════════════

  // Dual local source (Hive primary, SharedPrefs fallback)
  sl.registerLazySingleton<CharacterLocalDataSource>(
    () => DualLocalDataSource(
      hiveSource: sl<HiveLocalDataSource>(),
      sharedPrefsSource: sl<SharedPrefsLocalDataSource>(),
      strategy: StorageStrategy.selective,
    ),
  );

  sl.registerLazySingleton(() => HiveLocalDataSource());
  sl.registerLazySingleton(
    () => SharedPrefsLocalDataSource(sharedPreferences: sl()),
  );

  // ═══════════════════════════════════════════
  //  CORE
  // ═══════════════════════════════════════════

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl()),
  );

  // ═══════════════════════════════════════════
  //  EXTERNAL DEPENDENCIES
  // ═══════════════════════════════════════════

  // SharedPreferences (async initialization)
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Hive initialization
  await Hive.initFlutter();
  await HiveLocalDataSource.initBoxes();

  // Dio HTTP client
  sl.registerLazySingleton(() => Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Accept': 'application/json'},
  )));

  // Internet connection checker
  sl.registerLazySingleton(() => InternetConnectionChecker.instance);
}
