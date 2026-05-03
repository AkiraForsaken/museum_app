import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class QuestionProgress extends StatelessWidget {
  const QuestionProgress({
    super.key,
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : current / total;
    final percent = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question $current of $total',
          style: AppText.eyebrow.copyWith(
            color: AppColors.inkSoft,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: AppColors.divider,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.brand,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$percent%',
              style: AppText.button.copyWith(color: AppColors.brand),
            ),
          ],
        ),
      ],
    );
  }
}
