import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../entities/destination.dart';
import '../../repositories/destination_repository.dart';

/// Use case: Get full details for a single destination by its ID.
class GetDestinationDetailUseCase {
  final DestinationRepository _repository;

  GetDestinationDetailUseCase(this._repository);

  Future<Either<Failure, Destination>> call(String id) {
    return _repository.getDestinationById(id);
  }
}
