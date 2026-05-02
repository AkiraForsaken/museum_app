import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class ArtifactMetaRow extends StatelessWidget {
  const ArtifactMetaRow({
    super.key,
    required this.origin,
    required this.materials,
  });

  final String origin;
  final String materials;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetaCard(
            icon: _OriginFlag(origin: origin),
            label: 'ORIGIN',
            value: origin,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _MetaCard(
            icon: const Icon(
              Icons.diamond_outlined,
              size: 20,
              color: AppColors.brand,
            ),
            label: 'MATERIAL',
            value: materials,
          ),
        ),
      ],
    );
  }
}

class _MetaCard extends StatelessWidget {
  const _MetaCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(44, 47, 51, 0.05),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.brand.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: icon,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: AppText.eyebrow.copyWith(
              fontSize: 11,
              color: AppColors.inkSoft.withValues(alpha: 0.7),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppText.subheader.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _OriginFlag extends StatelessWidget {
  const _OriginFlag({required this.origin});

  final String origin;

  static const Map<String, String> _flags = {
    'Italy': '🇮🇹',
    'England': '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
    'Britain': '🇬🇧',
    'Ottoman Empire': '🇹🇷',
  };

  @override
  Widget build(BuildContext context) {
    final flag = _flags[origin];
    if (flag == null) {
      return const Icon(
        Icons.public_rounded,
        size: 20,
        color: AppColors.brand,
      );
    }
    return Text(flag, style: const TextStyle(fontSize: 18));
  }
}
