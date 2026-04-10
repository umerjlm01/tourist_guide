import 'package:dartz/dartz.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/network_info.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/repositories/destination_repository.dart';
import '../datasources/local/hive_local_datasource.dart';
import '../datasources/mock/mock_destination_datasource.dart';

/// Concrete implementation of [DestinationRepository].
///
/// Strategy:
/// - If online → fetch from [MockDestinationDataSource] (swap with real API)
///   and cache the results in Hive.
/// - If offline → serve from Hive cache.
/// - If offline AND no cache → return [CacheFailure].
class DestinationRepositoryImpl implements DestinationRepository {
  final MockDestinationDataSource _remoteDataSource;
  final HiveLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  DestinationRepositoryImpl({
    required MockDestinationDataSource remoteDataSource,
    required HiveLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Destination>>> getDestinations({
    int page = 1,
    int pageSize = 10,
    DestinationCategoryType? categoryType,
  }) async {
    final isConnected = await _networkInfo.isConnected;
    if (isConnected) {
      try {
        final results = await _remoteDataSource.getDestinations(
          page: page,
          pageSize: pageSize,
          categoryType: categoryType,
        );
        // Cache all destinations on first page load
        if (page == 1 && categoryType == null) {
          await _localDataSource.cacheDestinations(results);
        }
        return Right(results);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      // Offline path
      try {
        final cached = _localDataSource.getCachedDestinations();
        var filtered = cached;
        if (categoryType != null && categoryType != DestinationCategoryType.all) {
          filtered = cached
              .where((d) => d.category.type == categoryType)
              .toList();
        }
        final start = (page - 1) * pageSize;
        if (start >= filtered.length) return const Right([]);
        final end = (start + pageSize).clamp(0, filtered.length);
        return Right(filtered.sublist(start, end));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<Destination>>> searchDestinations({
    required String query,
    DestinationCategoryType? categoryType,
  }) async {
    try {
      final results = await _remoteDataSource.searchDestinations(
        query: query,
        categoryType: categoryType,
      );
      return Right(results);
    } catch (e) {
      // Fallback to local search if offline
      try {
        final cached = _localDataSource.getCachedDestinations();
        final q = query.toLowerCase();
        final filtered = cached.where((d) {
          return d.name.toLowerCase().contains(q) ||
              d.city.toLowerCase().contains(q) ||
              d.country.toLowerCase().contains(q);
        }).toList();
        return Right(filtered);
      } on CacheException {
        return Left(UnknownFailure(message: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, Destination>> getDestinationById(String id) async {
    try {
      final destination = await _remoteDataSource.getDestinationById(id);
      return Right(destination);
    } catch (e) {
      // Try local cache
      try {
        final cached = _localDataSource.getCachedDestinations();
        final destination = cached.firstWhere(
          (d) => d.id == id,
          orElse: () => throw const CacheException(message: 'Not in cache'),
        );
        return Right(destination);
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<Destination>>> getFeaturedDestinations() async {
    try {
      final results = await _remoteDataSource.getFeaturedDestinations();
      return Right(results);
    } catch (e) {
      try {
        final cached = _localDataSource.getCachedDestinations();
        return Right(cached.where((d) => d.isFeatured).toList());
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }
  }
}
