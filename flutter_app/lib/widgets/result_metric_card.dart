import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Highlighted metric tile used to present calculated tractor outputs.
class ResultMetricCard extends StatelessWidget {
  const ResultMetricCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.accentColor = AppColors.primaryGreen,
    this.highlighted = false,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color accentColor;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final background = highlighted
        ? accentColor.withValues(alpha: 0.08)
        : AppColors.cardSurface;
    final borderColor = highlighted
        ? accentColor.withValues(alpha: 0.45)
        : AppColors.borderSubtle;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: highlighted ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: accentColor),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: highlighted ? 26 : 19,
              fontWeight: FontWeight.w800,
              color: highlighted ? accentColor : AppColors.textPrimary,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
