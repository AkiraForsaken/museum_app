import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class CompletionBanner extends StatelessWidget {
  const CompletionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.symmetric(vertical: 16),
      alignment: Alignment.center,
      child: Text(
        'Mission Complete',
        style: AppText.sectionHeader.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.brand,
          letterSpacing: -1.2,
        ),
      ),
    );
  }
}
