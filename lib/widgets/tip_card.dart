import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum TipCardVariant { explorerTip, didYouKnow }

class TipCard extends StatelessWidget {
  const TipCard({
    super.key,
    required this.body,
    this.variant = TipCardVariant.explorerTip,
  });

  final String body;
  final TipCardVariant variant;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(variant);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceTip,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(13, 13, 13, 0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(config.icon, color: config.color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.label,
                  style: AppText.eyebrow.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(body, style: AppText.secondary.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _TipCardConfig _configFor(TipCardVariant variant) {
    switch (variant) {
      case TipCardVariant.explorerTip:
        return const _TipCardConfig(
          label: 'EXPLORER\'S TIP',
          icon: Icons.lightbulb_rounded,
          color: AppColors.brand,
        );
      case TipCardVariant.didYouKnow:
        return const _TipCardConfig(
          label: 'DID YOU KNOW?',
          icon: Icons.tips_and_updates_rounded,
          color: AppColors.brandDark,
        );
    }
  }
}

class _TipCardConfig {
  const _TipCardConfig({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}
