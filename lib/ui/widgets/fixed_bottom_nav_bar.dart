import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Fixed full-width bottom navigation bar stuck cleanly to the bottom edge.
/// Separated from the content viewport by a subtle hairline border and uses
/// restrained monochrome icons + clear labels for effortless navigation.
class FixedBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const FixedBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  static const _tabs = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.event_note_outlined, Icons.event_note_rounded, 'Checkups'),
    (Icons.directions_car_outlined, Icons.directions_car_rounded, 'Renewals'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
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
          children: List.generate(_tabs.length, (index) {
            final isSelected = selectedIndex == index;
            final (outlineIcon, filledIcon, label) = _tabs[index];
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
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
