import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/destination.dart';
import '../entities/category.dart';

/// Abstract contract for the destination repository.
/// The domain layer depends on this interface — not on any data-layer impl.
abstract class DestinationRepository {
  /// Fetches a paginated list of destinations.
  /// [page] is 1-indexed. [categoryType] filters by category (null = all).
  Future<Either<Failure, List<Destination>>> getDestinations({
    int page = 1,
    int pageSize = 10,
    DestinationCategoryType? categoryType,
  });

  /// Searches destinations by [query] string.
  Future<Either<Failure, List<Destination>>> searchDestinations({
    required String query,
    DestinationCategoryType? categoryType,
  });

  /// Fetches full details for a single destination.
  Future<Either<Failure, Destination>> getDestinationById(String id);

  /// Returns featured destinations for the hero carousel.
  Future<Either<Failure, List<Destination>>> getFeaturedDestinations();
}
