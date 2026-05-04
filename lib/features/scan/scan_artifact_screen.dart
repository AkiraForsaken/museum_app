import '../../widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/info_chip.dart';
import '../quest/widgets/mission_guide_card.dart';

class ScanArtifactScreen extends ConsumerStatefulWidget {
  const ScanArtifactScreen({super.key, required this.artifactId});

  final String artifactId;

  @override
  ConsumerState<ScanArtifactScreen> createState() => _ScanArtifactScreenState();
}

class _ScanArtifactScreenState extends ConsumerState<ScanArtifactScreen> {
  @override
  void initState() {
    super.initState();
    // Landing on a scanned-artifact screen counts as having visited it —
    // mark immediately so the active mission progresses without the user
    // having to tap "Mark as Discovered" manually. Idempotent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(markArtifactVisitedActionProvider)(widget.artifactId);
    });
  }

  String get artifactId => widget.artifactId;

  @override
  Widget build(BuildContext context) {
    final artifactAsync = ref.watch(artifactByIdProvider(artifactId));
    final activeQuestAsync = ref.watch(activeQuestProvider);
    final challengeAsync = ref.watch(challengeForArtifactProvider(artifactId));
    final hasChallenge = challengeAsync.maybeWhen(
      data: (ch) => ch != null,
      orElse: () => false,
    );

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
          // Quest Checkpoint variant fires for both single-artifact targets
          // and room-only quests where this artifact lives in the target room.
          final isExactTarget = activeQuest?.targetArtifactId == artifactId;
          final isInTargetRoom =
              activeQuest != null &&
              activeQuest.targetArtifactId == null &&
              artifact.roomId == activeQuest.targetRoomId;
          final canMarkDiscovered = isExactTarget || isInTargetRoom;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                _ArtifactSuccessBanner(
                  title: canMarkDiscovered
                      ? 'Quest Checkpoint Found!'
                      : 'Scan Successful',
                  isCheckpoint: canMarkDiscovered,
                ),
                const SizedBox(height: 16),
                const MissionGuideCard(),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: SizedBox(
                    height: 360,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppImage(
                          path: artifact.heroImageUrl,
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
                  canMarkDiscovered
                      ? 'Mission target reached.'
                      : 'Artifact identified.',
                  style: AppText.sectionHeader.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  canMarkDiscovered
                      ? (hasChallenge
                            ? "You've found the artifact for \"${activeQuest!.title}\". Take the bonus challenge or mark as discovered to claim your reward."
                            : "You've found the artifact for \"${activeQuest!.title}\". Mark it as discovered to claim your reward.")
                      : 'Review its details, then mark it as discovered if it completes your active challenge.',
                  style: AppText.body.copyWith(color: AppColors.inkSoft),
                ),
                const SizedBox(height: 24),
                if (canMarkDiscovered) ...[
                  if (hasChallenge) ...[
                    _ArtifactPrimaryAction(
                      label: 'Take Challenge (+150 bonus pts)',
                      onTap: () => context.push('/challenges/$artifactId'),
                    ),
                    const SizedBox(height: 14),
                    _ArtifactSecondaryAction(
                      label: 'Mark as Discovered',
                      onTap: () async {
                        await ref.read(markArtifactVisitedActionProvider)(
                          artifactId,
                        );
                        if (!context.mounted) return;
                        context.go('/quests/${activeQuest!.id}/complete');
                      },
                    ),
                  ] else
                    _ArtifactPrimaryAction(
                      label: 'Mark as Discovered',
                      onTap: () async {
                        await ref.read(markArtifactVisitedActionProvider)(
                          artifactId,
                        );
                        if (!context.mounted) return;
                        context.go('/quests/${activeQuest!.id}/complete');
                      },
                    ),
                ] else ...[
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
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ArtifactSuccessBanner extends StatelessWidget {
  const _ArtifactSuccessBanner({
    required this.title,
    this.isCheckpoint = false,
  });

  final String title;
  final bool isCheckpoint;

  @override
  Widget build(BuildContext context) {
    final color = isCheckpoint ? AppColors.brand : AppColors.success;
    final icon = isCheckpoint
        ? Icons.flag_rounded
        : Icons.check_circle_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: isCheckpoint
            ? Border.all(color: color.withValues(alpha: 0.4), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Text(
            title,
            style: AppText.button.copyWith(
              color: color,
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
