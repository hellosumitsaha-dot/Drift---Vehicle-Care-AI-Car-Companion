import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';

/// Fixed full-width bottom navigation bar stuck cleanly to the bottom edge.
/// Features 4 minimalist tabs with the centered **Gear** AI icon using a
/// subtle fast-slow looping shine sweep and zero enclosing capsule.
class FixedBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onGearTap;

  const FixedBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    this.onGearTap,
  });

  static const _tabs = [
    (Icons.home_outlined, Icons.home_rounded, 'Home', 0),
    (Icons.event_note_outlined, Icons.event_note_rounded, 'Checkups', 1),
    (Icons.directions_car_outlined, Icons.directions_car_rounded, 'Renewals', 2),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile', 3),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.canvasDark,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.12),
            width: 0.9,
          ),
        ),
      ),
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            _buildNavTab(_tabs[0]),
            _buildNavTab(_tabs[1]),
            _buildCenterGearButton(),
            _buildNavTab(_tabs[2]),
            _buildNavTab(_tabs[3]),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTab((IconData, IconData, String, int) tab) {
    final (outlineIcon, filledIcon, label, index) = tab;
    final isSelected = selectedIndex == index;
    final color = isSelected
        ? AppColors.whitePrimary
        : AppColors.textMuted.withValues(alpha: 0.72);

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTabSelected(index),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.06 : 1.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                child: Icon(
                  isSelected ? filledIcon : outlineIcon,
                  size: 22,
                  color: color,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterGearButton() {
    return Expanded(
      child: Semantics(
        button: true,
        label: 'Gear AI Assistant',
        child: GestureDetector(
          key: const ValueKey<String>('gear_nav_button'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.lightImpact();
            onGearTap?.call();
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _ShiningAiNavIcon(),
              const SizedBox(height: 3),
              Text(
                'Gear',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.78),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShiningAiNavIcon extends StatefulWidget {
  const _ShiningAiNavIcon();

  @override
  State<_ShiningAiNavIcon> createState() => _ShiningAiNavIconState();
}

class _ShiningAiNavIconState extends State<_ShiningAiNavIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shineCurve;
  Timer? _loopPauseTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    // Fast initial gleam acceleration that eases slowly across the icon.
    _shineCurve = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.12, 0.92, 0.22, 1.0),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _loopPauseTimer?.cancel();
        _loopPauseTimer = Timer(const Duration(milliseconds: 650), () {
          if (mounted) {
            _controller.forward(from: 0.0);
          }
        });
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _loopPauseTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppColors.textMuted.withValues(alpha: 0.76);
    return AnimatedBuilder(
      animation: _shineCurve,
      builder: (context, child) {
        final center = -0.5 + (_shineCurve.value * 2.0);
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: const Alignment(-1.0, -0.35),
              end: const Alignment(1.0, 0.35),
              colors: [
                baseColor,
                AppColors.whitePrimary,
                baseColor,
              ],
              stops: [
                (center - 0.32).clamp(0.0, 1.0),
                center.clamp(0.0, 1.0),
                (center + 0.32).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: const Icon(
        Icons.auto_awesome_outlined,
        size: 22,
        color: AppColors.whitePrimary,
      ),
    );
  }
}
