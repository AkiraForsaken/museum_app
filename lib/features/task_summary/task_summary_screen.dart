import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/quest.dart';
import '../../models/quest_completion.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../widgets/tip_card.dart';
import 'widgets/badge_reveal.dart';
import 'widgets/completion_banner.dart';
import 'widgets/stat_card.dart';

class TaskSummaryScreen extends ConsumerStatefulWidget {
  const TaskSummaryScreen({super.key, required this.questId});

  final String questId;

  @override
  ConsumerState<TaskSummaryScreen> createState() => _TaskSummaryScreenState();
}

class _TaskSummaryScreenState extends ConsumerState<TaskSummaryScreen> {
  late Future<QuestCompletion> _future;

  @override
  void initState() {
    super.initState();
    _future =
        ref.read(completeQuestActionProvider)(widget.questId);
  }

  Future<void> _onNextMission() async {
    final quests =
        await ref.read(museumRepositoryProvider).getAvailableQuests();
    if (!mounted) return;
    final next = quests.firstWhere(
      (q) => q.status == QuestStatus.available,
      orElse: () => Quest(
        id: '__none__',
        chapter: 0,
        chapterTitle: '',
        taskNumber: '',
        title: '',
        category: '',
        difficulty: '',
        storyline: '',
        targetRoomId: '',
        targetArtifactId: null,
        targetLocationLabel: '',
        entryHint: '',
        rewardPoints: 0,
        rewardBadgeIds: const [],
        hints: const [],
        progress: 0,
        status: QuestStatus.completed,
      ),
    );
    if (next.id == '__none__') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All quests done!')),
      );
      context.go('/');
    } else {
      context.go('/quests/${next.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingScaffold(
      activeTab: NavTab.scan,
      backgroundColor: AppColors.surface,
      body: FutureBuilder<QuestCompletion>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Could not finalize mission: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: AppText.body,
                ),
              ),
            );
          }
          return _SummaryContent(
            completion: snapshot.data!,
            onNextMission: _onNextMission,
          );
        },
      ),
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({
    required this.completion,
    required this.onNextMission,
  });

  final QuestCompletion completion;
  final VoidCallback onNextMission;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const CompletionBanner(),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Text(
                  'Excellent!',
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle.copyWith(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.9,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "You've successfully unlocked the mysteries of the 18th "
                  'Century Scientific Revolution.',
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    fontSize: 16,
                    height: 1.625,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 32),
                const BadgeReveal(),
                const SizedBox(height: 24),
                Text(
                  completion.badgeName,
                  textAlign: TextAlign.center,
                  style: AppText.subheader.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  completion.badgeDescription,
                  textAlign: TextAlign.center,
                  style: AppText.secondary.copyWith(
                    fontSize: 14,
                    height: 1.4,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Points Earned',
                        value: '+${completion.pointsEarned}',
                        valueColor: AppColors.brand,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: StatCard(
                        label: 'Total Points',
                        value: _fmt(completion.totalPointsAfter),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _PrimaryButton(
                  label: 'Next Mission',
                  onPressed: onNextMission,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SecondaryButton(
                        icon: Icons.card_giftcard_rounded,
                        label: 'Redeem',
                        labelColor: AppColors.brand,
                        onPressed: () => context.go('/rewards'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _SecondaryButton(
                        icon: Icons.home_rounded,
                        label: 'Home',
                        labelColor: AppColors.ink,
                        onPressed: () => context.go('/'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TipCard(
                  variant: TipCardVariant.didYouKnow,
                  body: completion.didYouKnowFact,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            colors: [AppColors.brand, Color(0xFF4850B7)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brand.withValues(alpha: 0.2),
              blurRadius: 25,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: AppText.subheader.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.surface,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.labelColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color labelColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: labelColor,
        side: BorderSide(
          color: AppColors.inkMuted.withValues(alpha: 0.2),
        ),
        padding: const EdgeInsets.symmetric(vertical: 17),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppText.subheader.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}
