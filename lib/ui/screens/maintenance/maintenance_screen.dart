import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/vehicle_model.dart';
import '../../widgets/quick_modals.dart';

class MaintenanceScreen extends StatefulWidget {
  final Vehicle vehicle;
  final List<ServiceRecord> services;
  final Function(ServiceRecord) onAddService;

  const MaintenanceScreen({
    super.key,
    required this.vehicle,
    required this.services,
    required this.onAddService,
  });

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Routine', 'Tyres', 'Brakes', 'Wash'];

  @override
  Widget build(BuildContext context) {
    final filteredServices = _selectedCategory == 'All'
        ? widget.services
        : widget.services.where((s) => s.category == _selectedCategory).toList();

    final totalSpent = widget.services.fold<double>(0, (sum, item) => sum + item.costAmount);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),

          // 1. TOP HEADER (Icon + Title + Add Button)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceElevated,
                      border: Border.all(color: AppColors.whitePrimary, width: 1.5),
                    ),
                    child: const Icon(Icons.build_rounded, color: AppColors.whitePrimary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Service & Repairs',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.vehicle.name} • ${widget.vehicle.registrationNumber}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // "+ Log" Action Button (Pure White Monochromatic Luxury)
              InkWell(
                onTap: () {
                  QuickModals.showLogServiceDialog(context: context, onSave: widget.onAddService);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.whitePrimary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_rounded, color: AppColors.textDark, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Log',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 2. OVERVIEW METRICS CARDS (Total Spent, Last Serviced, Health Score)
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: 'Total Spent',
                  value: '₹ ${totalSpent.toStringAsFixed(0)}',
                  icon: Icons.receipt_long_rounded,
                  accentColor: AppColors.whitePrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  label: 'Next Due',
                  value: '25 Jul 2026',
                  icon: Icons.calendar_today_rounded,
                  accentColor: AppColors.statusCyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  label: 'Health',
                  value: '96% Optimal',
                  icon: Icons.check_circle_outline_rounded,
                  accentColor: AppColors.statusGreen,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 3. VEHICLE CARE & MAINTENANCE MODULES (All 8 features from user spec)
          const Text(
            'Vehicle Care & Health Checks',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
            ),
            child: Column(
              children: [
                // 1. Regular service reminders
                _buildCareRow(
                  icon: Icons.alarm_rounded,
                  iconColor: AppColors.statusCyan,
                  title: 'Regular Service Reminder',
                  subtitle: 'Due in 6,580 km or 25 Jul 2026',
                  statusPill: 'Scheduled',
                  pillBg: AppColors.surfaceElevated,
                  pillColor: AppColors.statusCyan,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // 2. Oil & Filter Replacement
                _buildCareRow(
                  icon: Icons.oil_barrel_rounded,
                  iconColor: AppColors.whitePrimary,
                  title: 'Oil & Filter Replacement',
                  subtitle: 'Castrol 0W-30 • Replaced at 15,200 km',
                  statusPill: 'Healthy',
                  pillBg: AppColors.statusGreenBadgeBg,
                  pillColor: AppColors.statusGreen,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // 3. Tyre Pressure Checks
                _buildCareRow(
                  icon: Icons.speed_rounded,
                  iconColor: AppColors.statusAmber,
                  title: 'Tyre Pressure Checks',
                  subtitle: 'Front: ${widget.vehicle.tyrePressureFrontPsi.toInt()} PSI • Rear: ${widget.vehicle.tyrePressureRearPsi.toInt()} PSI',
                  statusPill: 'Optimal',
                  pillBg: AppColors.statusGreenBadgeBg,
                  pillColor: AppColors.statusGreen,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // 4. Tyre Rotation & Replacement
                _buildCareRow(
                  icon: Icons.sync_rounded,
                  iconColor: AppColors.statusPurple,
                  title: 'Tyre Rotation & Replacement',
                  subtitle: widget.vehicle.tyreCondition,
                  statusPill: '7.2 mm',
                  pillBg: AppColors.surfaceElevated,
                  pillColor: AppColors.whitePrimary,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // 5. Battery Health & Replacement
                _buildCareRow(
                  icon: Icons.battery_charging_full_rounded,
                  iconColor: AppColors.statusCyan,
                  title: 'Battery Health & Voltage',
                  subtitle: '12.8V Standing • AGM OEM Battery',
                  statusPill: '${widget.vehicle.batteryHealthPct}% Healthy',
                  pillBg: AppColors.statusGreenBadgeBg,
                  pillColor: AppColors.statusGreen,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // 6. Car Wash Reminders
                _buildCareRow(
                  icon: Icons.local_car_wash_rounded,
                  iconColor: AppColors.statusCyan,
                  title: 'Car Wash & Detailing',
                  subtitle: 'Ceramic Booster applied 28 Feb 2026',
                  statusPill: 'Protected',
                  pillBg: AppColors.surfaceElevated,
                  pillColor: AppColors.statusCyan,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // 7. Free Service / Warranty Tracking
                _buildCareRow(
                  icon: Icons.verified_user_rounded,
                  iconColor: AppColors.whitePrimary,
                  title: 'Free Service / Warranty Tracking',
                  subtitle: 'Warranty Valid until ${widget.vehicle.warrantyExpiryDate}',
                  statusPill: 'Active BSI+',
                  pillBg: AppColors.surfaceElevated,
                  pillColor: AppColors.whitePrimary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 4. REPAIR & MAINTENANCE HISTORY
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Repair & Maintenance History',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${filteredServices.length} Records',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Category filter pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedCategory = cat),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevatedBorder,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? AppColors.textDark : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          // Empty state when no service records match
          if (filteredServices.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.surfaceCardBorder),
              ),
              child: Column(
                children: [
                  const Icon(Icons.build_circle_outlined, color: AppColors.textMuted, size: 40),
                  const SizedBox(height: 12),
                  const Text(
                    'No Service Logs Yet',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap "+ Log" above to record your maintenance or repair entry.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whitePrimary,
                      foregroundColor: AppColors.textDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      QuickModals.showLogServiceDialog(context: context, onSave: widget.onAddService);
                    },
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Log First Service', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ],
              ),
            ),

          // History Log Cards
          ...filteredServices.map((srv) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          srv.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '₹ ${srv.costAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.whitePrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${srv.serviceDate} • ${srv.serviceCentreName}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                  if (srv.notes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        srv.notes,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),

          const SizedBox(height: 120), // Padding to clear bottom capsule
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String statusPill,
    required Color pillBg,
    required Color pillColor,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Text(
          statusPill,
          style: TextStyle(
            color: pillColor.withValues(alpha: 0.65),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
