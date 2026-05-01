import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Which tab is currently active.
/// The integer value maps directly to the tab's position (0-based).
enum NavTab { home, map, scan, profile }

class BottomNavBar extends StatelessWidget {
  /// Pass the tab that belongs to the current screen so it gets highlighted.
  final NavTab activeTab;

  const BottomNavBar({super.key, required this.activeTab});

  // Central list of tab definitions — add/remove tabs here only.
  static const List<_TabData> _tabs = [
    _TabData(tab: NavTab.home, icon: Icons.home_rounded, label: 'HOME', route: '/'),
    _TabData(tab: NavTab.map, icon: Icons.map_outlined, label: 'MAP', route: '/map'),
    _TabData(tab: NavTab.scan, icon: Icons.qr_code_scanner_rounded, label: 'SCAN', route: '/scan'),
    _TabData(tab: NavTab.profile, icon: Icons.person_outline_rounded, label: 'PROFILE', route: '/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _tabs
                .map((tab) => _NavItem(
                      data: tab,
                      isActive: activeTab == tab.tab,
                      onTap: () => _onTap(context, tab),
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context, _TabData tab) {
    // Don't navigate if already on this tab (avoids unnecessary rebuilds).
    if (activeTab == tab.tab) return;
    context.go(tab.route);
  }
}

// ── Internal data model ───────────────────────────────────────────────────────

class _TabData {
  final NavTab tab;
  final IconData icon;
  final String label;
  final String route;

  const _TabData({
    required this.tab,
    required this.icon,
    required this.label,
    required this.route,
  });
}

// ── Single nav item ───────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final _TabData data;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.data,
    required this.isActive,
    required this.onTap,
  });

  static const _blue = Color(0xFF1A56F0);
  static const _grey = Color(0xFFAAAAAA);

  @override
  Widget build(BuildContext context) {
    final color = isActive ? _blue : _grey;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Active tab gets a filled blue circle; others are plain icons.
          if (isActive)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: _blue,
                shape: BoxShape.circle,
              ),
              child: Icon(data.icon, color: Colors.white, size: 22),
            )
          else
            Icon(data.icon, color: color, size: 22),

          const SizedBox(height: 4),

          Text(
            data.label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}