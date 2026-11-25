import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class FrostedBottomNavBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const FrostedBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  State<FrostedBottomNavBar> createState() => _FrostedBottomNavBarState();
}

class _FrostedBottomNavBarState extends State<FrostedBottomNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Smooth, low, and minimal subtle bounce animation (380ms)
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 380),
      vsync: this,
    );

    // Extremely low, minimal, and subtle micro-bounce curve
    _scaleAnimation = TweenSequence<double>([
      // 1. Subtle, gentle micro-compression (1.0 -> 0.970)
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.970)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 38,
      ),
      // 2. Micro spring release overshoot (0.970 -> 1.008)
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.970, end: 1.008)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 38,
      ),
      // 3. Gentle settle back to 1.0 (1.008 -> 1.0)
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.008, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 24,
      ),
    ]).animate(_bounceController);
  }

  @override
  void didUpdateWidget(FrostedBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      if (!_bounceController.isAnimating) {
        _bounceController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _handleTap(int index) {
    _bounceController.forward(from: 0.0);
    widget.onTabSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    // 3 Primary Navigation Items:
    // 0: Home (Overview)
    // 1: Maintenance (Service & Repairs)
    // 2: My Vehicle (Details & Documents)
    final tabs = [
      (Icons.home_rounded, 'Home'),
      (Icons.build_rounded, 'Maintenance'),
      (Icons.directions_car_rounded, 'My Vehicle'),
    ];

    return ScaleTransition(
      scale: _scaleAnimation,
      child: SizedBox(
        width: 260,
        height: 61,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.60),
                blurRadius: 28,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1.0,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF2E3137).withValues(alpha: 0.82),
                      const Color(0xFF1E2024).withValues(alpha: 0.85),
                      const Color(0xFF16171A).withValues(alpha: 0.92),
                    ],
                  ),
                ),
                child: Row(
                  children: List.generate(tabs.length, (index) {
                    final isSelected = widget.selectedIndex == index;
                    final (icon, tooltip) = tabs[index];

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _handleTap(index),
                        child: Center(
                          child: AnimatedScale(
                            scale: isSelected ? 1.10 : 0.95,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.fastOutSlowIn,
                            child: Icon(
                              icon,
                              size: 24,
                              color: isSelected
                                  ? AppColors.whitePrimary
                                  : AppColors.textMuted.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The subtle vignette gradient positioned behind the capsule at the bottom of the screen.
class BottomVignetteOverlay extends StatelessWidget {
  const BottomVignetteOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              AppColors.studioBottom.withValues(alpha: 0.35),
              AppColors.studioBottom.withValues(alpha: 0.75),
              AppColors.studioBottom.withValues(alpha: 0.96),
            ],
          ),
        ),
      ),
    );
  }
}
