import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/mission_step.dart';
import '../../../providers/museum_providers.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Mission guidance card. Renders the current step + hint + next preview, or a
/// "Mission Complete" CTA when every step is done. Hidden when no active quest.
///
/// Variant determines the visual context:
///   - [MissionGuideVariant.dark] for use over a dark scan camera background.
///   - [MissionGuideVariant.surface] for use on light app surfaces.
class MissionGuideCard extends ConsumerWidget {
  const MissionGuideCard({
    super.key,
    this.variant = MissionGuideVariant.surface,
    this.showAbandon = false,
    this.compact = false,
  });

  final MissionGuideVariant variant;

  /// When true, surface a small "Abandon mission" link below the card.
  /// Use on the scan screen so the user can bail without dead-locking.
  final bool showAbandon;

  /// When true, hide the "Next:" preview and the step CTA button. Use on
  /// surfaces where the CTA would point to the same screen (e.g. /scan) so
  /// the card stays slim and doesn't cover scan-overlay labels.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepsAsync = ref.watch(missionStepsProvider);
    final activeQuest = ref
        .watch(activeQuestProvider)
        .maybeWhen(data: (q) => q, orElse: () => null);
    final steps = stepsAsync.maybeWhen(
      data: (s) => s,
      orElse: () => null,
    );
    if (steps == null || steps.isEmpty || activeQuest == null) {
      return const SizedBox.shrink();
    }

    final isDark = variant == MissionGuideVariant.dark;
    final bg = isDark ? Colors.black.withValues(alpha: 0.55) : AppColors.surface;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : AppColors.brand.withValues(alpha: 0.25);
    final foregroundEyebrow = isDark
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.brand;
    final foregroundTitle = isDark ? Colors.white : AppColors.ink;
    final foregroundBody = isDark
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.inkSoft;

    if (steps.allDone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MissionCompleteCard(
            questId: activeQuest.id,
            bg: bg,
            border: border,
            foregroundTitle: foregroundTitle,
            foregroundBody: foregroundBody,
          ),
          if (showAbandon)
            _AbandonLink(questTitle: activeQuest.title, dark: isDark),
        ],
      );
    }

    final currentIndex = steps.currentIndex;
    final current = steps[currentIndex];
    final next = currentIndex + 1 < steps.length ? steps[currentIndex + 1] : null;

    final card = Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                _iconFor(current.kind),
                size: 18,
                color: foregroundEyebrow,
              ),
              const SizedBox(width: 8),
              Text(
                'STEP ${currentIndex + 1} OF ${steps.length}',
                style: AppText.eyebrow.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: foregroundEyebrow,
                ),
              ),
              const Spacer(),
              Text(
                '${steps.doneCount}/${steps.length} done',
                style: AppText.caption.copyWith(
                  fontSize: 10,
                  color: foregroundBody,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            current.title,
            style: AppText.subheader.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: foregroundTitle,
              height: 1.25,
            ),
          ),
          if (current.hint != null) ...[
            const SizedBox(height: 8),
            _HintChip(code: current.hint!, dark: isDark),
          ],
          if (next != null && !compact) ...[
            const SizedBox(height: 10),
            Text(
              'Next: ${next.title}',
              style: AppText.caption.copyWith(
                fontSize: 11,
                color: foregroundBody,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (!compact) ...[
            const SizedBox(height: 12),
            _StepActionButton(step: current, dark: isDark),
          ],
        ],
      ),
    );

    if (!showAbandon) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        _AbandonLink(questTitle: activeQuest.title, dark: isDark),
      ],
    );
  }

  IconData _iconFor(MissionStepKind kind) {
    switch (kind) {
      case MissionStepKind.reachRoom:
        return Icons.location_on_rounded;
      case MissionStepKind.scanArtifact:
        return Icons.qr_code_scanner_rounded;
      case MissionStepKind.takeChallenge:
        return Icons.psychology_rounded;
      case MissionStepKind.complete:
        return Icons.flag_rounded;
    }
  }
}

enum MissionGuideVariant { surface, dark }

class _HintChip extends StatelessWidget {
  const _HintChip({required this.code, required this.dark});

  final String code;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final bg = dark
        ? Colors.white.withValues(alpha: 0.14)
        : AppColors.brand.withValues(alpha: 0.08);
    final fg = dark ? Colors.white : AppColors.brand;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.qr_code_2_rounded, size: 14, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Hint: $code',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepActionButton extends StatelessWidget {
  const _StepActionButton({required this.step, required this.dark});

  final MissionStep step;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final cfg = _configFor(step);
    if (cfg == null) return const SizedBox.shrink();

    final fg = dark ? Colors.white : AppColors.surface;
    final bg = dark ? Colors.white.withValues(alpha: 0.18) : AppColors.brand;
    final currentRoute = GoRouter.of(context).routeInformationProvider.value.uri
        .toString();
    // Avoid no-op CTAs when the user is already on the action's destination —
    // e.g. show nothing when "Open Scan" is rendered on /scan itself.
    if (currentRoute.startsWith(cfg.route)) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.push(cfg.route),
        icon: Icon(cfg.icon, size: 16),
        label: Text(cfg.label),
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  _StepCta? _configFor(MissionStep step) {
    switch (step.kind) {
      case MissionStepKind.reachRoom:
        return const _StepCta(
          label: 'Open Scan',
          icon: Icons.qr_code_scanner_rounded,
          route: '/scan',
        );
      case MissionStepKind.scanArtifact:
        return const _StepCta(
          label: 'Open Scan',
          icon: Icons.qr_code_scanner_rounded,
          route: '/scan',
        );
      case MissionStepKind.takeChallenge:
        if (step.targetId == null) return null;
        return _StepCta(
          label: 'Take Challenge',
          icon: Icons.psychology_rounded,
          route: '/challenges/${step.targetId}',
        );
      case MissionStepKind.complete:
        return null;
    }
  }
}

class _StepCta {
  const _StepCta({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}

class _AbandonLink extends ConsumerWidget {
  const _AbandonLink({required this.questTitle, required this.dark});

  final String questTitle;
  final bool dark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => _confirm(context, ref),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: dark
                ? Colors.white.withValues(alpha: 0.85)
                : AppColors.inkSoft,
          ),
          child: const Text(
            'Abandon mission',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abandon mission?'),
        content: Text('You will lose progress on "$questTitle".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Abandon'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(abandonQuestActionProvider)();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mission abandoned')),
    );
  }
}

class _MissionCompleteCard extends StatelessWidget {
  const _MissionCompleteCard({
    required this.questId,
    required this.bg,
    required this.border,
    required this.foregroundTitle,
    required this.foregroundBody,
  });

  final String questId;
  final Color bg;
  final Color border;
  final Color foregroundTitle;
  final Color foregroundBody;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success, width: 1.4),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag_rounded, color: AppColors.success, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'All steps complete!',
                  style: AppText.subheader.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: foregroundTitle,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap to claim your reward',
                  style: AppText.caption.copyWith(
                    fontSize: 11,
                    color: foregroundBody,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => context.go('/quests/$questId/complete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              minimumSize: const Size(0, 0),
            ),
            child: const Text(
              'Complete →',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
