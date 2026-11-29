import 'package:flutter/material.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/finance_report_helper.dart';
import '../../widgets/home_banner_carousel.dart';

/// Minimal Home screen showing:
/// - Selected vehicle switcher (clean, zero dummy imagery)
/// - Upcoming customizable repair checkups (with direct Complete -> Cost flow)
/// - Current month's repair spending summary
/// - Manual renewal countdowns (PUC, Insurance, Driving Licence)
class HomeScreen extends StatelessWidget {
  final Vehicle vehicle;
  final Owner owner;
  final List<Vehicle> vehicles;
  final List<Reminder> reminders;
  final List<ServiceRecord> expenses;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenVehicleSelector;
  final VoidCallback onAddVehicle;
  final VoidCallback onAddReminder;
  final ValueChanged<Reminder> onCompleteReminder;
  final VoidCallback onLogExpense;
  final VoidCallback onEditPuc;
  final VoidCallback onEditInsurance;
  final VoidCallback onEditDl;

  const HomeScreen({
    super.key,
    required this.vehicle,
    required this.owner,
    required this.vehicles,
    required this.reminders,
    required this.expenses,
    required this.onNavigateTab,
    required this.onOpenVehicleSelector,
    required this.onAddVehicle,
    required this.onAddReminder,
    required this.onCompleteReminder,
    required this.onLogExpense,
    required this.onEditPuc,
    required this.onEditInsurance,
    required this.onEditDl,
  });

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Driver';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  Color _countdownColor(int? daysLeft) {
    if (daysLeft == null) return AppColors.textMuted;
    if (daysLeft < 0) return AppColors.statusRed;
    if (daysLeft <= 15) return AppColors.statusAmber;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _firstName(owner.fullName);
    final pendingReminders = reminders.where((r) => !r.isCompleted).toList();
    final now = DateTime.now();
    final monthExpenses = FinanceReportHelper.recordsForMonth(expenses, now);
    final monthTotal = FinanceReportHelper.totalForMonth(expenses, now);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // 1. MINIMAL TOP BAR (Greeting + Vehicle Switcher)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Hi, $firstName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: vehicles.isEmpty ? onAddVehicle : onOpenVehicleSelector,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppColors.surfaceElevatedBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Text(
                          vehicle.isEmpty ? 'Add Car' : vehicle.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        vehicle.isEmpty
                            ? Icons.add_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textSecondary,
                        size: 17,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 2. CONTAINED TOP IMAGE CAROUSEL
          const HomeBannerCarousel(),

          const SizedBox(height: 16),

          if (vehicle.isEmpty) ...[
            _buildEmptyVehicleCard(),
          ] else ...[
            // 2. ACTIVE VEHICLE STRIP
            InkWell(
              onTap: onOpenVehicleSelector,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.surfaceCardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vehicle.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            vehicle.registrationNumber.trim().isNotEmpty
                                ? '${vehicle.registrationNumber} · ${vehicle.fuelType}'
                                : vehicle.fuelType,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      'Switch',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.unfold_more_rounded,
                      color: AppColors.textMuted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 3. UPCOMING REPAIR CHECKUPS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Checkups',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: onAddReminder,
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '+ Add',
                    style: TextStyle(
                      color: AppColors.whitePrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.surfaceCardBorder),
              ),
              child: pendingReminders.isEmpty
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'No upcoming repair checkups scheduled.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onAddReminder,
                          child: const Text(
                            'Schedule',
                            style: TextStyle(
                              color: AppColors.whitePrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        ...pendingReminders.take(3).toList().asMap().entries.map(
                          (entry) {
                            final idx = entry.key;
                            final r = entry.value;
                            final daysLeft = r.daysLeft;
                            return Column(
                              children: [
                                if (idx > 0)
                                  const Divider(
                                    color: AppColors.surfaceCardBorder,
                                    height: 20,
                                  ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.title,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${DateHelpers.formatDisplayDate(r.dueDate)} · ${DateHelpers.formatTimeLeft(r.dueDate)}',
                                            style: TextStyle(
                                              color: _countdownColor(daysLeft),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.whitePrimary,
                                        side: const BorderSide(
                                            color:
                                                AppColors.surfaceElevatedBorder),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () => onCompleteReminder(r),
                                      child: const Text(
                                        'Complete',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                        if (pendingReminders.length > 3) ...[
                          const Divider(
                            color: AppColors.surfaceCardBorder,
                            height: 20,
                          ),
                          InkWell(
                            onTap: () => onNavigateTab(1),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'View all ${pendingReminders.length} checkups',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColors.textMuted,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
            ),

            const SizedBox(height: 24),

            // 4. MONTHLY FINANCE SUMMARY
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Monthly Spend',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: onLogExpense,
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '+ Log Cost',
                    style: TextStyle(
                      color: AppColors.whitePrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            InkWell(
              onTap: () => onNavigateTab(1),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.surfaceCardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateHelpers.formatMonthYear(now),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DateHelpers.formatCurrency(monthTotal),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${monthExpenses.length} repair session${monthExpenses.length == 1 ? '' : 's'} this month',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Row(
                      children: [
                        Text(
                          'Report',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.textMuted,
                          size: 12,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 5. MANUAL RENEWALS (PUC, INSURANCE, DL)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Renewals',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigateTab(2),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Manage',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.surfaceCardBorder),
              ),
              child: Column(
                children: [
                  _buildRenewalRow(
                    label: 'PUC',
                    isoDate: vehicle.pucExpiryDate,
                    onTap: onEditPuc,
                  ),
                  const Divider(color: AppColors.surfaceCardBorder, height: 1),
                  _buildRenewalRow(
                    label: 'Insurance',
                    isoDate: vehicle.insuranceExpiryDate,
                    onTap: onEditInsurance,
                  ),
                  const Divider(color: AppColors.surfaceCardBorder, height: 1),
                  _buildRenewalRow(
                    label: 'Driving Licence (DL)',
                    isoDate: owner.dlExpiryDate,
                    onTap: onEditDl,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildRenewalRow({
    required String label,
    required String isoDate,
    required VoidCallback onTap,
  }) {
    final daysLeft = DateHelpers.daysLeftUntil(isoDate);
    final timeLeft = DateHelpers.formatTimeLeft(isoDate);
    final dateText = DateHelpers.formatDisplayDate(isoDate);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      timeLeft,
                      style: TextStyle(
                        color: _countdownColor(daysLeft),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (daysLeft != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        dateText,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyVehicleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceCardBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.directions_car_outlined,
            color: AppColors.textMuted,
            size: 34,
          ),
          const SizedBox(height: 14),
          const Text(
            'No Vehicles Added',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add a vehicle to schedule repair checkups, track session costs, and manage renewals.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whitePrimary,
              foregroundColor: AppColors.textDark,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onAddVehicle,
            child: const Text(
              'Add Vehicle',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
