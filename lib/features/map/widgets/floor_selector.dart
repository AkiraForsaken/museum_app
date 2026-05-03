import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class FloorSelector extends StatelessWidget {
  const FloorSelector({
    super.key,
    required this.selectedFloor,
    required this.onSelected,
  });

  final int selectedFloor;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(3, (index) {
        final floor = index + 1;
        final isSelected = selectedFloor == floor;
        return ChoiceChip(
          label: Text('Floor $floor'),
          selected: isSelected,
          onSelected: (_) => onSelected(floor),
          labelStyle: AppText.button.copyWith(
            color: isSelected ? AppColors.surface : AppColors.inkSoft,
            fontWeight: FontWeight.w700,
          ),
          selectedColor: AppColors.brand,
          backgroundColor: AppColors.surfaceAlt,
          side: BorderSide(
            color: isSelected ? AppColors.brand : AppColors.divider,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          showCheckmark: false,
        );
      }),
    );
  }
}
