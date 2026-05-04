import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/quest.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import 'widgets/hints_bottom_sheet.dart';
import 'widgets/mission_guide_card.dart';
import 'widgets/quest_chapter_card.dart';
import 'widgets/reward_summary_card.dart';
import 'widgets/storyline_card.dart';
import 'widgets/target_location_card.dart';

class QuestScreen extends ConsumerWidget {
  const QuestScreen({super.key, required this.questId});

  final String questId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questAsync = ref.watch(questByIdProvider(questId));
    return FloatingScaffold(
      activeTab: NavTab.home,
      backgroundColor: AppColors.surface,
      body: questAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(
          onRetry: () => ref.invalidate(questByIdProvider(questId)),
        ),
        data: (quest) => _QuestContent(quest: quest),
      ),
    );
  }
}

class _QuestContent extends ConsumerStatefulWidget {
  const _QuestContent({required this.quest});

  final Quest quest;

  @override
  ConsumerState<_QuestContent> createState() => _QuestContentState();
}

class _QuestContentState extends ConsumerState<_QuestContent> {
  bool _starting = false;

  Future<void> _startMission() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      await ref.read(acceptQuestProvider)(widget.quest.id);
      if (!mounted) return;
      context.push('/scan');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not start mission: $e')));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  void _continueMission() => context.push('/scan');

  void _completeMission() =>
      context.push('/quests/${widget.quest.id}/complete');

  Widget _buildMissionButton(Quest quest) {
    final isComplete =
        quest.status == QuestStatus.inProgress && quest.progress >= 1.0;
    final isContinue =
        quest.status == QuestStatus.inProgress && quest.progress < 1.0;
    final isDone = quest.status == QuestStatus.completed;

    if (isDone) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: null,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, size: 18),
              const SizedBox(width: 8),
              Text(
                'Mission Completed',
                style: AppText.subheader.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final Color bg = isComplete ? AppColors.success : AppColors.brand;
    final IconData icon = isComplete
        ? Icons.flag_rounded
        : (isContinue ? Icons.navigation_rounded : Icons.play_arrow_rounded);
    final String label = isComplete
        ? 'Complete Mission'
        : (isContinue ? 'Continue Mission' : 'Start Mission');
    final VoidCallback onTap = isComplete
        ? _completeMission
        : (isContinue ? _continueMission : _startMission);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _starting ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: AppColors.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
        ),
        child: _starting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.surface,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: AppText.subheader.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surface,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                  icon: const Icon(Icons.chevron_left_rounded),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  quest.taskNumber,
                  style: AppText.subheader.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              quest.title,
              style: AppText.sectionHeader.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'CATEGORY: ${quest.category.toUpperCase()}',
                style: AppText.eyebrow.copyWith(fontSize: 10, letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 24),
            QuestChapterCard(quest: quest),
            const SizedBox(height: 24),
            StorylineCard(text: quest.storyline),
            const SizedBox(height: 24),
            Text(
              'CURRENT TARGET',
              style: AppText.eyebrow.copyWith(
                fontSize: 10,
                color: AppColors.inkSoft,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            TargetLocationCard(
              locationLabel: quest.targetLocationLabel,
              entryHint: quest.entryHint,
              onScanTap: () => context.push('/scan'),
            ),
            const SizedBox(height: 12),
            const MissionGuideCard(),
            const SizedBox(height: 12),
            RewardSummaryCard(
              points: quest.rewardPoints,
              badgeCount: quest.rewardBadgeIds.isEmpty
                  ? 1
                  : quest.rewardBadgeIds.length,
            ),
            const SizedBox(height: 28),
            _buildMissionButton(quest),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => showHintsBottomSheet(context, quest.hints),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brand,
                  side: BorderSide(
                    color: AppColors.brand.withValues(alpha: 0.2),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'View Task Hints',
                      style: AppText.subheader.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
              'Could not load quest',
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
