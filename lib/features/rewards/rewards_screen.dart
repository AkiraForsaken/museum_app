import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/museum_repository.dart';
import '../../models/reward_item.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/section_header.dart';
import '../profile/widgets/badge_tile.dart';

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final rewardsAsync = ref.watch(rewardCatalogProvider);
    final badgesAsync = ref.watch(badgesProvider);
    final selectedFilter = ref.watch(rewardFilterProvider);

    return FloatingScaffold(
      activeTab: NavTab.scan,
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (user) => rewardsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error: $error')),
            data: (rewards) {
              final filtered = selectedFilter == null
                  ? rewards
                  : rewards
                        .where((item) => item.type == selectedFilter)
                        .toList();
              final badges = badgesAsync.maybeWhen(
                data: (value) => value,
                orElse: () => const [],
              );

              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () =>
                            context.canPop() ? context.pop() : context.go('/home'),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                      Text(
                        'Museum Rewards',
                        style: AppText.sectionHeader.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 140,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.brand, AppColors.brandDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(36),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'POINTS BALANCE',
                                style: AppText.eyebrow.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 11,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${user.totalPoints}',
                                style: AppText.pageTitle.copyWith(
                                  color: Colors.white,
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Earn more by completing quests',
                                style: AppText.secondary.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: selectedFilter == null,
                          onTap: () => ref
                              .read(rewardFilterProvider.notifier)
                              .setFilter(null),
                        ),
                        const SizedBox(width: 10),
                        _FilterChip(
                          label: 'Vouchers',
                          selected: selectedFilter == RewardType.discount,
                          onTap: () => ref
                              .read(rewardFilterProvider.notifier)
                              .setFilter(RewardType.discount),
                        ),
                        const SizedBox(width: 10),
                        _FilterChip(
                          label: 'Merchandise',
                          selected: selectedFilter == RewardType.merchandise,
                          onTap: () => ref
                              .read(rewardFilterProvider.notifier)
                              .setFilter(RewardType.merchandise),
                        ),
                        const SizedBox(width: 10),
                        _FilterChip(
                          label: 'Experience',
                          selected: selectedFilter == RewardType.experience,
                          onTap: () => ref
                              .read(rewardFilterProvider.notifier)
                              .setFilter(RewardType.experience),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Available Rewards'),
                  const SizedBox(height: 16),
                  ...filtered.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _RewardCard(
                        item: item,
                        currentPoints: user.totalPoints,
                        onRedeem: () => _redeem(context, ref, item),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: SectionHeader(title: 'Your Badges'),
                      ),
                      TextButton(
                        onPressed: () => context.go('/profile'),
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: badges.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) =>
                          BadgeTile(badge: badges[index]),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _redeem(
    BuildContext context,
    WidgetRef ref,
    RewardItem item,
  ) async {
    try {
      await ref.read(museumRepositoryProvider).redeemReward(item.id);
      ref.invalidate(currentUserProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đã nhận ${item.name}!')));
    } on InsufficientPointsException catch (error) {
      if (!context.mounted) return;
      final diff = error.requiredPoints - error.availablePoints;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Insufficient points'),
          content: Text('Bạn cần thêm $diff điểm để nhận phần thưởng này.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.brand,
      backgroundColor: AppColors.surfaceAlt,
      labelStyle: AppText.button.copyWith(
        color: selected ? Colors.white : AppColors.inkSoft,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: selected ? AppColors.brand : AppColors.divider),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.item,
    required this.currentPoints,
    required this.onRedeem,
  });

  final RewardItem item;
  final int currentPoints;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final canRedeem = currentPoints >= item.costPoints;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2C2F33),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              width: 64,
              height: 64,
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, _) =>
                    Container(color: AppColors.surfaceAlt),
                errorWidget: (context, _, error) => Container(
                  color: AppColors.surfaceAlt,
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: AppColors.brand,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: AppText.button.copyWith(
                    fontSize: 16,
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.expiryLabel ?? item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${item.costPoints} pts',
                  style: AppText.button.copyWith(
                    color: AppColors.brand,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: canRedeem ? onRedeem : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brand,
                  foregroundColor: AppColors.surface,
                  disabledBackgroundColor: AppColors.brand.withValues(
                    alpha: 0.35,
                  ),
                  disabledForegroundColor: AppColors.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Opacity(
                  opacity: canRedeem ? 1 : 0.5,
                  child: Text(
                    'Get',
                    style: AppText.button.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
