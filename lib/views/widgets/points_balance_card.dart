import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';

class PointsBalanceCard extends StatelessWidget {
  final double pointsBalance;
  final VoidCallback? onTap;
  final bool isExpanded;

  const PointsBalanceCard({
    super.key,
    required this.pointsBalance,
    this.onTap,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final balance = pointsBalance
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');

    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Row(
            children: [
              Image.asset(
                'assets/images/points_cat.png',
                width: isExpanded ? 120 : 85,
                height: isExpanded ? 120 : 85,
                fit: BoxFit.contain,

                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.pets,
                    color: AppColors.gold,
                    size: isExpanded ? 100 : 65,
                  );
                },
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      AppStrings.pointsBalance,
                      style: const TextStyle(
                        color: AppColors.textOnDark,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      balance,
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: isExpanded ? 34 : 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (onTap != null) ...[
                      const SizedBox(height: 8),

                      Text(
                        AppStrings.viewPointsHistory,
                        style: const TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              if (onTap != null)
                const Icon(Icons.chevron_right, color: AppColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}
