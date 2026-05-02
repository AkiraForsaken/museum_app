import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingScaffold(
      backgroundColor: AppColors.surface,
      activeTab: NavTab.home,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero Image Section ───────────────────────────────────────
            _HeroSection(),

            // ── Body Content ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // Title
                  Text(
                    'HCMUT MUSEUM\nCOMPANION',
                    textAlign: TextAlign.center,
                    style: AppText.pageTitle.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.15,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Feature Cards
                  _FeatureCard(
                    icon: Icons.headphones_rounded,
                    title: 'Smart Exploration',
                    description:
                        'Immerse yourself with AI audio guides and interactive 3D exhibit views.',
                  ),

                  const SizedBox(height: 12),

                  _FeatureCard(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Adventure Quest',
                    description:
                        'Take on fun tasks, discover treasures, and earn rewards.',
                  ),

                  const SizedBox(height: 36),

                  // Start Game Mode
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/quests'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Start Game Mode',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go('/map'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: const Text(
                        'Free Exploration',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // "See how it works" link
                  GestureDetector(
                    onTap: () {},
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.play_circle_outline_rounded,
                          color: AppColors.brand,
                          size: 20,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'SEE HOW IT WORKS',
                          style: TextStyle(
                            color: AppColors.brand,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Footer label
                  const Text(
                    'MUSEUM DIGITAL CONCIERGE V2.0',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.inkMuted,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hero Section ─────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Hero image with rounded bottom corners
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
          child: SizedBox(
            height: 300,
            width: double.infinity,
            child: Image.asset(
              'assets/images/hero_section_image.png',
              fit: BoxFit.cover,
              width: double.infinity,
              height: 300,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.museum_rounded,
                  size: 80,
                  color: Colors.white38,
                ),
              ),
            ),
          ),
        ),

        // Floating museum logo badge (overlaps hero image bottom edge)
        Positioned(
          bottom: -30,
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.museum_rounded,
                color: AppColors.brand,
                size: 32,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Feature Card ─────────────────────────────────────────────────────────────

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon badge
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.chipBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.brand, size: 22),
          ),

          const SizedBox(width: 14),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.button.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppText.secondary.copyWith(
                    fontSize: 13,
                    color: AppColors.inkSoft,
                    height: 1.4,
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

// // ── Bottom Navigation Bar ─────────────────────────────────────────────────────

// class _BottomNav extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _NavItem(
//                 icon: Icons.home_rounded,
//                 label: 'HOME',
//                 isActive: true,
//                 onTap: () => context.go('/'),
//               ),
//               _NavItem(
//                 icon: Icons.map_outlined,
//                 label: 'MAP',
//                 onTap: () {},
//               ),
//               _NavItem(
//                 icon: Icons.qr_code_scanner_rounded,
//                 label: 'SCAN',
//                 onTap: () => context.go('/scan'),
//               ),
//               _NavItem(
//                 icon: Icons.person_outline_rounded,
//                 label: 'PROFILE',
//                 onTap: () => context.go('/profile'),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _NavItem extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool isActive;
//   final VoidCallback onTap;

//   const _NavItem({
//     required this.icon,
//     required this.label,
//     required this.onTap,
//     this.isActive = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final color = isActive ? const Color(0xFF1A56F0) : const Color(0xFFAAAAAA);

//     return GestureDetector(
//       onTap: onTap,
//       behavior: HitTestBehavior.opaque,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Active home button gets a filled circle background
//           if (isActive)
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: const BoxDecoration(
//                 color: Color(0xFF1A56F0),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, color: Colors.white, size: 22),
//             )
//           else
//             Icon(icon, color: color, size: 22),

//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//               color: color,
//               letterSpacing: 0.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
