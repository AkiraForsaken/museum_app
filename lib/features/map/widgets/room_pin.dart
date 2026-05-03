import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

class RoomPin extends StatefulWidget {
  const RoomPin({super.key, required this.isActive, required this.onTap});

  final bool isActive;
  final VoidCallback onTap;

  @override
  State<RoomPin> createState() => _RoomPinState();
}

class _RoomPinState extends State<RoomPin> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: 1.15,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.2,
    end: 0.6,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant RoomPin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimation() {
    if (widget.isActive) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = widget.isActive ? _scale.value : 1.0;
          return Transform.scale(
            scale: scale,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (widget.isActive)
                  Opacity(
                    opacity: _opacity.value,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.brand,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                child!,
              ],
            ),
          );
        },
        child: Container(
          width: widget.isActive ? 24 : 20,
          height: widget.isActive ? 24 : 20,
          decoration: BoxDecoration(
            color: widget.isActive ? AppColors.brand : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.isActive ? Colors.white : AppColors.brand,
              width: widget.isActive ? 2.5 : 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: widget.isActive ? Colors.white : AppColors.brand,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
