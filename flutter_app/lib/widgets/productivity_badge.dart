import 'package:flutter/material.dart';

import '../models/productivity_rating.dart';
import '../theme/app_colors.dart';

/// Compact color-coded badge displaying a [ProductivityRating].
class ProductivityBadge extends StatelessWidget {
  const ProductivityBadge({
    super.key,
    required this.rating,
    this.compact = false,
  });

  final ProductivityRating rating;
  final bool compact;

  Color get _color => switch (rating) {
        ProductivityRating.low => AppColors.ratingLow,
        ProductivityRating.average => AppColors.ratingAverage,
        ProductivityRating.high => AppColors.ratingHigh,
        ProductivityRating.excellent => AppColors.ratingExcellent,
      };

  IconData get _icon => switch (rating) {
        ProductivityRating.low => Icons.trending_down_rounded,
        ProductivityRating.average => Icons.trending_flat_rounded,
        ProductivityRating.high => Icons.trending_up_rounded,
        ProductivityRating.excellent => Icons.bolt_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 14 : 16, color: color),
          const SizedBox(width: 4),
          Text(
            rating.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
