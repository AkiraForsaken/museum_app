import 'package:flutter/material.dart';

import '../../../models/artifact.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import 'artifact_card.dart';

class FeaturedArtifactsStrip extends StatelessWidget {
  const FeaturedArtifactsStrip({
    super.key,
    required this.artifacts,
    required this.onArtifactTap,
    this.onViewAll,
  });

  final List<Artifact> artifacts;
  final ValueChanged<String> onArtifactTap;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Featured Artifacts',
                style: AppText.subheader.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: Text(
                'View all',
                style: AppText.button.copyWith(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 222,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16, right: 16),
            itemBuilder: (context, index) {
              final artifact = artifacts[index];
              return ArtifactCard(
                artifact: artifact,
                onTap: () => onArtifactTap(artifact.id),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemCount: artifacts.length,
          ),
        ),
      ],
    );
  }
}
