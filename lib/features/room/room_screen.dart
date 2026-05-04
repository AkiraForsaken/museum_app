import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/artifact.dart';
import '../../models/room.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/audio_player_card.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/tip_card.dart';
import 'widgets/featured_artifacts_strip.dart';
import 'widgets/room_hero.dart';
import 'widgets/room_tabs.dart';

class RoomScreen extends ConsumerStatefulWidget {
  const RoomScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> {
  RoomTab _selectedTab = RoomTab.artifacts;

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(roomByIdProvider(widget.roomId));
    final artifactsAsync = ref.watch(artifactsByRoomProvider(widget.roomId));

    return FloatingScaffold(
      activeTab: NavTab.map,
      backgroundColor: AppColors.surface,
      body: roomAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _RoomErrorState(
          onRetry: () {
            ref.invalidate(roomByIdProvider(widget.roomId));
            ref.invalidate(artifactsByRoomProvider(widget.roomId));
          },
        ),
        data: (room) {
          return artifactsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => _RoomErrorState(
              onRetry: () {
                ref.invalidate(roomByIdProvider(widget.roomId));
                ref.invalidate(artifactsByRoomProvider(widget.roomId));
              },
            ),
            data: (artifacts) => _RoomContent(
              room: room,
              artifacts: artifacts,
              selectedTab: _selectedTab,
              onTabSelected: (tab) {
                setState(() {
                  _selectedTab = tab;
                });
              },
            ),
          );
        },
      ),
    );
  }
}

class _RoomContent extends ConsumerWidget {
  const _RoomContent({
    required this.room,
    required this.artifacts,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final Room room;
  final List<Artifact> artifacts;
  final RoomTab selectedTab;
  final ValueChanged<RoomTab> onTabSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 64, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoomHero(room: room),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  AudioPlayerCard(assetPath: _roomAudioAsset(room.id)),
                  const SizedBox(height: 12),
                  _CompleteRoomQuestButton(roomId: room.id),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go('/map'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        backgroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 17,
                        ),
                        side: BorderSide(
                          color: AppColors.inkMuted.withValues(alpha: 0.15),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue Exploring',
                            style: AppText.button.copyWith(
                              color: AppColors.brand,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            RoomTabs(selectedTab: selectedTab, onTabSelected: onTabSelected),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildTabContent(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(BuildContext context) {
    if (selectedTab != RoomTab.artifacts) {
      return TabContentPlaceholder(tab: selectedTab);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Overview of the\nRoom',
                style: AppText.subheader.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          room.overview,
          style: AppText.body.copyWith(
            color: AppColors.inkSoft,
            fontSize: 16,
            height: 1.625,
          ),
        ),
        const SizedBox(height: 32),
        FeaturedArtifactsStrip(
          artifacts: artifacts,
          onArtifactTap: (artifactId) => context.push('/artifacts/$artifactId'),
        ),
        const SizedBox(height: 24),
        TipCard(body: room.explorerTip),
      ],
    );
  }
}

String _roomAudioAsset(String roomId) {
  switch (roomId) {
    case 'room-universe-stars':
      return 'audio/universe&stars.mp3';
    case 'room-royal-academy-archives':
      return 'audio/royalacademy.mp3';
    case 'room-big-bang':
      return 'audio/bigbang.mp3';
    default:
      return 'audio/bigbang.mp3';
  }
}

class _CompleteRoomQuestButton extends ConsumerWidget {
  const _CompleteRoomQuestButton({required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeQuest = ref
        .watch(activeQuestProvider)
        .maybeWhen(data: (quest) => quest, orElse: () => null);
    final shouldShow =
        activeQuest != null &&
        activeQuest.targetRoomId == roomId &&
        activeQuest.targetArtifactId == null;

    if (!shouldShow) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.go('/quests/${activeQuest.id}/complete'),
        icon: const Icon(Icons.task_alt_rounded, size: 18),
        label: const Text('Complete Mission'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: AppColors.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}

class _RoomErrorState extends StatelessWidget {
  const _RoomErrorState({required this.onRetry});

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
              'Could not load room',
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
