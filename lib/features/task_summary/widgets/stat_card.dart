import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1F6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppText.eyebrow.copyWith(
              fontSize: 12,
              color: AppColors.inkSoft,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppText.pageTitle.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
