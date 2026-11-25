import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/quick_modals.dart';
import '../service_request/booking_detail_screen.dart';
import '../service_request/request_service_screen.dart';

class MaintenanceScreen extends StatefulWidget {
  final Vehicle vehicle;
  final List<ServiceRecord> services;
  final Function(ServiceRecord) onAddService;
  final VoidCallback? onAddVehicle;

  const MaintenanceScreen({
    super.key,
    required this.vehicle,
    required this.services,
    required this.onAddService,
    this.onAddVehicle,
  });

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Routine', 'Tyres', 'Brakes', 'Wash'];
  List<Booking> _bookings = [];
  bool _isLoadingBookings = false;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  @override
  void didUpdateWidget(MaintenanceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final userId = AuthService.instance.currentUser?.id;
    if (userId == null || userId.isEmpty) return;
    setState(() => _isLoadingBookings = true);
    try {
      final items = await AuthService.instance.bookingRepo.fetchCustomerBookings(userId);
      if (mounted) {
        setState(() {
          _bookings = items;
          _isLoadingBookings = false;
        });
      }
    } catch (e) {
      debugPrint('Load bookings notice: $e');
      if (mounted) setState(() => _isLoadingBookings = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vehicle.isEmpty) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceElevated,
                  border: Border.all(color: AppColors.surfaceCardBorder),
                ),
                child: const Icon(Icons.build_circle_outlined, color: AppColors.textMuted, size: 36),
              ),
              const SizedBox(height: 20),
              const Text(
                'No Vehicle Found',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add your car to request service quotes from verified garages and manage maintenance records.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whitePrimary,
                  foregroundColor: AppColors.textDark,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => widget.onAddVehicle?.call(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add Your First Car',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final filteredServices = _selectedCategory == 'All'
        ? widget.services
        : widget.services.where((s) => s.category == _selectedCategory).toList();

    final totalSpent = widget.services.fold<double>(0, (sum, item) => sum + item.costAmount);
    final activeBookings = _bookings
        .where((b) => b.status != 'completed' && b.status != 'cancelled' && b.status != 'rejected')
        .toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),

          // 1. TOP HEADER (Icon + Title + Request Service Button)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surfaceElevated,
                        border: Border.all(color: AppColors.whitePrimary, width: 1.5),
                      ),
                      child: const Icon(Icons.build_rounded, color: AppColors.whitePrimary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Service & Repairs',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.vehicle.name} • ${widget.vehicle.registrationNumber}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // "Request" Action Button (Pure White Monochromatic Luxury)
              InkWell(
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestServiceScreen(initialVehicle: widget.vehicle),
                    ),
                  );
                  _loadBookings();
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                      SizedBox(width: 3),
                      Text(
                        'Request',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 12.5,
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

          // 2B. ACTIVE SERVICE REQUESTS & QUOTES SECTION
          if (activeBookings.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active Service Requests',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    if (_isLoadingBookings) ...[
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.statusCyan),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      '${activeBookings.length} Active',
                      style: const TextStyle(
                        color: AppColors.statusCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...activeBookings.map((b) => _buildActiveBookingCard(context, b)),
          ],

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
                    'No Service Records Yet',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Request a service with a certified Drift garage, or record a past maintenance log.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.whitePrimary,
                          foregroundColor: AppColors.textDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestServiceScreen(initialVehicle: widget.vehicle),
                            ),
                          );
                          _loadBookings();
                        },
                        icon: const Icon(Icons.calendar_today_rounded, size: 14),
                        label: const Text('Request Service', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.surfaceCardBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        onPressed: () {
                          QuickModals.showLogServiceDialog(context: context, onSave: widget.onAddService);
                        },
                        icon: const Icon(Icons.edit_note_rounded, size: 15),
                        label: const Text('Manual Log', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      ),
                    ],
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

  Widget _buildActiveBookingCard(BuildContext context, Booking b) {
    final isQuoted = b.quoteStatus == 'sent' && b.activeEstimate != null;
    final isConfirmed = b.status == 'confirmed' || b.quoteStatus == 'approved';

    Color badgeColor;
    String badgeText;
    if (isQuoted) {
      badgeColor = AppColors.statusCyan;
      badgeText = 'Quote: ₹${b.activeEstimate!.total.toStringAsFixed(0)} • Review';
    } else if (isConfirmed) {
      badgeColor = AppColors.statusGreen;
      badgeText = 'Confirmed';
    } else if (b.status == 'checked_in') {
      badgeColor = const Color(0xFF60A5FA);
      badgeText = 'In Service';
    } else {
      badgeColor = AppColors.statusAmber;
      badgeText = 'Awaiting Quote';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isQuoted ? AppColors.statusCyan.withValues(alpha: 0.4) : AppColors.surfaceCardBorder,
          width: isQuoted ? 1.4 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () async {
            HapticFeedback.lightImpact();
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BookingDetailScreen(booking: b)),
            );
            _loadBookings();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          b.garageName ?? 'Drift Partner Garage',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (b.garageIsDemo) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: AppColors.statusAmber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.statusAmber, width: 0.8),
                            ),
                            child: const Text(
                              'DEMO',
                              style: TextStyle(
                                color: AppColors.statusAmber,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  b.serviceName ?? 'General Service',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Scheduled: ${b.preferredDate.day}/${b.preferredDate.month}/${b.preferredDate.year} at ${b.preferredTime}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      isQuoted ? 'Review Itemized Quote' : 'View Service Details',
                      style: TextStyle(
                        color: isQuoted ? AppColors.statusCyan : AppColors.whitePrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: isQuoted ? AppColors.statusCyan : AppColors.whitePrimary,
                      size: 11,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
