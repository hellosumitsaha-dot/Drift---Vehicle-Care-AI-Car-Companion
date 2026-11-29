import 'package:flutter/material.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/finance_report_helper.dart';

/// Tab 1: Customizable Upcoming Repair Checkups + Session Cost Tracking + Monthly Report.
/// All data shown belongs strictly to the currently selected [vehicle].
class MaintenanceScreen extends StatefulWidget {
  final Vehicle vehicle;
  final List<Reminder> reminders;
  final List<ServiceRecord> expenses;
  final VoidCallback onOpenVehicleSelector;
  final VoidCallback onAddVehicle;
  final VoidCallback onAddReminder;
  final ValueChanged<Reminder> onEditReminder;
  final ValueChanged<Reminder> onDeleteReminder;
  final ValueChanged<Reminder> onCompleteReminder;
  final VoidCallback onLogExpense;
  final ValueChanged<ServiceRecord> onDeleteExpense;

  const MaintenanceScreen({
    super.key,
    required this.vehicle,
    required this.reminders,
    required this.expenses,
    required this.onOpenVehicleSelector,
    required this.onAddVehicle,
    required this.onAddReminder,
    required this.onEditReminder,
    required this.onDeleteReminder,
    required this.onCompleteReminder,
    required this.onLogExpense,
    required this.onDeleteExpense,
  });

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  int _selectedSection = 0; // 0: Checkups, 1: Monthly Report
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + delta, 1);
    });
  }

  Color _countdownColor(int? daysLeft) {
    if (daysLeft == null) return AppColors.textMuted;
    if (daysLeft < 0) return AppColors.statusRed;
    if (daysLeft <= 15) return AppColors.statusAmber;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vehicle.isEmpty) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 64),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.event_note_outlined,
                  color: AppColors.textMuted, size: 36),
              const SizedBox(height: 16),
              const Text(
                'No Vehicle Selected',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add a vehicle to set custom repair checkups and view monthly spending reports.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whitePrimary,
                  foregroundColor: AppColors.textDark,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: widget.onAddVehicle,
                child: const Text(
                  'Add Vehicle',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final pendingReminders =
        widget.reminders.where((r) => !r.isCompleted).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // 1. HEADER + PRIMARY ADD ACTION
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: widget.onOpenVehicleSelector,
                  borderRadius: BorderRadius.circular(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Checkups & Costs',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.vehicle.registrationNumber
                                      .trim()
                                      .isNotEmpty
                                  ? '${widget.vehicle.name} · ${widget.vehicle.registrationNumber}'
                                  : widget.vehicle.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textMuted,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whitePrimary,
                  foregroundColor: AppColors.textDark,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _selectedSection == 0
                    ? widget.onAddReminder
                    : widget.onLogExpense,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(
                  _selectedSection == 0 ? 'Checkup' : 'Cost',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 2. CLEAN 2-SEGMENT TOGGLE (Upcoming Checkups | Monthly Report)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.surfaceCardBorder),
            ),
            child: Row(
              children: [
                _buildSegmentTab(
                  index: 0,
                  label: 'Upcoming (${pendingReminders.length})',
                ),
                _buildSegmentTab(
                  index: 1,
                  label: 'Monthly Report',
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeInOutCubic,
            switchOutCurve: Curves.easeInOutCubic,
            child: KeyedSubtree(
              key: ValueKey<int>(_selectedSection),
              child: _selectedSection == 0
                  ? _buildRemindersSection(pendingReminders)
                  : _buildMonthlyReportSection(),
            ),
          ),

          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildSegmentTab({required int index, required String label}) {
    final isSelected = _selectedSection == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedSection = index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.whitePrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.textDark : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRemindersSection(List<Reminder> pending) {
    if (pending.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.surfaceCardBorder),
        ),
        child: Column(
          children: [
            const Icon(Icons.check_circle_outline_rounded,
                color: AppColors.textMuted, size: 32),
            const SizedBox(height: 12),
            const Text(
              'No Upcoming Checkups',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add what needs repair or inspection and choose a target date.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.whitePrimary,
                foregroundColor: AppColors.textDark,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: widget.onAddReminder,
              child: const Text(
                'Add Checkup Reminder',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: pending.map((r) {
        final daysLeft = r.daysLeft;
        final dueDisplay = DateHelpers.formatDisplayDate(r.dueDate);
        final timeLeft = DateHelpers.formatTimeLeft(r.dueDate);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.surfaceCardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$dueDisplay · $timeLeft',
                          style: TextStyle(
                            color: _countdownColor(daysLeft),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit',
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: const Icon(Icons.edit_outlined,
                        color: AppColors.textMuted, size: 18),
                    onPressed: () => widget.onEditReminder(r),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.textMuted, size: 18),
                    onPressed: () => widget.onDeleteReminder(r),
                  ),
                ],
              ),
              if (r.description != null && r.description!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  r.description!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.whitePrimary,
                    side:
                        const BorderSide(color: AppColors.surfaceElevatedBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => widget.onCompleteReminder(r),
                  child: const Text(
                    'Mark Completed & Enter Cost',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMonthlyReportSection() {
    final monthRecords =
        FinanceReportHelper.recordsForMonth(widget.expenses, _selectedMonth);
    final monthTotal =
        FinanceReportHelper.totalForMonth(widget.expenses, _selectedMonth);
    final allTimeTotal = FinanceReportHelper.totalAllTime(widget.expenses);
    final buckets = FinanceReportHelper.lastSixMonths(
      widget.expenses,
      anchorMonth: _selectedMonth,
    );
    final maxBucket = buckets.fold<double>(
      0.0,
      (maxVal, b) => b.total > maxVal ? b.total : maxVal,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month Switcher
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => _shiftMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded,
                  color: AppColors.whitePrimary),
            ),
            Text(
              DateHelpers.formatMonthYear(_selectedMonth),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              onPressed: () => _shiftMonth(1),
              icon: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.whitePrimary),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Monthly Summary Card + Minimal 6-Month Bar Trend
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.surfaceCardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL SPENT',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateHelpers.formatCurrency(monthTotal),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${monthRecords.length} session${monthRecords.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'All-time: ${DateHelpers.formatCurrency(allTimeTotal)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Minimalist 6-month comparison bar chart
              SizedBox(
                height: 88,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: buckets.map((bucket) {
                    final isCurrent = bucket.month.year == _selectedMonth.year &&
                        bucket.month.month == _selectedMonth.month;
                    final ratio =
                        maxBucket > 0 ? (bucket.total / maxBucket) : 0.0;
                    final barHeight =
                        bucket.total > 0 ? (10.0 + ratio * 52.0) : 4.0;

                    return Expanded(
                      child: InkWell(
                        onTap: () =>
                            setState(() => _selectedMonth = bucket.month),
                        borderRadius: BorderRadius.circular(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 22,
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? AppColors.whitePrimary
                                    : (bucket.total > 0
                                        ? AppColors.surfaceElevatedBorder
                                        : AppColors.surfaceElevated),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              DateHelpers.formatShortMonth(bucket.month),
                              style: TextStyle(
                                color: isCurrent
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: isCurrent
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sessions (${monthRecords.length})',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: widget.onLogExpense,
              child: const Text(
                '+ Add Work Cost',
                style: TextStyle(
                  color: AppColors.whitePrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (monthRecords.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.surfaceCardBorder),
            ),
            child: const Text(
              'No completed repairs or work costs logged for this month.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          )
        else
          ...monthRecords.map((srv) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.surfaceCardBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          srv.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          DateHelpers.formatDisplayDate(srv.serviceDate),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        if (srv.notes.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            srv.notes,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateHelpers.formatCurrency(srv.costAmount),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => widget.onDeleteExpense(srv),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.textMuted,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
