import 'package:rxdart/rxdart.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/destination.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/usecases/destination/get_destinations_usecase.dart';
import '../../../domain/usecases/destination/search_destinations_usecase.dart';
import '../../../core/error/failures.dart';

// ─────────────────────────────────────────────────────────────
// HOME STATES
// ─────────────────────────────────────────────────────────────
abstract class HomeState {}

class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final List<Destination> destinations;
  final List<Destination> featured;
  final bool hasMore;
  final bool isLoadingMore;
  HomeLoaded({
    required this.destinations,
    required this.featured,
    this.hasMore = true,
    this.isLoadingMore = false,
  });
}
class HomeSearching extends HomeState {}
class HomeSearchResult extends HomeState {
  final List<Destination> results;
  final String query;
  HomeSearchResult({required this.results, required this.query});
}
class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

// ─────────────────────────────────────────────────────────────
// HOME BLOC — RxDart BehaviorSubject with:
//   • debounceTime(400ms) on search stream
//   • switchMap to cancel stale search requests
//   • flatMap/asyncMap for pagination
//   • distinct() to skip redundant category changes
// ─────────────────────────────────────────────────────────────
class HomeBloc {
  final GetDestinationsUseCase _getDestinationsUseCase;
  final GetFeaturedDestinationsUseCase _getFeaturedUseCase;
  final SearchDestinationsUseCase _searchUseCase;

  // ── Internal subjects ────────────────────────────────────────

  /// Search input — debounced before hitting the use case.
  final BehaviorSubject<String> _searchSubject = BehaviorSubject<String>.seeded('');

  /// Category filter — distinct() prevents reloading on same category tap.
  final BehaviorSubject<DestinationCategoryType> _categorySubject =
      BehaviorSubject<DestinationCategoryType>.seeded(DestinationCategoryType.all);

  /// Page number for pagination.
  final BehaviorSubject<int> _pageSubject = BehaviorSubject<int>.seeded(1);

  /// Output state stream — replays latest to new subscribers.
  final BehaviorSubject<HomeState> _stateSubject =
      BehaviorSubject<HomeState>.seeded(HomeInitial());

  // State tracked internally for pagination
  List<Destination> _currentDestinations = [];
  List<Destination> _featuredDestinations = [];
  int _currentPage = 1;
  DestinationCategoryType _currentCategory = DestinationCategoryType.all;
  bool _hasMore = true;

  // ── Public Inputs (Sinks) ─────────────────────────────────────

  /// Push a search query — automatically debounced 400ms.
  void search(String query) => _searchSubject.add(query);

  /// Push a category filter — no-op if same category.
  void selectCategory(DestinationCategoryType category) =>
      _categorySubject.add(category);

  /// Trigger next page load.
  void loadMore() {
    if (!_hasMore) return;
    _pageSubject.add(++_currentPage);
  }

  /// Reload from page 1.
  void refresh() {
    _currentPage = 1;
    _currentDestinations = [];
    _hasMore = true;
    _pageSubject.add(1);
  }

  // ── Public Outputs ─────────────────────────────────────────────

  /// Widgets subscribe to this stream via StreamBuilder.
  Stream<HomeState> get stateStream => _stateSubject.stream;

  /// Current search query value.
  String get currentSearch => _searchSubject.value;

  /// Current active category.
  DestinationCategoryType get currentCategory => _categorySubject.value;

  HomeBloc({
    required GetDestinationsUseCase getDestinationsUseCase,
    required GetFeaturedDestinationsUseCase getFeaturedUseCase,
    required SearchDestinationsUseCase searchUseCase,
  })  : _getDestinationsUseCase = getDestinationsUseCase,
        _getFeaturedUseCase = getFeaturedUseCase,
        _searchUseCase = searchUseCase {
    _initStreams();
    // Load initial data immediately on creation.
    _loadFeatured();
    _loadPage(1, DestinationCategoryType.all);
  }

  void _initStreams() {
    // ── SEARCH STREAM ─────────────────────────────────────────
    // debounceTime: waits 400ms after last keystroke before searching.
    // switchMap: cancels the previous search request when a new query arrives.
    // distinct: skips identical consecutive queries.
    _searchSubject
        .distinct()
        .debounceTime(
            const Duration(milliseconds: AppConstants.searchDebounceMs))
        .switchMap<HomeState>(_performSearch)
        .listen((state) {
      _stateSubject.add(state);
    });

    // ── CATEGORY STREAM ───────────────────────────────────────
    // distinct: prevents re-fetching if user taps the same chip.
    _categorySubject
        .distinct()
        .skip(1) // skip the initial seeded value
        .listen((category) {
      _currentCategory = category;
      _currentPage = 1;
      _currentDestinations = [];
      _hasMore = true;
      _loadPage(1, category);
    });

    // ── PAGINATION STREAM ─────────────────────────────────────
    // asyncMap: processes one page request at a time.
    _pageSubject
        .skip(1) // skip initial seed
        .listen((page) {
      _loadPage(page, _currentCategory);
    });
  }

  /// Stream transformer for search: emits HomeSearching → HomeSearchResult.
  Stream<HomeState> _performSearch(String query) async* {
    if (query.trim().isEmpty) {
      // If search cleared, restore the main list
      yield HomeLoaded(
        destinations: _currentDestinations,
        featured: _featuredDestinations,
        hasMore: _hasMore,
      );
      return;
    }
    yield HomeSearching();
    final result = await _searchUseCase(
        query: query, categoryType: _currentCategory);
    yield result.fold<HomeState>(
      (Failure failure) => HomeError(failure.message),
      (List<Destination> destinations) =>
          HomeSearchResult(results: destinations, query: query),
    );
  }

  /// Loads a page of destinations; accumulates for infinite scroll.
  Future<void> _loadPage(int page, DestinationCategoryType category) async {
    if (page == 1) {
      _stateSubject.add(HomeLoading());
    } else {
      // Show current list + loading indicator at bottom
      _stateSubject.add(HomeLoaded(
        destinations: _currentDestinations,
        featured: _featuredDestinations,
        hasMore: true,
        isLoadingMore: true,
      ));
    }

    final result = await _getDestinationsUseCase(
      page: page,
      pageSize: AppConstants.pageSize,
      categoryType: category == DestinationCategoryType.all ? null : category,
    );

    result.fold<void>(
      (Failure failure) => _stateSubject.add(HomeError(failure.message)),
      (List<Destination> destinations) {
        if (page == 1) {
          _currentDestinations = destinations;
        } else {
          _currentDestinations = [..._currentDestinations, ...destinations];
        }
        _hasMore = destinations.length == AppConstants.pageSize;
        _stateSubject.add(HomeLoaded(
          destinations: _currentDestinations,
          featured: _featuredDestinations,
          hasMore: _hasMore,
          isLoadingMore: false,
        ));
      },
    );
  }

  Future<void> _loadFeatured() async {
    final result = await _getFeaturedUseCase();
    result.fold(
      (_) {},
      (featured) {
        _featuredDestinations = featured;
        // Re-emit state with featured populated
        final current = _stateSubject.value;
        if (current is HomeLoaded) {
          _stateSubject.add(HomeLoaded(
            destinations: current.destinations,
            featured: featured,
            hasMore: current.hasMore,
          ));
        }
      },
    );
  }

  void dispose() {
    _searchSubject.close();
    _categorySubject.close();
    _pageSubject.close();
    _stateSubject.close();
  }
}
