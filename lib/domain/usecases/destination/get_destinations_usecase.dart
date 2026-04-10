import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../entities/destination.dart';
import '../../entities/category.dart';
import '../../repositories/destination_repository.dart';

/// Use case: Get a paginated page of destinations.
///
/// Called by HomeBloc whenever a new page is requested.
/// Returns `Either<Failure, List<Destination>>`.
class GetDestinationsUseCase {
  final DestinationRepository _repository;

  GetDestinationsUseCase(this._repository);

  Future<Either<Failure, List<Destination>>> call({
    int page = 1,
    int pageSize = 10,
    DestinationCategoryType? categoryType,
  }) {
    return _repository.getDestinations(
      page: page,
      pageSize: pageSize,
      categoryType: categoryType,
    );
  }
}

/// Use case: Get featured destinations for the home hero section.
class GetFeaturedDestinationsUseCase {
  final DestinationRepository _repository;

  GetFeaturedDestinationsUseCase(this._repository);

  Future<Either<Failure, List<Destination>>> call() {
    return _repository.getFeaturedDestinations();
  }
}
