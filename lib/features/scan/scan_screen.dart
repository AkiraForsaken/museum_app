import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeQuest = ref.watch(activeQuestProvider);
    return FloatingScaffold(
      activeTab: NavTab.scan,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scan QR',
                style: AppText.pageTitle.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Point your camera at the QR plaque at the room entrance.',
                style: AppText.secondary.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 24),
              activeQuest.when(
                data: (quest) => quest == null
                    ? const _NoActiveQuest()
                    : _ActiveQuestPanel(
                        targetRoomId: quest.targetRoomId,
                        targetLabel: quest.targetLocationLabel,
                        onSimulate: () =>
                            _onScanned(context, ref, quest.targetRoomId),
                      ),
                loading: () => const SizedBox.shrink(),
                error: (e, _) => Text('Error: $e', style: AppText.body),
              ),
              const Spacer(),
              // Camera placeholder area — real mobile_scanner integration would
              // mount here when running on iOS/Android. For desktop/web we use
              // the simulate button above.
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.divider),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.qr_code_scanner_rounded,
                        size: 48,
                        color: AppColors.inkSoft,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        kIsWeb
                            ? 'Camera unavailable on web'
                            : 'Camera viewport',
                        style: AppText.secondary.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onScanned(BuildContext context, WidgetRef ref, String scannedRoomId) {
    final active = ref.read(activeQuestProvider).value;
    if (active == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active quest. Pick one first.')),
      );
      return;
    }
    if (active.targetRoomId != scannedRoomId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('QR does not match the active quest target.'),
        ),
      );
      return;
    }
    context.push('/rooms/$scannedRoomId');
  }
}

class _NoActiveQuest extends StatelessWidget {
  const _NoActiveQuest();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'No active quest. Tap “Start Game Mode” on home to pick one.',
        style: AppText.body.copyWith(color: AppColors.inkSoft, fontSize: 14),
      ),
    );
  }
}

class _ActiveQuestPanel extends StatelessWidget {
  const _ActiveQuestPanel({
    required this.targetRoomId,
    required this.targetLabel,
    required this.onSimulate,
  });

  final String targetRoomId;
  final String targetLabel;
  final VoidCallback onSimulate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACTIVE TARGET',
            style: AppText.eyebrow.copyWith(fontSize: 10, letterSpacing: 1),
          ),
          const SizedBox(height: 6),
          Text(
            targetLabel,
            style: AppText.subheader.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!_isMobilePlatform) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onSimulate,
                icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                label: Text('Simulate scan: $targetRoomId'),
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
            ),
          ],
        ],
      ),
    );
  }

  static bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);
}
