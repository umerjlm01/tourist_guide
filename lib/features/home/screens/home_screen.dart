import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/di/injection_container.dart';
import '../bloc/home_bloc.dart';
import '../widgets/destination_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/shimmer_card.dart';
import '../../favorites/bloc/favorites_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeBloc _homeBloc;
  late final FavoritesBloc _favoritesBloc;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _homeBloc = sl<HomeBloc>();
    _favoritesBloc = sl<FavoritesBloc>();
    _favoritesBloc.loadFavorites();

    // Trigger pagination when user reaches bottom of list
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _homeBloc.loadMore();
    }
  }

  @override
  void dispose() {
    _homeBloc.dispose();
    _favoritesBloc.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: StreamBuilder<HomeState>(
          stream: _homeBloc.stateStream,
          builder: (context, homeSnapshot) {
            final homeState = homeSnapshot.data ?? HomeInitial();

            return StreamBuilder<FavoritesState>(
              stream: _favoritesBloc.stateStream,
              builder: (context, favSnapshot) {
                final Set<String> favoriteIds = {};
                if (favSnapshot.data is FavoritesLoaded) {
                  for (final d in (favSnapshot.data as FavoritesLoaded).favorites) {
                    favoriteIds.add(d.id);
                  }
                }

                return CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // ── App Bar ─────────────────────────────────────
                    SliverAppBar(
                      expandedHeight: 120,
                      floating: true,
                      snap: true,
                      pinned: false,
                      backgroundColor: Colors.transparent,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: isDark
                                  ? [
                                      const Color(0xFF0D1117),
                                      AppColors.primary.withValues(alpha: 0.3),
                                    ]
                                  : [
                                      AppColors.backgroundLight,
                                      AppColors.primary.withValues(alpha: 0.05),
                                    ],
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '🌍 Explore',
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? Colors.white
                                                : AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          'Discover amazing destinations',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: isDark
                                                ? Colors.white60
                                                : AppColors.textDark
                                                    .withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Profile / logout button
                                  IconButton(
                                    onPressed: () =>
                                        context.push('/profile'),
                                    icon: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        gradient: AppColors.primaryGradient,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const CircleAvatar(
                                        radius: 18,
                                        child: Icon(Icons.person_rounded,
                                            color: Colors.white, size: 20),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── Search Bar ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: SearchBarWidget(
                          controller: _searchController,
                          onChanged: _homeBloc.search,
                          onClear: _homeBloc.refresh,
                        ),
                      ),
                    ),

                    // ── Category Chips ──────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: CategoryChipRow(
                          selectedCategory: _homeBloc.currentCategory,
                          onCategorySelected: _homeBloc.selectCategory,
                        ),
                      ),
                    ),

                    // ── Featured carousel (only when loaded & no search) ─
                    if (homeState is HomeLoaded &&
                        homeState.featured.isNotEmpty &&
                        _searchController.text.isEmpty)
                      SliverToBoxAdapter(
                        child: _FeaturedCarousel(
                          destinations: homeState.featured,
                          favoriteIds: favoriteIds,
                          onFavoriteTap: (d) =>
                              _favoritesBloc.toggleFavorite(d),
                        ),
                      ),

                    // ── Section title ───────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                        child: Row(
                          children: [
                            Text(
                              _searchController.text.isNotEmpty
                                  ? 'Search Results'
                                  : 'All Destinations',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (homeState is HomeSearchResult) ...[
                              const SizedBox(width: 8),
                              Text(
                                '(${(homeState).results.length})',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // ── Main Content ────────────────────────────────
                    _buildMainContent(homeState, favoriteIds),

                    // ── Load more indicator ─────────────────────────
                    if (homeState is HomeLoaded && homeState.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primary),
                          ),
                        ),
                      ),

                    const SliverToBoxAdapter(child: SizedBox(height: 80)),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMainContent(HomeState state, Set<String> favoriteIds) {
    if (state is HomeLoading) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => const ShimmerCard(),
            childCount: 5,
          ),
        ),
      );
    }

    if (state is HomeError) {
      return SliverFillRemaining(
        child: _ErrorView(
          message: state.message,
          onRetry: _homeBloc.refresh,
        ),
      );
    }

    if (state is HomeSearching) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state is HomeSearchResult) {
      if (state.results.isEmpty) {
        return SliverFillRemaining(
          child: _EmptySearchView(query: state.query),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => DestinationCard(
              destination: state.results[i],
              isFavorite: favoriteIds.contains(state.results[i].id),
              onFavoriteTap: () => _favoritesBloc.toggleFavorite(state.results[i]),
            ),
            childCount: state.results.length,
          ),
        ),
      );
    }

    if (state is HomeLoaded) {
      if (state.destinations.isEmpty) {
        return const SliverFillRemaining(
          child: Center(
            child: Text('No destinations found in this category.'),
          ),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => DestinationCard(
              destination: state.destinations[i],
              isFavorite: favoriteIds.contains(state.destinations[i].id),
              onFavoriteTap: () =>
                  _favoritesBloc.toggleFavorite(state.destinations[i]),
            ),
            childCount: state.destinations.length,
          ),
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }
}

// ── Featured Carousel ─────────────────────────────────────────────
class _FeaturedCarousel extends StatefulWidget {
  final List destinations;
  final Set<String> favoriteIds;
  final Function(dynamic) onFavoriteTap;

  const _FeaturedCarousel({
    required this.destinations,
    required this.favoriteIds,
    required this.onFavoriteTap,
  });

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              Text(
                '⭐ Featured',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              // Page indicator
              Row(
                children: List.generate(
                  widget.destinations.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _currentIndex ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _currentIndex
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: PageView.builder(
            padEnds: false,
            controller: PageController(viewportFraction: 0.85),
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemCount: widget.destinations.length,
            itemBuilder: (context, index) {
              final dest = widget.destinations[index];
              return GestureDetector(
                onTap: () => context.push('/destination/${dest.id}'),
                child: Container(
                  margin: const EdgeInsets.only(right: 12, left: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        CachedNetworkImage(
                          imageUrl: dest.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 200,
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration:
                                const BoxDecoration(gradient: AppColors.heroGradient),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dest.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_rounded,
                                      color: Colors.white70, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${dest.city}, ${dest.country}',
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Helper Widgets ─────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchView extends StatelessWidget {
  final String query;
  const _EmptySearchView({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'No results for "$query"',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different keyword or category',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
