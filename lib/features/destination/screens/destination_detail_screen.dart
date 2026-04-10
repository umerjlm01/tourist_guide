import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/di/injection_container.dart';
import '../bloc/destination_bloc.dart';
import '../widgets/image_gallery.dart';
import '../widgets/rating_bar.dart';
import '../widgets/review_card.dart';

class DestinationDetailScreen extends StatefulWidget {
  final String destinationId;

  const DestinationDetailScreen({super.key, required this.destinationId});

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  late final DestinationBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<DestinationBloc>();
    _bloc.loadDestination(widget.destinationId);
  }

  @override
  void dispose() {
    _bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DestinationState>(
      stream: _bloc.stateStream,
      builder: (context, snapshot) {
        final state = snapshot.data ?? DestinationInitial();

        if (state is DestinationLoading || state is DestinationInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        if (state is DestinationError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _bloc.loadDestination(widget.destinationId),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final destination = state is DestinationLoaded
            ? state.destination
            : (state as DestinationFavoriteToggled).destination;
        final isFavorite = state is DestinationLoaded
            ? state.isFavorite
            : (state as DestinationFavoriteToggled).isFavorite;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // ── Image Hero + App Bar ─────────────────────────
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: AppColors.primary,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.4),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 16),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withValues(alpha: 0.4),
                      child: IconButton(
                        icon: const Icon(Icons.share_rounded,
                            color: Colors.white, size: 18),
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: ImageGallery(
                    imageUrls: destination.imageUrls,
                    heroTag: 'destination_${destination.id}',
                  ),
                ),
              ),

              // ── Content ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name + favorite
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              destination.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _FavoriteButton(
                            isFavorite: isFavorite,
                            onTap: () => _bloc.toggleFavorite(destination),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Category badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${destination.category.emoji} ${destination.category.label}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Location
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: AppColors.primary, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${destination.city}, ${destination.country}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          // Map button
                          ElevatedButton.icon(
                            onPressed: () => context.push(
                                '/map/${destination.id}?lat=${destination.latitude}&lng=${destination.longitude}&name=${Uri.encodeComponent(destination.name)}'),
                            icon: const Icon(Icons.map_rounded, size: 16),
                            label: const Text('View Map'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              textStyle: const TextStyle(fontSize: 13),
                              minimumSize: Size.zero,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Rating + reviews
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.cardDark
                              : AppColors.cardLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              destination.rating.toStringAsFixed(1),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: AppColors.accentGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RatingBarWidget(rating: destination.rating),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${destination.reviewCount.toStringAsFixed(0)} reviews',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Entry fee & hours
                      if (destination.entryFee != null ||
                          destination.openingHours != null)
                        _InfoRow(
                          children: [
                            if (destination.entryFee != null)
                              _InfoChip(
                                icon: Icons.attach_money_rounded,
                                label: destination.entryFee == 0
                                    ? 'Free Entry'
                                    : '${destination.currency ?? 'USD'} ${destination.entryFee!.toStringAsFixed(0)}',
                                color: AppColors.accentGreen,
                              ),
                            if (destination.openingHours != null)
                              _InfoChip(
                                icon: Icons.access_time_rounded,
                                label: destination.openingHours!,
                                color: AppColors.info,
                              ),
                          ],
                        ),
                      const SizedBox(height: 20),

                      // Tags
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: destination.tags
                            .map((tag) => Chip(
                                  label: Text('#$tag'),
                                  labelStyle: const TextStyle(fontSize: 12),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 20),

                      // Description
                      Text(
                        'About',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        destination.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.7,
                            ),
                      ),
                      const SizedBox(height: 24),

                      // Website link
                      if (destination.website != null)
                        OutlinedButton.icon(
                          onPressed: () => _launchUrl(destination.website!),
                          icon: const Icon(Icons.language_rounded, size: 18),
                          label: const Text('Official Website'),
                        ),
                      const SizedBox(height: 24),

                      // Reviews section
                      Row(
                        children: [
                          Text(
                            'Reviews',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${destination.reviews.length}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...destination.reviews
                          .map((r) => ReviewCard(review: r)),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────
class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const _FavoriteButton({required this.isFavorite, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isFavorite
              ? AppColors.accent.withValues(alpha: 0.15)
              : (Theme.of(context).brightness == Brightness.dark
                  ? AppColors.cardDark
                  : AppColors.cardLight),
          shape: BoxShape.circle,
          border: Border.all(
            color: isFavorite ? AppColors.accent : AppColors.borderLight,
          ),
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? AppColors.accent : null,
          size: 24,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final List<Widget> children;
  const _InfoRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: children,
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
