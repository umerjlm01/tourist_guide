import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Star rating display widget.
class RatingBarWidget extends StatelessWidget {
  final double rating;
  final double size;
  final Color color;

  const RatingBarWidget({
    super.key,
    required this.rating,
    this.size = 16,
    this.color = AppColors.accentGold,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final value = rating - index;
        IconData icon;
        if (value >= 1) {
          icon = Icons.star_rounded;
        } else if (value >= 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: color);
      }),
    );
  }
}
