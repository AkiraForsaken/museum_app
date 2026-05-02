import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class StorylineCard extends StatelessWidget {
  const StorylineCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.brand,
              ),
              const SizedBox(width: 8),
              Text(
                'STORYLINE',
                style: AppText.eyebrow.copyWith(
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            '"$text"',
            style: AppText.secondary.copyWith(
              fontSize: 14,
              height: 1.625,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
