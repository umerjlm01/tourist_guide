import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../network/network_info.dart';

// Data sources
import '../../data/datasources/local/hive_local_datasource.dart';
import '../../data/datasources/mock/mock_destination_datasource.dart';

// Repositories (impl)
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/destination_repository_impl.dart';
import '../../data/repositories/favorites_repository_impl.dart';

// Repository interfaces
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/destination_repository.dart';
import '../../domain/repositories/favorites_repository.dart';

// Use cases
import '../../domain/usecases/auth/auth_usecases.dart';
import '../../domain/usecases/destination/get_destinations_usecase.dart';
import '../../domain/usecases/destination/search_destinations_usecase.dart';
import '../../domain/usecases/destination/get_destination_detail_usecase.dart';
import '../../domain/usecases/favorites/favorites_usecases.dart';

// BLoCs
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/home/bloc/home_bloc.dart';
import '../../features/destination/bloc/destination_bloc.dart';
import '../../features/favorites/bloc/favorites_bloc.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Registers all dependencies into [GetIt].
///
/// Call this once at app startup before [runApp].
/// Order: External → Core → Data → Domain → Presentation
Future<void> initializeDependencies() async {
  // ── External ────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<Connectivity>(Connectivity());

  // Open Hive boxes
  final destinationsCacheBox =
      await Hive.openBox(AppConstants.destinationsCacheBox);
  final favoritesBox = await Hive.openBox(AppConstants.favoritesBox);

  // ── Core ────────────────────────────────────────────────────
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );

  // ── Data Sources ────────────────────────────────────────────
  sl.registerLazySingleton<HiveLocalDataSource>(
    () => HiveLocalDataSource(
      destinationsBox: destinationsCacheBox,
      favoritesBox: favoritesBox,
    ),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSource(sl<SharedPreferences>()),
  );

  sl.registerLazySingleton<MockDestinationDataSource>(
    () => MockDestinationDataSource(),
  );

  // ── Repositories ─────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      localDataSource: sl<AuthLocalDataSource>(),
    ),
  );

  sl.registerLazySingleton<DestinationRepository>(
    () => DestinationRepositoryImpl(
      remoteDataSource: sl<MockDestinationDataSource>(),
      localDataSource: sl<HiveLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(
      localDataSource: sl<HiveLocalDataSource>(),
    ),
  );

  // ── Use Cases ────────────────────────────────────────────────
  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignupUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => IsAuthenticatedUseCase(sl<AuthRepository>()));

  sl.registerLazySingleton(
      () => GetDestinationsUseCase(sl<DestinationRepository>()));
  sl.registerLazySingleton(
      () => GetFeaturedDestinationsUseCase(sl<DestinationRepository>()));
  sl.registerLazySingleton(
      () => SearchDestinationsUseCase(sl<DestinationRepository>()));
  sl.registerLazySingleton(
      () => GetDestinationDetailUseCase(sl<DestinationRepository>()));

  sl.registerLazySingleton(() => GetFavoritesUseCase(sl<FavoritesRepository>()));
  sl.registerLazySingleton(
      () => ToggleFavoriteUseCase(sl<FavoritesRepository>()));
  sl.registerLazySingleton(() => IsFavoriteUseCase(sl<FavoritesRepository>()));

  // ── BLoCs (factory = new instance each time) ──────────────────
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      signupUseCase: sl<SignupUseCase>(),
      logoutUseCase: sl<LogoutUseCase>(),
      isAuthenticatedUseCase: sl<IsAuthenticatedUseCase>(),
    ),
  );

  sl.registerFactory(
    () => HomeBloc(
      getDestinationsUseCase: sl<GetDestinationsUseCase>(),
      getFeaturedUseCase: sl<GetFeaturedDestinationsUseCase>(),
      searchUseCase: sl<SearchDestinationsUseCase>(),
    ),
  );

  sl.registerFactory(
    () => DestinationBloc(
      getDetailUseCase: sl<GetDestinationDetailUseCase>(),
      toggleFavoriteUseCase: sl<ToggleFavoriteUseCase>(),
      isFavoriteUseCase: sl<IsFavoriteUseCase>(),
    ),
  );

  sl.registerFactory(
    () => FavoritesBloc(
      getFavoritesUseCase: sl<GetFavoritesUseCase>(),
      toggleFavoriteUseCase: sl<ToggleFavoriteUseCase>(),
    ),
  );
}
