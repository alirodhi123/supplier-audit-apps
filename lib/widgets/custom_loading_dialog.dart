import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// =======================================================
/// MODERN LOADING DIALOG (STATIC HELPER)
/// =======================================================
class ModernLoading {
  static bool _isDialogOpen = false;

  static void show({String message = "Please wait..."}) {
    if (_isDialogOpen) return;
    _isDialogOpen = true;

    Get.dialog(
      barrierColor: Colors.black.withOpacity(0.35),
      barrierDismissible: false,
      Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.92, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) {
            return Opacity(
              opacity: scale,
              child: Transform.scale(
                scale: scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// ===== HOURGLASS =====
                    const AnimatedHourglass(),

                    const SizedBox(height: 18),

                    /// ===== TEXT =====
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        decoration: TextDecoration.none,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ).then((_) => _isDialogOpen = false);
  }

  static void close() {
    if (_isDialogOpen && (Get.isDialogOpen ?? false)) {
      Get.back();
      _isDialogOpen = false;
    }
  }
}

/// =======================================================
/// ANIMATED HOURGLASS WIDGET
/// =======================================================
class AnimatedHourglass extends StatefulWidget {
  const AnimatedHourglass({super.key});

  @override
  State<AnimatedHourglass> createState() => _AnimatedHourglassState();
}

class _AnimatedHourglassState extends State<AnimatedHourglass>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _rotation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 0.5)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: ConstantTween(0.5),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.5, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 30,
      ),
    ]).animate(_controller);
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _rotation,
      child: Icon(
        Icons.hourglass_empty_rounded,
        size: 50,
        color: const Color(0xFF2D9966),
        shadows: [
          Shadow(
            color: const Color(0xFF2D9966).withOpacity(0.35),
            blurRadius: 18,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
