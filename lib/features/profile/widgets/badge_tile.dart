import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../models/badge.dart' as app_model;
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class BadgeTile extends StatelessWidget {
  const BadgeTile({super.key, required this.badge});

  final app_model.Badge badge;

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(
      child: CachedNetworkImage(
        imageUrl: badge.iconUrl,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        placeholder: (context, _) => Container(color: AppColors.surfaceAlt),
        errorWidget: (context, _, error) => Container(
          color: AppColors.surfaceAlt,
          child: const Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.brand,
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorFiltered(
          colorFilter: badge.earned
              ? const ColorFilter.mode(Colors.transparent, BlendMode.srcOver)
              : const ColorFilter.matrix(<double>[
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  0,
                ]),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: badge.earned
                  ? AppColors.brand.withValues(alpha: 0.08)
                  : AppColors.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: image,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 72,
          child: Text(
            badge.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: badge.earned ? AppColors.ink : AppColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}
