import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

enum RoomTab { info, video, slides, artifacts, audio }

class RoomTabs extends StatelessWidget {
  const RoomTabs({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final RoomTab selectedTab;
  final ValueChanged<RoomTab> onTabSelected;

  static const List<_RoomTabItem> _items = [
    _RoomTabItem(
      tab: RoomTab.info,
      label: 'INFO',
      icon: Icons.info_outline_rounded,
    ),
    _RoomTabItem(
      tab: RoomTab.audio,
      label: 'AUDIO',
      icon: Icons.play_circle_outline_rounded,
    ),
    _RoomTabItem(
      tab: RoomTab.video,
      label: 'VIDEO',
      icon: Icons.video_library_outlined,
    ),
    _RoomTabItem(
      tab: RoomTab.slides,
      label: 'SLIDES',
      icon: Icons.slideshow_outlined,
    ),
    _RoomTabItem(
      tab: RoomTab.artifacts,
      label: 'ARTIFACTS',
      icon: Icons.grid_view_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _items.map((item) {
          final isSelected = selectedTab == item.tab;
          return Expanded(
            child: InkWell(
              onTap: () => onTabSelected(item.tab),
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Icon(
                        item.icon,
                        color: isSelected ? AppColors.brand : AppColors.inkSoft,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: AppText.caption.copyWith(
                        fontSize: 11,
                        color: isSelected ? AppColors.ink : AppColors.inkSoft,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TabContentPlaceholder extends StatelessWidget {
  const TabContentPlaceholder({super.key, required this.tab});

  final RoomTab tab;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        '${_labelFor(tab)}: Coming soon',
        style: AppText.secondary.copyWith(
          fontSize: 14,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }

  String _labelFor(RoomTab tab) {
    switch (tab) {
      case RoomTab.info:
        return 'Info';
      case RoomTab.audio:
        return 'Audio';
      case RoomTab.video:
        return 'Video';
      case RoomTab.slides:
        return 'Slides';
      case RoomTab.artifacts:
        return 'Artifacts';
    }
  }
}

class _RoomTabItem {
  const _RoomTabItem({
    required this.tab,
    required this.label,
    required this.icon,
  });

  final RoomTab tab;
  final String label;
  final IconData icon;
}
