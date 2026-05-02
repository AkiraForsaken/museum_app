import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class RewardSummaryCard extends StatelessWidget {
  const RewardSummaryCard({
    super.key,
    required this.points,
    this.badgeCount = 2,
  });

  final int points;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEEF1F6)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.success,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MISSION COMPLETION REWARD',
                  style: AppText.eyebrow.copyWith(
                    fontSize: 9,
                    color: AppColors.inkSoft,
                    letterSpacing: -0.45,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '+$points EXP Point',
                  style: AppText.subheader.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 24 + (badgeCount > 1 ? (badgeCount - 1) * 18.0 : 0),
            height: 24,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < badgeCount; i++)
                  Positioned(
                    left: i * 18.0,
                    child: _BadgeCircle(isStar: i.isOdd),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCircle extends StatelessWidget {
  const _BadgeCircle({required this.isStar});

  final bool isStar;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5E8EE)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Icon(
        isStar ? Icons.star_rounded : Icons.workspace_premium_rounded,
        size: 12,
        color: AppColors.brand,
      ),
    );
  }
}
