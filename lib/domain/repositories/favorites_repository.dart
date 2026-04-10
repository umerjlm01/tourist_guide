import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/destination.dart';

/// Abstract contract for the favorites repository.
/// Favorites are persisted locally (Hive) and survive app restarts.
abstract class FavoritesRepository {
  /// Returns all favorited destinations.
  Future<Either<Failure, List<Destination>>> getFavorites();

  /// Adds a destination to favorites.
  Future<Either<Failure, Unit>> addFavorite(Destination destination);

  /// Removes a destination from favorites.
  Future<Either<Failure, Unit>> removeFavorite(String destinationId);

  /// Returns true if the destination is in favorites.
  Future<bool> isFavorite(String destinationId);
}
