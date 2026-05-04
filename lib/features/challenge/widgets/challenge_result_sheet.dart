import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/challenge_attempt.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class ChallengeResultSheet extends StatefulWidget {
  const ChallengeResultSheet({
    super.key,
    required this.result,
    required this.onDone,
    required this.onTryAgain,
    this.isMissionTarget = false,
    this.onCompleteMission,
  });

  final ChallengeAttempt result;
  final VoidCallback onDone;
  final VoidCallback onTryAgain;
  final bool isMissionTarget;
  final VoidCallback? onCompleteMission;

  @override
  State<ChallengeResultSheet> createState() => _ChallengeResultSheetState();
}

class _ChallengeResultSheetState extends State<ChallengeResultSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => CustomPaint(
                  painter: _ConfettiPainter(progress: _controller.value),
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 20),
              const Icon(
                Icons.emoji_events_rounded,
                size: 48,
                color: AppColors.brand,
              ),
              const SizedBox(height: 16),
              Text(
                'Challenge Complete',
                style: AppText.sectionHeader.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${widget.result.correctCount}/${widget.result.totalQuestions} correct',
                style: AppText.body.copyWith(
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+${widget.result.pointsEarned} pts',
                  style: AppText.button.copyWith(
                    color: AppColors.brand,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (widget.isMissionTarget &&
                  widget.onCompleteMission != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onCompleteMission,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: AppColors.surface,
                    ),
                    child: const Text('Complete Mission →'),
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onDone,
                    child: const Text('Done'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: widget.onTryAgain,
                    child: const Text('Try Again'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = <Color>[
      AppColors.brand,
      AppColors.brandDark,
      AppColors.success,
      const Color(0xFFFFC857),
    ];

    for (var i = 0; i < 20; i++) {
      final seed = i / 20;
      final x =
          (seed * size.width + math.sin((progress + seed) * math.pi * 2) * 18)
              .clamp(12.0, size.width - 12.0)
              .toDouble();
      final y = ((progress + seed) % 1.0) * size.height * 0.9;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.85);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * math.pi * (i.isEven ? 1 : -1));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 8, height: 14),
          const Radius.circular(3),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
