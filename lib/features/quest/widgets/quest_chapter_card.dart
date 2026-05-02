import 'package:flutter/material.dart';

import '../../../models/quest.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class QuestChapterCard extends StatelessWidget {
  const QuestChapterCard({super.key, required this.quest});

  final Quest quest;

  @override
  Widget build(BuildContext context) {
    final percent = (quest.progress * 100).round();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.05)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'CHAPTER ${quest.chapter}',
                style: AppText.eyebrow.copyWith(
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  quest.difficulty.toUpperCase(),
                  style: AppText.eyebrow.copyWith(
                    fontSize: 10,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            quest.chapterTitle,
            style: AppText.subheader.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Exploration Progress',
                style: AppText.secondary.copyWith(
                  fontSize: 12,
                  color: AppColors.inkSoft,
                ),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: AppText.eyebrow.copyWith(
                  fontSize: 12,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: quest.progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: const Color(0xFFE5E8EE),
              valueColor: const AlwaysStoppedAnimation(AppColors.brand),
            ),
          ),
        ],
      ),
    );
  }
}
