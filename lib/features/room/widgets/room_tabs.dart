import 'package:flutter/material.dart';

import '../../../models/room.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/tip_card.dart';

enum RoomTab { info, audio, video, slides, artifacts }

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

class ComingSoonTabContent extends StatelessWidget {
  const ComingSoonTabContent({super.key, required this.tab});

  final RoomTab tab;

  String get _label {
    switch (tab) {
      case RoomTab.audio:
        return 'Audio';
      case RoomTab.video:
        return 'Video';
      case RoomTab.slides:
        return 'Slides';
      case RoomTab.info:
      case RoomTab.artifacts:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.construction_rounded,
                color: AppColors.brand,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                '$_label · Develop soon',
                style: AppText.subheader.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'This experience is on the roadmap. Check back in a future release.',
            style: AppText.body.copyWith(
              color: AppColors.inkSoft,
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoTabContent extends StatelessWidget {
  const InfoTabContent({super.key, required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          room.overview,
          style: AppText.body.copyWith(
            color: AppColors.inkSoft,
            fontSize: 16,
            height: 1.625,
          ),
        ),
        const SizedBox(height: 16),
        TipCard(body: room.explorerTip),
      ],
    );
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
