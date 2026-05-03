import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/info_chip.dart';

class ScanArtifactScreen extends ConsumerWidget {
  const ScanArtifactScreen({super.key, required this.artifactId});

  final String artifactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artifactAsync = ref.watch(artifactByIdProvider(artifactId));
    final activeQuestAsync = ref.watch(activeQuestProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: artifactAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (artifact) {
          final activeQuest = activeQuestAsync.maybeWhen(
            data: (quest) => quest,
            orElse: () => null,
          );
          final canMarkDiscovered = activeQuest?.targetArtifactId == artifactId;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                const _ArtifactSuccessBanner(title: 'Scan Successful'),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: SizedBox(
                    height: 360,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: artifact.heroImageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, _) =>
                              Container(color: AppColors.surfaceAlt),
                          errorWidget: (context, _, error) => Container(
                            color: AppColors.surfaceAlt,
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.brand,
                              size: 48,
                            ),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color.fromRGBO(0, 0, 0, 0.75),
                              ],
                              stops: [0.3, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 22,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: artifact.tags
                                    .map((tag) => InfoChip(label: tag))
                                    .toList(),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                artifact.name,
                                style: AppText.pageTitle.copyWith(
                                  color: AppColors.surface,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Artifact identified.',
                  style: AppText.sectionHeader.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Review its details, then mark it as discovered if it completes your active challenge.',
                  style: AppText.body.copyWith(color: AppColors.inkSoft),
                ),
                const SizedBox(height: 24),
                if (canMarkDiscovered) ...[
                  _ArtifactPrimaryAction(
                    label: 'Mark as Discovered',
                    onTap: () =>
                        context.go('/quests/${activeQuest!.id}/complete'),
                  ),
                  const SizedBox(height: 14),
                ],
                _ArtifactPrimaryAction(
                  label: 'View Details',
                  onTap: () => context.go('/artifacts/$artifactId'),
                ),
                const SizedBox(height: 14),
                _ArtifactSecondaryAction(
                  label: 'Scan Another',
                  onTap: () => context.go('/scan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ArtifactSuccessBanner extends StatelessWidget {
  const _ArtifactSuccessBanner({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.success),
          const SizedBox(width: 12),
          Text(
            title,
            style: AppText.button.copyWith(
              color: AppColors.success,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtifactPrimaryAction extends StatelessWidget {
  const _ArtifactPrimaryAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        child: Text(
          label,
          style: AppText.button.copyWith(
            color: AppColors.surface,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ArtifactSecondaryAction extends StatelessWidget {
  const _ArtifactSecondaryAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brand,
          side: const BorderSide(color: AppColors.divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        child: Text(
          label,
          style: AppText.button.copyWith(
            color: AppColors.brand,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
