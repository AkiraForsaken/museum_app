import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'bottom_nav_bar.dart';

/// Scaffold wrapper that mounts [BottomNavBar] as a floating pill above the
/// content (instead of `Scaffold.bottomNavigationBar` which renders flat).
///
/// Body always reserves bottom padding so its content cannot end up under the
/// nav. Pass `activeTab: null` to hide the nav (e.g. login/register screens).
class FloatingScaffold extends StatelessWidget {
  final Widget body;
  final NavTab? activeTab;
  final Color backgroundColor;

  /// Set true on screens with hero images that need to bleed under the status
  /// bar (Room, Artifact). Body content must then add its own SafeArea.
  final bool extendBodyBehindAppBar;
  final PreferredSizeWidget? appBar;

  const FloatingScaffold({
    super.key,
    required this.body,
    this.activeTab,
    this.backgroundColor = AppColors.surface,
    this.extendBodyBehindAppBar = false,
    this.appBar,
  });

  // Reserved height under content so the floating nav never overlaps it:
  // nav inner height (~64) + side padding 12 + bottom inset estimate.
  static const double _bodyBottomReserve = 100;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      extendBody: true,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      appBar: appBar,
      body: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: activeTab == null ? 0 : _bodyBottomReserve,
                ),
                child: body,
              ),
            ),
          ),
          if (activeTab != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BottomNavBar(activeTab: activeTab!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
