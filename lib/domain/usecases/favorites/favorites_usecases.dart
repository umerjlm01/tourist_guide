import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../entities/destination.dart';
import '../../repositories/favorites_repository.dart';

/// Use case: Get all saved favorites.
class GetFavoritesUseCase {
  final FavoritesRepository _repository;

  GetFavoritesUseCase(this._repository);

  Future<Either<Failure, List<Destination>>> call() {
    return _repository.getFavorites();
  }
}

/// Use case: Toggle a destination's favorite status.
///
/// If already a favorite → remove. Otherwise → add.
class ToggleFavoriteUseCase {
  final FavoritesRepository _repository;

  ToggleFavoriteUseCase(this._repository);

  Future<Either<Failure, bool>> call(Destination destination) async {
    final isFav = await _repository.isFavorite(destination.id);
    if (isFav) {
      final result = await _repository.removeFavorite(destination.id);
      return result.fold(
        (failure) => Left(failure),
        (_) => const Right(false), // now NOT a favorite
      );
    } else {
      final result = await _repository.addFavorite(destination);
      return result.fold(
        (failure) => Left(failure),
        (_) => const Right(true), // now IS a favorite
      );
    }
  }
}

/// Use case: Check if a specific destination is in favorites.
class IsFavoriteUseCase {
  final FavoritesRepository _repository;

  IsFavoriteUseCase(this._repository);

  Future<bool> call(String destinationId) {
    return _repository.isFavorite(destinationId);
  }
}
