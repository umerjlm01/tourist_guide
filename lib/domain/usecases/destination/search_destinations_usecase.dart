import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../entities/destination.dart';
import '../../entities/category.dart';
import '../../repositories/destination_repository.dart';

/// Use case: Search destinations by a query string.
///
/// Called by HomeBloc's debounced search stream.
class SearchDestinationsUseCase {
  final DestinationRepository _repository;

  SearchDestinationsUseCase(this._repository);

  Future<Either<Failure, List<Destination>>> call({
    required String query,
    DestinationCategoryType? categoryType,
  }) {
    return _repository.searchDestinations(
      query: query,
      categoryType: categoryType,
    );
  }
}
