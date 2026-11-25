import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// BMW Luxury Studio Range & Fuel Telemetry Card matching the official reference screen.
/// Features a cyan top gauge accent bar, status label, and high-contrast bold stats: "84 % / 560 km".
class BmwRangeCard extends StatelessWidget {
  final double fuelPercent;
  final int rangeKm;
  final VoidCallback? onTap;

  const BmwRangeCard({
    super.key,
    this.fuelPercent = 84.0,
    this.rangeKm = 560,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 74,
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              // Top Cyan Accent Gauge Line (proportional gauge with angled edge)
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  height: 3,
                  width: 120,
                  decoration: BoxDecoration(
                    color: AppColors.statusCyan,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.statusCyan.withValues(alpha: 0.7),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),

              // Card Contents
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left: Battery / Fuel Pump Icon + Label
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surfaceElevated,
                            border: Border.all(
                              color: AppColors.surfaceElevatedBorder,
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.local_gas_station_rounded,
                            color: AppColors.whitePrimary,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Fuel & Range',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Standard Tank Level',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Right: "84 % / 560 km" High Legibility Typography
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${fuelPercent.toInt()}',
                            style: const TextStyle(
                              color: AppColors.whitePrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const TextSpan(
                            text: ' % ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(
                            text: '/ ',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          TextSpan(
                            text: '$rangeKm',
                            style: const TextStyle(
                              color: AppColors.whitePrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const TextSpan(
                            text: ' km',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

