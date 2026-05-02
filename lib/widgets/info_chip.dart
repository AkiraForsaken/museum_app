import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum InfoChipVariant { filled, outlined }

class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    this.variant = InfoChipVariant.filled,
  });

  final String label;
  final InfoChipVariant variant;

  @override
  Widget build(BuildContext context) {
    final isFilled = variant == InfoChipVariant.filled;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isFilled ? AppColors.brand : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isFilled ? AppColors.brand : AppColors.divider,
        ),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppText.eyebrow.copyWith(
          color: isFilled ? AppColors.surface : AppColors.brand,
          fontSize: 10,
          height: 1.5,
        ),
      ),
    );
  }
}
