import 'package:rxdart/rxdart.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/usecases/favorites/favorites_usecases.dart';
import '../../../core/error/failures.dart';

// ─────────────────────────────────────────────────────────────
// STATES
// ─────────────────────────────────────────────────────────────
abstract class FavoritesState {}

class FavoritesInitial extends FavoritesState {}
class FavoritesLoading extends FavoritesState {}
class FavoritesLoaded extends FavoritesState {
  final List<Destination> favorites;
  FavoritesLoaded(this.favorites);
}
class FavoritesEmpty extends FavoritesState {}
class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message);
}

// ─────────────────────────────────────────────────────────────
// FAVORITES BLOC
//
// BehaviorSubject replays the latest favorites list to any
// new subscriber (e.g. when navigating back to FavoritesScreen).
// ─────────────────────────────────────────────────────────────
class FavoritesBloc {
  final GetFavoritesUseCase _getFavoritesUseCase;
  final ToggleFavoriteUseCase _toggleFavoriteUseCase;

  /// Input: receives Destination objects to toggle.
  final BehaviorSubject<Destination> _toggleSubject = BehaviorSubject<Destination>();

  /// Input: receives load signals.
  final BehaviorSubject<void> _loadSubject = BehaviorSubject<void>();

  /// Output: replays latest list of favorites.
  final BehaviorSubject<FavoritesState> _stateSubject =
      BehaviorSubject<FavoritesState>.seeded(FavoritesInitial());

  // ── Public Inputs ───────────────────────────────────────────

  void loadFavorites() => _loadSubject.add(null);

  void toggleFavorite(Destination destination) =>
      _toggleSubject.add(destination);

  // ── Public Output ───────────────────────────────────────────

  /// Widgets listen here — BehaviorSubject replays current state.
  Stream<FavoritesState> get stateStream => _stateSubject.stream;

  FavoritesBloc({
    required GetFavoritesUseCase getFavoritesUseCase,
    required ToggleFavoriteUseCase toggleFavoriteUseCase,
  })  : _getFavoritesUseCase = getFavoritesUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase {
    // Load favorites whenever a load signal arrives.
    _loadSubject
        .switchMap<FavoritesState>(_doLoad)
        .listen(_stateSubject.add);

    // Toggle favorite and reload the list after toggling.
    _toggleSubject
        .switchMap<FavoritesState>(_doToggle)
        .listen(_stateSubject.add);
  }

  Stream<FavoritesState> _doLoad(void _) async* {
    yield FavoritesLoading();
    final result = await _getFavoritesUseCase();
    yield result.fold<FavoritesState>(
      (Failure failure) => FavoritesError(failure.message),
      (List<Destination> fav) => fav.isEmpty ? FavoritesEmpty() : FavoritesLoaded(fav),
    );
  }

  Stream<FavoritesState> _doToggle(Destination destination) async* {
    await _toggleFavoriteUseCase(destination);
    // After toggle, reload the entire favorites list
    final result = await _getFavoritesUseCase();
    yield result.fold<FavoritesState>(
      (Failure failure) => FavoritesError(failure.message),
      (List<Destination> fav) => fav.isEmpty ? FavoritesEmpty() : FavoritesLoaded(fav),
    );
  }

  void dispose() {
    _toggleSubject.close();
    _loadSubject.close();
    _stateSubject.close();
  }
}
