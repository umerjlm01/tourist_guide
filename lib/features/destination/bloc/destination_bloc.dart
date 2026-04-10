import 'package:rxdart/rxdart.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/usecases/destination/get_destination_detail_usecase.dart';
import '../../../domain/usecases/favorites/favorites_usecases.dart';
import '../../../core/error/failures.dart';

// ─────────────────────────────────────────────────────────────
// STATES
// ─────────────────────────────────────────────────────────────
abstract class DestinationState {}

class DestinationInitial extends DestinationState {}
class DestinationLoading extends DestinationState {}
class DestinationLoaded extends DestinationState {
  final Destination destination;
  final bool isFavorite;
  DestinationLoaded({required this.destination, required this.isFavorite});
}
class DestinationError extends DestinationState {
  final String message;
  DestinationError(this.message);
}
class DestinationFavoriteToggled extends DestinationState {
  final Destination destination;
  final bool isFavorite;
  DestinationFavoriteToggled({required this.destination, required this.isFavorite});
}

// ─────────────────────────────────────────────────────────────
// DESTINATION BLOC
//
// BehaviorSubject for:
//   • _idSubject: destination ID input sink
//   • _stateSubject: output state stream
//   • _favoriteSubject: toggle favorite actions
// ─────────────────────────────────────────────────────────────
class DestinationBloc {
  final GetDestinationDetailUseCase _getDetailUseCase;
  final ToggleFavoriteUseCase _toggleFavoriteUseCase;
  final IsFavoriteUseCase _isFavoriteUseCase;

  /// Input: receives destination IDs to load.
  final BehaviorSubject<String> _idSubject = BehaviorSubject<String>();

  /// Input: receives favorite toggle signals.
  final BehaviorSubject<Destination> _favoriteSubject =
      BehaviorSubject<Destination>();

  /// Output: emits state updates to the UI.
  final BehaviorSubject<DestinationState> _stateSubject =
      BehaviorSubject<DestinationState>.seeded(DestinationInitial());

  // ── Public Inputs ───────────────────────────────────────────

  /// Load a destination by its ID.
  void loadDestination(String id) => _idSubject.add(id);

  /// Toggle the favorite status for a destination.
  void toggleFavorite(Destination destination) =>
      _favoriteSubject.add(destination);

  // ── Public Output ───────────────────────────────────────────
  Stream<DestinationState> get stateStream => _stateSubject.stream;

  DestinationBloc({
    required GetDestinationDetailUseCase getDetailUseCase,
    required ToggleFavoriteUseCase toggleFavoriteUseCase,
    required IsFavoriteUseCase isFavoriteUseCase,
  })  : _getDetailUseCase = getDetailUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase,
        _isFavoriteUseCase = isFavoriteUseCase {
    // switchMap: cancels any in-flight detail load when a new ID arrives.
    _idSubject
        .switchMap<DestinationState>(_loadDetail)
        .listen(_stateSubject.add);

    // switchMap on favorites: if user taps rapidly only last tap is processed.
    _favoriteSubject
        .switchMap<DestinationState>(_toggleFav)
        .listen(_stateSubject.add);
  }

  Stream<DestinationState> _loadDetail(String id) async* {
    yield DestinationLoading();
    final result = await _getDetailUseCase(id);
    yield await result.fold<Future<DestinationState>>(
      (Failure failure) async => DestinationError(failure.message),
      (Destination destination) async {
        final isFav = await _isFavoriteUseCase(destination.id);
        return DestinationLoaded(destination: destination, isFavorite: isFav);
      },
    );
  }

  Stream<DestinationState> _toggleFav(Destination destination) async* {
    final result = await _toggleFavoriteUseCase(destination);
    yield result.fold<DestinationState>(
      (Failure failure) => DestinationError(failure.message),
      (bool isFav) =>
          DestinationFavoriteToggled(destination: destination, isFavorite: isFav),
    );
  }

  void dispose() {
    _idSubject.close();
    _favoriteSubject.close();
    _stateSubject.close();
  }
}
