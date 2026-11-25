import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// BMW Remote Services Quick Controls matching the reference image.
/// Features 5 primary vehicle actions (Lock, Unlock, Lights, Horn, Climate)
/// with visual feedback, status badges, and expandable quick actions.
class BmwRemoteServicesCard extends StatefulWidget {
  final VoidCallback onLogServiceTap;
  final VoidCallback onRefillFuelTap;

  const BmwRemoteServicesCard({
    super.key,
    required this.onLogServiceTap,
    required this.onRefillFuelTap,
  });

  @override
  State<BmwRemoteServicesCard> createState() => _BmwRemoteServicesCardState();
}

class _BmwRemoteServicesCardState extends State<BmwRemoteServicesCard> {
  bool _isLocked = true;
  bool _isClimateOn = false;
  bool _isExpanded = false;
  String? _lastActionMessage;

  void _triggerFeedback(String message, {bool success = true}) {
    setState(() {
      _lastActionMessage = message;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: success ? AppColors.statusGreen : AppColors.statusCyan,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.whitePrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E2024),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.surfaceElevatedBorder),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. TOP ROW: 5 REMOTE ACTION BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Lock Button
                _buildActionButton(
                  icon: Icons.lock_outline_rounded,
                  label: 'Lock',
                  isActive: _isLocked,
                  activeColor: AppColors.whitePrimary,
                  onTap: () {
                    setState(() => _isLocked = true);
                    _triggerFeedback('All doors locked • Alarm armed');
                  },
                ),

                // 2. Unlock Button
                _buildActionButton(
                  icon: Icons.lock_open_rounded,
                  label: 'Unlock',
                  isActive: !_isLocked,
                  activeColor: AppColors.statusAmber,
                  onTap: () {
                    setState(() => _isLocked = false);
                    _triggerFeedback('Driver door unlocked • Welcome to BMW M340i');
                  },
                ),

                // 3. Headlights Button
                _buildActionButton(
                  icon: Icons.highlight_rounded,
                  label: 'Lights',
                  isActive: false,
                  activeColor: AppColors.whitePrimary,
                  onTap: () {
                    _triggerFeedback('Headlights flashed • 3 quick pulses');
                  },
                ),

                // 4. Horn Button
                _buildActionButton(
                  icon: Icons.campaign_outlined,
                  label: 'Horn',
                  isActive: false,
                  activeColor: AppColors.whitePrimary,
                  onTap: () {
                    _triggerFeedback('Horn sounded • 2 acoustic chirps');
                  },
                ),

                // 5. Climate / Pre-conditioning Button
                _buildActionButton(
                  icon: Icons.air_rounded,
                  label: 'Climate',
                  isActive: _isClimateOn,
                  activeColor: AppColors.statusCyan,
                  onTap: () {
                    setState(() => _isClimateOn = !_isClimateOn);
                    if (_isClimateOn) {
                      _triggerFeedback('Cabin climate pre-conditioning started • 21.0°C');
                    } else {
                      _triggerFeedback('Cabin climate pre-conditioning turned off');
                    }
                  },
                ),
              ],
            ),
          ),

          // Subtle Divider
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFF2E3036),
          ),

          // 2. BOTTOM HEADER: "Remote Services" with Expand Chevron
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Remote Services',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_lastActionMessage != null && !_isExpanded) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.statusCyan,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 160),
                          child: Text(
                            _lastActionMessage!,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. EXPANDABLE SECTION (Quick Logs: "Log Service", "Refill Fuel")
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 260),
            crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(left: 14, right: 14, bottom: 14),
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Log Service Action
                      Expanded(
                        child: InkWell(
                          onTap: widget.onLogServiceTap,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.surfaceElevatedBorder,
                                width: 1,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.build_rounded, size: 15, color: AppColors.whitePrimary),
                                SizedBox(width: 8),
                                Text(
                                  'Log Service',
                                  style: TextStyle(
                                    color: AppColors.whitePrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Refill Fuel Action
                      Expanded(
                        child: InkWell(
                          onTap: widget.onRefillFuelTap,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.surfaceElevatedBorder,
                                width: 1,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_gas_station_rounded, size: 15, color: AppColors.statusAmber),
                                SizedBox(width: 8),
                                Text(
                                  'Refill Fuel',
                                  style: TextStyle(
                                    color: AppColors.whitePrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.12) : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? activeColor : AppColors.surfaceElevatedBorder,
            width: isActive ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? activeColor : AppColors.whitePrimary,
            ),
          ],
        ),
      ),
    );
  }
}

