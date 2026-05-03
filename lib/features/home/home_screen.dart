import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/room.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../onboarding/widgets/mode_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final activeQuestAsync = ref.watch(activeQuestProvider);
    final roomsAsync = ref.watch(allRoomsProvider);
    final user = userAsync.maybeWhen(data: (value) => value, orElse: () => null);
    final activeQuest = activeQuestAsync.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final rooms = roomsAsync.maybeWhen(
      data: (value) => value,
      orElse: () => const <Room>[],
    );

    return FloatingScaffold(
      backgroundColor: AppColors.surface,
      activeTab: NavTab.home,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          SafeArea(
            bottom: false,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, ${user?.displayName ?? 'Explorer'}',
                        style: AppText.secondary.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ready for your next discovery?',
                        style: AppText.sectionHeader.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => context.go('/rewards'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          color: AppColors.brand,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${user?.totalPoints ?? 0}',
                          style: AppText.button.copyWith(color: AppColors.brand),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => context.go('/profile'),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.surfaceAlt,
                    backgroundImage: user?.avatarUrl.isNotEmpty == true
                        ? CachedNetworkImageProvider(user!.avatarUrl)
                        : null,
                    child: user == null
                        ? const Icon(Icons.person_outline_rounded)
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (activeQuest != null) ...[
            _ActiveQuestBanner(
              title: activeQuest.title,
              location: activeQuest.targetLocationLabel,
              onTap: () => context.go('/quests/${activeQuest.id}'),
            ),
            const SizedBox(height: 20),
          ],
          _CompactModeCard(
            eyebrow: 'Game Mode',
            title: 'Start Game Mode',
            body: 'Take on guided missions, unlock badges, and earn points.',
            imageUrl: rooms.isNotEmpty ? rooms.last.heroImageUrl : '',
            gradient: const LinearGradient(
              colors: [AppColors.brand, AppColors.brandDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () => context.go('/quests'),
            primary: true,
          ),
          const SizedBox(height: 16),
          _CompactModeCard(
            eyebrow: 'Basic Mode',
            title: 'Free Exploration',
            body: 'Browse rooms and artifacts at your own pace across the museum.',
            imageUrl: rooms.isNotEmpty ? rooms.first.heroImageUrl : '',
            gradient: const LinearGradient(
              colors: [AppColors.surfaceAlt, AppColors.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: () => context.go('/map'),
            primary: false,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                'Featured Rooms',
                style: AppText.sectionHeader.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: rooms.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) => _HomeRoomCard(room: rooms[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveQuestBanner extends StatelessWidget {
  const _ActiveQuestBanner({
    required this.title,
    required this.location,
    required this.onTap,
  });

  final String title;
  final String location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.brand,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A0050D5),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.white),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue',
                    style: AppText.eyebrow.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: AppText.subheader.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location,
                    style: AppText.caption.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _CompactModeCard extends StatelessWidget {
  const _CompactModeCard({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.gradient,
    required this.onTap,
    required this.primary,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String imageUrl;
  final Gradient gradient;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ModeCard(
        eyebrow: eyebrow,
        title: title,
        body: body,
        ctaLabel: primary ? 'Play' : 'Explore',
        onPressed: onTap,
        imageUrl: imageUrl,
        gradient: gradient,
        variant: primary ? ModeCardVariant.filled : ModeCardVariant.outlined,
      ),
    );
  }
}

class _HomeRoomCard extends StatelessWidget {
  const _HomeRoomCard({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/rooms/${room.id}'),
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F2C2F33),
              blurRadius: 18,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 96,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: room.heroImageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, _) =>
                      Container(color: AppColors.surfaceAlt),
                  errorWidget: (context, _, error) => Container(
                    color: AppColors.surfaceAlt,
                    child: const Icon(Icons.museum_rounded, color: AppColors.brand),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              room.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.button.copyWith(
                color: AppColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${room.floor} • ${room.wing}',
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );
  }
}
