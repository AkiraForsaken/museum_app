import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

class BadgeReveal extends StatefulWidget {
  const BadgeReveal({super.key, this.size = 160});

  final double size;

  @override
  State<BadgeReveal> createState() => _BadgeRevealState();
}

class _BadgeRevealState extends State<BadgeReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  late final Animation<double> _scale = Tween<double>(begin: 0.5, end: 1.0)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerSize = widget.size * 0.8;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative outer glow.
          Container(
            width: widget.size + 80,
            height: widget.size + 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.brand.withValues(alpha: 0.18),
            ),
          ),
          // White ring.
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.brand.withValues(alpha: 0.1),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brand.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
          ),
          // Animated inner badge.
          FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Container(
                width: innerSize,
                height: innerSize,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppColors.brand, AppColors.brandDark],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.1),
                      blurRadius: 15,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.star_rounded,
                    color: AppColors.surface,
                    size: 56,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
