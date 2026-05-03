import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class ScanOverlay extends StatelessWidget {
  const ScanOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Scan QR Code',
              style: AppText.pageTitle.copyWith(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Point camera at QR plaque',
              style: AppText.body.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 28),
            CustomPaint(
              size: const Size(260, 260),
              painter: _ScanFramePainter(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;
    final framePaint = Paint()
      ..color = AppColors.brand
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const frameSize = 220.0;
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: frameSize,
      height: frameSize,
    );

    final background = Path()..addRect(Offset.zero & size);
    final cutout = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(24)));
    final overlay = Path.combine(PathOperation.difference, background, cutout);
    canvas.drawPath(overlay, overlayPaint);

    const length = 32.0;
    const radius = 24.0;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(radius));

    void drawCorner(Offset start, Offset hEnd, Offset vEnd) {
      canvas.drawLine(start, hEnd, framePaint);
      canvas.drawLine(start, vEnd, framePaint);
    }

    drawCorner(
      Offset(rrect.left, rrect.top + radius),
      Offset(rrect.left, rrect.top + radius + length),
      Offset(rrect.left + length, rrect.top + radius),
    );
    drawCorner(
      Offset(rrect.right, rrect.top + radius),
      Offset(rrect.right, rrect.top + radius + length),
      Offset(rrect.right - length, rrect.top + radius),
    );
    drawCorner(
      Offset(rrect.left, rrect.bottom - radius),
      Offset(rrect.left, rrect.bottom - radius - length),
      Offset(rrect.left + length, rrect.bottom - radius),
    );
    drawCorner(
      Offset(rrect.right, rrect.bottom - radius),
      Offset(rrect.right, rrect.bottom - radius - length),
      Offset(rrect.right - length, rrect.bottom - radius),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
