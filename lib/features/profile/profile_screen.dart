import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/badge.dart' as app_model;
import '../../providers/museum_providers.dart';
import '../../services/auth_service.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/section_header.dart';
import 'widgets/achievements_strip.dart';
import 'widgets/activity_item.dart';
import 'widgets/profile_header.dart';
import 'widgets/stat_grid.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final badgesAsync = ref.watch(badgesProvider);

    return FloatingScaffold(
      activeTab: NavTab.profile,
      extendBodyBehindAppBar: true,
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (user) {
          final badges = badgesAsync.maybeWhen<List<app_model.Badge>>(
            data: (value) => value,
            orElse: () => const <app_model.Badge>[],
          );
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              ProfileHeader(user: user),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatGrid(
                      items: [
                        (label: 'Points', value: '${user.totalPoints}'),
                        (label: 'Quests', value: '${user.questsCompleted}'),
                        (
                          label: 'Artifacts',
                          value: '${user.artifactsDiscovered}',
                        ),
                        (label: 'Streak', value: '${user.currentStreak}'),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Expanded(
                          child: SectionHeader(title: 'Achievements'),
                        ),
                        TextButton(
                          onPressed: () => context.go('/rewards'),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AchievementsStrip(badges: badges),
                    const SizedBox(height: 28),
                    const SectionHeader(title: 'Recent Activity'),
                    const SizedBox(height: 12),
                    const ActivityItem(
                      icon: Icons.check_circle_rounded,
                      title: 'Completed "Searching for the Origin"',
                      subtitle: '2 days ago',
                      trailing: '+500 pts',
                    ),
                    const SizedBox(height: 12),
                    const ActivityItem(
                      icon: Icons.workspace_premium_rounded,
                      title: 'Earned Grand Inventor badge',
                      subtitle: '4 days ago',
                      trailing: 'Badge',
                    ),
                    const SizedBox(height: 12),
                    const ActivityItem(
                      icon: Icons.room_rounded,
                      title: 'Visited Royal Academy Archives',
                      subtitle: '1 week ago',
                      trailing: 'Room',
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () async {
                          await AuthService.signOut();
                          if (context.mounted) context.go('/login');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
