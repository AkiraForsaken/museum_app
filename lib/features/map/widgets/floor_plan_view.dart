import 'package:flutter/material.dart';

import '../../../models/room.dart';
import '../../../theme/app_colors.dart';
import 'room_pin.dart';

class FloorPlanView extends StatelessWidget {
  const FloorPlanView({
    super.key,
    required this.floorNumber,
    required this.rooms,
    required this.activeRoomId,
    required this.onRoomTap,
  });

  final int floorNumber;
  final List<Room> rooms;
  final String? activeRoomId;
  final ValueChanged<Room> onRoomTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFE8EDF5),
          borderRadius: BorderRadius.circular(40),
        ),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Stack(
            children: [
              CustomPaint(
                size: Size.infinite,
                painter: _FloorPlanPainter(floorNumber: floorNumber),
              ),
              for (final room in rooms)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment(room.pinX * 2 - 1, room.pinY * 2 - 1),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          room.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        RoomPin(
                          isActive: room.id == activeRoomId,
                          onTap: () => onRoomTap(room),
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: _MarkerPill(
                    label: 'Entrance',
                    color: AppColors.brand,
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: _MarkerPill(
                    label: 'Exit',
                    color: AppColors.brandDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkerPill extends StatelessWidget {
  const _MarkerPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _FloorPlanPainter extends CustomPainter {
  const _FloorPlanPainter({required this.floorNumber});

  final int floorNumber;

  @override
  void paint(Canvas canvas, Size size) {
    final wallPaint = Paint()..color = Colors.white.withValues(alpha: 0.95);
    final hallPaint = Paint()..color = const Color(0xFFD7DEE8);

    final hallRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.46,
        size.height * 0.1,
        size.width * 0.08,
        size.height * 0.72,
      ),
      const Radius.circular(16),
    );
    canvas.drawRRect(hallRect, hallPaint);

    final rooms = switch (floorNumber) {
      1 => [
        Rect.fromLTWH(
          size.width * 0.18,
          size.height * 0.22,
          size.width * 0.28,
          size.height * 0.22,
        ),
        Rect.fromLTWH(
          size.width * 0.56,
          size.height * 0.2,
          size.width * 0.28,
          size.height * 0.26,
        ),
        Rect.fromLTWH(
          size.width * 0.18,
          size.height * 0.56,
          size.width * 0.64,
          size.height * 0.18,
        ),
      ],
      2 => [
        Rect.fromLTWH(
          size.width * 0.16,
          size.height * 0.22,
          size.width * 0.3,
          size.height * 0.22,
        ),
        Rect.fromLTWH(
          size.width * 0.56,
          size.height * 0.18,
          size.width * 0.28,
          size.height * 0.3,
        ),
        Rect.fromLTWH(
          size.width * 0.56,
          size.height * 0.54,
          size.width * 0.28,
          size.height * 0.18,
        ),
        Rect.fromLTWH(
          size.width * 0.16,
          size.height * 0.58,
          size.width * 0.66,
          size.height * 0.18,
        ),
      ],
      _ => [
        Rect.fromLTWH(
          size.width * 0.16,
          size.height * 0.2,
          size.width * 0.68,
          size.height * 0.2,
        ),
        Rect.fromLTWH(
          size.width * 0.16,
          size.height * 0.5,
          size.width * 0.28,
          size.height * 0.2,
        ),
        Rect.fromLTWH(
          size.width * 0.56,
          size.height * 0.48,
          size.width * 0.28,
          size.height * 0.24,
        ),
      ],
    };

    for (final roomRect in rooms) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(roomRect, const Radius.circular(24)),
        wallPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloorPlanPainter oldDelegate) {
    return oldDelegate.floorNumber != floorNumber;
  }
}
