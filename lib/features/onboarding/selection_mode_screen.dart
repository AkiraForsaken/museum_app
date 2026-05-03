import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_museum_data.dart';
import '../../providers/museum_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/floating_scaffold.dart';
import 'widgets/mode_card.dart';

class SelectionModeScreen extends ConsumerWidget {
  const SelectionModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final displayName = currentUserAsync.maybeWhen(
      data: (user) => user.displayName,
      orElse: () => 'Explorer',
    );

    return FloatingScaffold(
      activeTab: null,
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: currentUserAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _SelectionModeContent(displayName: 'Explorer'),
          data: (_) => _SelectionModeContent(displayName: displayName),
        ),
      ),
    );
  }
}

class _SelectionModeContent extends StatelessWidget {
  const _SelectionModeContent({required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $displayName',
            style: AppText.secondary.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose Your Journey',
            style: AppText.pageTitle.copyWith(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.9,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 24),
          ModeCard(
            eyebrow: 'Standard Experience',
            title: 'Basic Discovery',
            body:
                'Free exploration through rooms, learning details at your own '
                'pace. Perfect for those who seek tranquility and deep '
                'artistic connection.',
            ctaLabel: 'Select',
            onPressed: () => context.go('/map'),
            imageUrl: MockMuseumData.universeHeroImageUrl,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.surfaceAlt, AppColors.surface],
            ),
            variant: ModeCardVariant.outlined,
          ),
          const SizedBox(height: 24),
          ModeCard(
            eyebrow: 'Interactive Game',
            title: 'Adventure Mode',
            body:
                'Become a treasure hunter, solve puzzles, and collect rewards. '
                'A vibrant, gamified experience for the curious and the brave.',
            ctaLabel: 'Select',
            onPressed: () => context.go('/quests'),
            imageUrl:
                'https://www.figma.com/api/mcp/asset/457c0afc-3ff5-4a05-aa58-11647298f625',
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.brand, AppColors.brandDark],
            ),
            variant: ModeCardVariant.filled,
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: AppColors.divider.withValues(alpha: 0.7),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F2C2F33),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Not sure which to choose?',
                        style: AppText.subheader.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Feel free to ask our staff before you begin.',
                        style: AppText.body.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brand,
                          side: BorderSide(
                            color: AppColors.divider.withValues(alpha: 0.8),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                        ),
                        child: Text(
                          'Ask Our Staff',
                          style: AppText.button.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: () => context.go('/'),
              style: TextButton.styleFrom(foregroundColor: AppColors.inkSoft),
              child: Text(
                'Skip — go to Home',
                style: AppText.button.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
