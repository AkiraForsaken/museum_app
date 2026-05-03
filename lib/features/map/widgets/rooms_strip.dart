import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/room.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class RoomsStrip extends StatelessWidget {
  const RoomsStrip({super.key, required this.rooms});

  final List<Room> rooms;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: rooms.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) => _RoomCard(room: rooms[index]),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/rooms/${room.id}'),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F2C2F33),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: room.heroImageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, _) =>
                      Container(color: AppColors.surfaceAlt),
                  errorWidget: (context, _, error) => Container(
                    color: AppColors.surfaceAlt,
                    child: const Icon(
                      Icons.museum_rounded,
                      color: AppColors.brand,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              room.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.subheader.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${room.floor} • ${room.wing}',
              style: AppText.secondary.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
