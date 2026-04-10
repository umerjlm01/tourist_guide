import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/repositories/favorites_repository.dart';
import '../datasources/local/hive_local_datasource.dart';
import '../models/destination_model.dart';

/// Hive-backed implementation of [FavoritesRepository].
///
/// All favorites are stored locally in a Hive box and survive app restarts.
class FavoritesRepositoryImpl implements FavoritesRepository {
  final HiveLocalDataSource _localDataSource;

  FavoritesRepositoryImpl({required HiveLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Either<Failure, List<Destination>>> getFavorites() async {
    try {
      final favorites = _localDataSource.getFavorites();
      return Right(favorites);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addFavorite(Destination destination) async {
    try {
      final model = DestinationModel.fromEntity(destination);
      await _localDataSource.saveFavorite(model);
      return const Right(unit);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeFavorite(String destinationId) async {
    try {
      await _localDataSource.removeFavorite(destinationId);
      return const Right(unit);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<bool> isFavorite(String destinationId) async {
    return _localDataSource.isFavorite(destinationId);
  }
}
