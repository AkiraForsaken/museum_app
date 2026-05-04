import '../../widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/room.dart';
import '../../data/mock_museum_data.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/section_header.dart';
import '../../widgets/tip_card.dart';
import 'widgets/floor_plan_view.dart';
import 'widgets/floor_selector.dart';
import 'widgets/rooms_strip.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFloor = ref.watch(selectedFloorProvider);
    final roomsAsync = ref.watch(allRoomsProvider);
    final activeQuestAsync = ref.watch(activeQuestProvider);
    final currentUserAsync = ref.watch(currentUserProvider);

    return FloatingScaffold(
      activeTab: NavTab.map,
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: roomsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (rooms) {
            final floorRooms = rooms
                .where((room) => room.floorNumber == selectedFloor)
                .toList(growable: false);
            final activeQuest = activeQuestAsync.maybeWhen(
              data: (quest) => quest,
              orElse: () => null,
            );
            final completion = activeQuest == null
                ? 0.3
                : activeQuest.progress.clamp(0.0, 1.0);
            final level = currentUserAsync.maybeWhen(
              data: (user) => user.level,
              orElse: () => 'Explorer',
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                _MapHeader(
                  completion: completion,
                  levelLabel: level,
                  onBack: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                ),
                const SizedBox(height: 20),
                FloorSelector(
                  selectedFloor: selectedFloor,
                  onSelected: (floor) =>
                      ref.read(selectedFloorProvider.notifier).select(floor),
                ),
                const SizedBox(height: 20),
                FloorPlanView(
                  floorNumber: selectedFloor,
                  rooms: floorRooms,
                  activeRoomId: activeQuest?.targetRoomId,
                  onRoomTap: (room) => _showRoomPreview(context, room),
                ),
                const SizedBox(height: 24),
                SectionHeader(title: 'Rooms on Floor $selectedFloor'),
                const SizedBox(height: 16),
                if (floorRooms.isEmpty)
                  Text('No rooms on this floor yet.', style: AppText.secondary)
                else
                  RoomsStrip(rooms: floorRooms),
                if (activeQuest != null) ...[
                  const SizedBox(height: 24),
                  TipCard(
                    body:
                        'Head to ${activeQuest.targetLocationLabel} and look for '
                        'the active checkpoint.',
                  ),
                ],
                const SizedBox(height: 24),
                _MissionsCta(hasActiveQuest: activeQuest != null),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showRoomPreview(BuildContext context, Room room) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: AppImage(
                    path: room.heroImageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, _) =>
                        Container(color: AppColors.surfaceAlt),
                    errorWidget: (context, _, error) => Container(
                      color: AppColors.surfaceAlt,
                      child: const Icon(
                        Icons.map_rounded,
                        color: AppColors.brand,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                room.title,
                style: AppText.sectionHeader.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${room.floor} • ${room.wing} • ${room.durationMin} min',
                style: AppText.secondary,
              ),
              Builder(
                builder: (context) {
                  final code = MockMuseumData.roomCodeMap.entries
                      .firstWhere(
                        (entry) => entry.value == room.id,
                        orElse: () => const MapEntry('', ''),
                      )
                      .key;
                  if (code.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Code: $code',
                      style: AppText.caption.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/rooms/${room.id}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Open Room',
                    style: AppText.button.copyWith(
                      color: AppColors.surface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.completion,
    required this.levelLabel,
    required this.onBack,
  });

  final double completion;
  final String levelLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final percent = (completion * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: AppColors.ink,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'Museum Map',
                style: AppText.sectionHeader.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search_rounded),
              color: AppColors.ink,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'CURRENT JOURNEY',
          style: AppText.eyebrow.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                '$percent% Complete',
                style: AppText.sectionHeader.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                levelLabel.toUpperCase(),
                style: AppText.eyebrow.copyWith(
                  fontSize: 10,
                  color: AppColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: completion,
            minHeight: 12,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brand),
          ),
        ),
      ],
    );
  }
}

class _MissionsCta extends StatelessWidget {
  const _MissionsCta({required this.hasActiveQuest});

  final bool hasActiveQuest;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.push('/quests'),
        icon: const Icon(Icons.assignment_rounded, size: 18),
        label: Text(
          hasActiveQuest ? 'View All Missions' : 'Browse Adventure Missions',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: AppColors.surface,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
