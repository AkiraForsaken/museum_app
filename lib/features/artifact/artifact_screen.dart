import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/artifact.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/audio_player_card.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/info_chip.dart';
import '../quest/widgets/mission_guide_card.dart';
import 'widgets/artifact_hero.dart';
import 'widgets/artifact_meta_row.dart';
import 'widgets/expandable_section.dart';
import 'widgets/related_artifacts_strip.dart';

const _fallbackArtifactAudioAsset = 'audio/bigbang.mp3';

class ArtifactScreen extends ConsumerStatefulWidget {
  const ArtifactScreen({super.key, required this.artifactId});

  final String artifactId;

  @override
  ConsumerState<ArtifactScreen> createState() => _ArtifactScreenState();
}

class _ArtifactScreenState extends ConsumerState<ArtifactScreen> {
  @override
  void initState() {
    super.initState();
    // Visiting an artifact's detail screen counts as discovering it.
    // markArtifactVisited is idempotent and also bumps active quest progress.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(markArtifactVisitedActionProvider)(widget.artifactId);
    });
  }

  String get artifactId => widget.artifactId;

  @override
  Widget build(BuildContext context) {
    final artifactAsync = ref.watch(artifactByIdProvider(artifactId));

    return FloatingScaffold(
      activeTab: NavTab.map,
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      body: artifactAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(
          onRetry: () => ref.invalidate(artifactByIdProvider(artifactId)),
        ),
        data: (artifact) => _ArtifactContent(artifact: artifact),
      ),
    );
  }
}

class _ArtifactContent extends ConsumerWidget {
  const _ArtifactContent({required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ArtifactHero(imageUrl: artifact.heroImageUrl),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                artifact.name,
                style: AppText.pageTitle.copyWith(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: -0.9,
                  color: const Color(0xFF2C2F33),
                ),
              ),
              const SizedBox(height: 16),
              const MissionGuideCard(),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in artifact.tags)
                    InfoChip(label: tag, variant: InfoChipVariant.outlined),
                ],
              ),
              const SizedBox(height: 16),
              _Quote(
                text:
                    '"Not all those who wander are lost, but for those who '
                    'seek the stars, this needle was the only truth."',
              ),
              const SizedBox(height: 32),
              ArtifactMetaRow(
                origin: artifact.origin,
                materials: artifact.materials,
              ),
              const SizedBox(height: 32),
              AudioPlayerCard(
                assetPath: _resolveArtifactAudioAsset(artifact),
                fallbackDuration: artifact.audioDuration,
              ),
              const SizedBox(height: 32),
              ExpandableSection(
                title: 'Artifact Description',
                body: artifact.description,
                initiallyExpanded: true,
              ),
              const SizedBox(height: 8),
              ExpandableSection(
                title: 'Historical Significance',
                body: artifact.historicalSignificance,
              ),
              const SizedBox(height: 24),
              _TakeChallengeButton(artifactId: artifact.id),
              const SizedBox(height: 16),
              _MarkAsDiscovered(artifactId: artifact.id),
              const SizedBox(height: 40),
              Text(
                'Related Artifacts',
                style: AppText.sectionHeader.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _RelatedSection(artifact: artifact),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _TakeChallengeButton extends ConsumerWidget {
  const _TakeChallengeButton({required this.artifactId});

  final String artifactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengeAsync = ref.watch(challengeForArtifactProvider(artifactId));

    return challengeAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (challenge) {
        if (challenge == null) return const SizedBox.shrink();
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/challenges/$artifactId'),
            icon: const Icon(Icons.quiz_outlined, size: 18),
            label: const Text('Take Challenge'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brand,
              foregroundColor: AppColors.surface,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RelatedSection extends ConsumerWidget {
  const _RelatedSection({required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (artifact.relatedArtifactIds.isEmpty) {
      return const SizedBox.shrink();
    }
    final repo = ref.watch(museumRepositoryProvider);
    return FutureBuilder<List<Artifact>>(
      future: Future.wait(
        artifact.relatedArtifactIds.map(repo.getArtifactById),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 240);
        }
        return RelatedArtifactsStrip(
          artifacts: snapshot.data!,
          onArtifactTap: (id) => context.pushReplacement('/artifacts/$id'),
        );
      },
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 4, 0, 4),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0xFF7C9CFF), width: 2)),
      ),
      child: Text(
        text,
        style: AppText.body.copyWith(
          fontSize: 16,
          height: 1.6,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _MarkAsDiscovered extends ConsumerWidget {
  const _MarkAsDiscovered({required this.artifactId});

  final String artifactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeQuestProvider).value;
    if (active == null || active.targetArtifactId != artifactId) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.go('/quests/${active.id}/complete'),
        icon: const Icon(Icons.task_alt_rounded, size: 18),
        label: const Text('Mark as Discovered'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: AppColors.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
          textStyle: AppText.subheader.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not load artifact',
              style: AppText.subheader.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

String _resolveArtifactAudioAsset(Artifact artifact) {
  final mappedById = _artifactAudioAssetById[artifact.id];
  if (mappedById != null) {
    return mappedById;
  }

  final audioUrl = artifact.audioUrl;
  if (audioUrl.startsWith('audio/')) {
    return _normalizeArtifactAudioAssetPath(audioUrl);
  }
  if (audioUrl.startsWith('assets/audio/')) {
    return _normalizeArtifactAudioAssetPath(audioUrl.substring('assets/'.length));
  }
  switch (artifact.roomId) {
    case 'room-universe-stars':
      return 'audio/universe&stars.mp3';
    case 'room-royal-academy-archives':
      return 'audio/royalacademy.mp3';
    case 'room-big-bang':
      return 'audio/bigbang.mp3';
  }
  return _fallbackArtifactAudioAsset;
}

const Map<String, String> _artifactAudioAssetById = {
  'artifact-galilean-telescope': 'audio/universe&stars.mp3',
  'artifact-solar-system-model': 'audio/universe&stars.mp3',
  'artifact-brass-compass': 'audio/royalacademy.mp3',
  'artifact-marine-chronometer': 'audio/royalacademy.mp3',
  'artifact-astrolabe': 'audio/bigbang.mp3',
};

String _normalizeArtifactAudioAssetPath(String path) {
  final normalized = path.trim().replaceAll('\\', '/');
  final fileName = normalized.split('/').last.toLowerCase();

  switch (fileName) {
    case 'universe & stars.mp3':
    case 'universeandstars.mp3':
    case 'universe&stars.mp3':
      return 'audio/universe&stars.mp3';
    case 'royal academy.mp3':
    case 'royalacademy.mp3':
      return 'audio/royalacademy.mp3';
    case 'bigbang.mp3':
      return 'audio/bigbang.mp3';
    default:
      return normalized;
  }
}
