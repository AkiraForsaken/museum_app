import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/floating_scaffold.dart';

const _heroImageUrl =
    'https://images.unsplash.com/photo-1554907984-15263bfd63bd?auto=format&fit=crop&w=1200&q=80';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingScaffold(
      backgroundColor: AppColors.surface,
      activeTab: null,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _HeroBanner(),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'HCMUT MUSEUM\nCOMPANION',
              textAlign: TextAlign.center,
              style: AppText.pageTitle.copyWith(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                height: 1.25,
                letterSpacing: -0.9,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _FeatureCard(
                  icon: Icons.headphones_rounded,
                  title: 'Smart Exploration',
                  body:
                      'Immerse yourself with AI audio guides and interactive 3D exhibit views.',
                ),
                SizedBox(height: 16),
                _FeatureCard(
                  icon: Icons.auto_awesome_rounded,
                  title: 'Adventure Quest',
                  body:
                      'Take on fun tasks, discover treasures, and earn rewards.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: _StartExperienceButton(
              onPressed: () {
                final loggedIn = AuthService.currentUser != null;
                context.go(loggedIn ? '/home' : '/login');
              },
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: () => _showHowItWorks(context),
              icon: const Icon(
                Icons.play_circle_outline_rounded,
                color: AppColors.brand,
                size: 20,
              ),
              label: Text(
                'SEE HOW IT WORKS',
                style: AppText.button.copyWith(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: Opacity(
              opacity: 0.4,
              child: Text(
                'MUSEUM DIGITAL CONCIERGE V2.0',
                style: AppText.caption.copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showHowItWorks(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              alignment: Alignment.center,
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('How it works', style: AppText.subheader),
            const SizedBox(height: 12),
            Text(
              '1. Sign in or create your explorer account.\n'
              '2. Pick Game Mode for guided quests, or Basic Mode to explore freely.\n'
              '3. Scan QR codes near rooms and artifacts to unlock content.\n'
              '4. Earn points, badges, and redeem rewards in the catalog.',
              style: AppText.body.copyWith(color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 397,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(48),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: _heroImageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, _) =>
                      Container(color: AppColors.surfaceAlt),
                  errorWidget: (context, _, error) => Container(
                    color: AppColors.surfaceAlt,
                    child: const Icon(
                      Icons.account_balance_rounded,
                      color: AppColors.brand,
                      size: 64,
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x33000000),
                        Color(0x00F4F6FB),
                        AppColors.surfaceAlt,
                      ],
                      stops: [0, 0.5, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -40,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(21),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x142C2F33),
                      blurRadius: 20,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: AppColors.brand,
                  size: 40,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.brand.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppColors.brand, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.subheader.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppText.body.copyWith(
                    color: AppColors.inkSoft,
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StartExperienceButton extends StatelessWidget {
  const _StartExperienceButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.brand, AppColors.brandDark],
          ),
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 15,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Text(
          'Start Experience',
          style: AppText.button.copyWith(
            color: const Color(0xFFF1F2FF),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
