import 'package:flutter/material.dart';

import '../../../models/badge.dart' as app_model;
import 'badge_tile.dart';

class AchievementsStrip extends StatelessWidget {
  const AchievementsStrip({super.key, required this.badges});

  final List<app_model.Badge> badges;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: badges.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => BadgeTile(badge: badges[index]),
      ),
    );
  }
}
