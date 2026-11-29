import 'package:flutter/material.dart';
import '../../core/models/vehicle_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';

/// Minimalist bottom sheets for vehicle switching, adding cars, customizable
/// repair checkups, session cost capture, and manual renewal dates.
/// Contains zero dummy prefilled values.
class QuickModals {
  QuickModals._();

  static Widget _sheetShell({
    required BuildContext context,
    required Widget child,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom +
            20,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevatedBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  static Future<DateTime?> _pickDate(
    BuildContext context, {
    required DateTime initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(2015),
      lastDate: lastDate ?? DateTime(2045),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.whitePrimary,
              onPrimary: AppColors.textDark,
              surface: AppColors.surfaceCard,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  /// Vehicle selector sheet allowing quick switching between registered vehicles
  /// or adding another vehicle.
  static void showVehicleSelectorSheet({
    required BuildContext context,
    required List<Vehicle> vehicles,
    required Vehicle activeVehicle,
    required ValueChanged<Vehicle> onSelectVehicle,
    required VoidCallback onAddVehicle,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _sheetShell(
        context: ctx,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Vehicles',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded,
                      color: AppColors.textMuted, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (vehicles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No vehicles added yet.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              )
            else
              ...vehicles.map((v) {
                final isSelected = v.id == activeVehicle.id;
                final subtitle = v.registrationNumber.trim().isNotEmpty
                    ? '${v.registrationNumber} · ${v.fuelType}'
                    : v.fuelType;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.surfaceElevated
                        : AppColors.canvasDark.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.whitePrimary
                          : AppColors.surfaceCardBorder,
                      width: isSelected ? 1.2 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    title: Text(
                      v.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                    subtitle: Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.whitePrimary, size: 20)
                        : null,
                    onTap: () {
                      onSelectVehicle(v);
                      Navigator.pop(ctx);
                    },
                  ),
                );
              }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.whitePrimary,
                  side: const BorderSide(color: AppColors.surfaceElevatedBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  onAddVehicle();
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add Vehicle',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Minimal sheet to add or edit a vehicle (no dummy defaults, no odometer).
  static void showVehicleFormDialog({
    required BuildContext context,
    Vehicle? initialVehicle,
    required ValueChanged<Vehicle> onSave,
  }) {
    final isEditing = initialVehicle != null;
    final nameController =
        TextEditingController(text: initialVehicle?.name ?? '');
    final regController =
        TextEditingController(text: initialVehicle?.registrationNumber ?? '');
    String selectedFuel = initialVehicle?.fuelType ?? 'Petrol';
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => _sheetShell(
          context: ctx,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Vehicle' : 'Add Vehicle',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textMuted, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _minimalField(
                label: 'Car Name & Model',
                hint: 'e.g. Honda City, Tata Nexon',
                controller: nameController,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              _minimalField(
                label: 'Registration Number (Optional)',
                hint: 'e.g. MH01AB1234',
                controller: regController,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 14),
              const Text(
                'Fuel Type',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['Petrol', 'Diesel', 'Electric', 'Hybrid'].map((f) {
                  final selected = selectedFuel == f;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () => setModalState(() => selectedFuel = f),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.whitePrimary
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? AppColors.whitePrimary
                                  : AppColors.surfaceElevatedBorder,
                            ),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              color: selected
                                  ? AppColors.textDark
                                  : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (errorMsg != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorMsg!,
                  style: const TextStyle(color: AppColors.statusRed, fontSize: 12),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whitePrimary,
                    foregroundColor: AppColors.textDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    final carName = nameController.text.trim();
                    if (carName.isEmpty) {
                      setModalState(
                          () => errorMsg = 'Please enter your car name.');
                      return;
                    }
                    final reg = regController.text.trim().toUpperCase();
                    final base = initialVehicle ?? Vehicle.empty();
                    final saved = base.copyWith(
                      name: carName,
                      make: carName.split(' ').first,
                      model: carName,
                      registrationNumber: reg,
                      fuelType: selectedFuel,
                    );
                    onSave(saved);
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    isEditing ? 'Save Changes' : 'Add Vehicle',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sheet to create or edit a customizable car repair / checkup reminder.
  static void showReminderEditorSheet({
    required BuildContext context,
    required String vehicleId,
    Reminder? initialReminder,
    required ValueChanged<Reminder> onSave,
  }) {
    final isEditing = initialReminder != null;
    final titleController =
        TextEditingController(text: initialReminder?.title ?? '');
    final notesController =
        TextEditingController(text: initialReminder?.description ?? '');
    DateTime selectedDate =
        DateHelpers.parseIsoDate(initialReminder?.dueDate) ??
            DateTime.now().add(const Duration(days: 7));
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final iso = DateHelpers.toIsoDate(selectedDate);
          final countdown = DateHelpers.formatTimeLeft(iso);

          return _sheetShell(
            context: ctx,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Checkup Reminder' : 'Add Repair Checkup',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.textMuted, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _minimalField(
                  label: 'What needs repair or checkup?',
                  hint: 'e.g. Engine oil check, Brake pads, AC service',
                  controller: titleController,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Upcoming Date',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final picked = await _pickDate(
                      ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      setModalState(() => selectedDate = picked);
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: AppColors.surfaceElevatedBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateHelpers.formatDisplayDate(iso),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              countdown,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.calendar_today_outlined,
                                color: AppColors.textSecondary, size: 16),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [
                    ('7d', 7),
                    ('1m', 30),
                    ('3m', 90),
                    ('6m', 180),
                  ].map((chip) {
                    return ActionChip(
                      label: Text('+${chip.$1}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11.5)),
                      backgroundColor: AppColors.surfaceElevated,
                      side: const BorderSide(
                          color: AppColors.surfaceElevatedBorder),
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        setModalState(() {
                          selectedDate =
                              DateTime.now().add(Duration(days: chip.$2));
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                _minimalField(
                  label: 'Notes (Optional)',
                  hint: 'e.g. Check front left wheel noise',
                  controller: notesController,
                  textCapitalization: TextCapitalization.sentences,
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                        color: AppColors.statusRed, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whitePrimary,
                      foregroundColor: AppColors.textDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      final title = titleController.text.trim();
                      if (title.isEmpty) {
                        setModalState(() => errorMsg =
                            'Please write what needs to be checked or repaired.');
                        return;
                      }
                      final desc = notesController.text.trim();
                      final reminder = (initialReminder ??
                              Reminder(
                                id: '',
                                vehicleId: vehicleId,
                                title: title,
                                dueDate: iso,
                              ))
                          .copyWith(
                        vehicleId: vehicleId,
                        title: title,
                        description: desc.isEmpty ? null : desc,
                        dueDate: iso,
                        category: 'Repair',
                      );
                      onSave(reminder);
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      isEditing ? 'Update Reminder' : 'Save Checkup Reminder',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Prompt shown when completing a checkup reminder OR adding standalone repair/work cost.
  /// Records the session cost into the vehicle's monthly finance tracker.
  static void showLogCostSheet({
    required BuildContext context,
    String? completedReminderTitle,
    required void Function(String title, double cost, String isoDate, String notes)
        onSubmit,
  }) {
    final isCompletingTask = completedReminderTitle != null;
    final titleController =
        TextEditingController(text: completedReminderTitle ?? '');
    final costController = TextEditingController();
    final notesController = TextEditingController();
    DateTime sessionDate = DateTime.now();
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final iso = DateHelpers.toIsoDate(sessionDate);

          return _sheetShell(
            context: ctx,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isCompletingTask
                          ? 'Complete Checkup Session'
                          : 'Log Vehicle Expense',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.textMuted, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isCompletingTask
                      ? 'Enter the total cost for "$completedReminderTitle" to include it in your monthly finance report.'
                      : 'Record the cost for any repair or work done on this vehicle.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                if (!isCompletingTask) ...[
                  _minimalField(
                    label: 'Work / Repair Description',
                    hint: 'e.g. Wheel balancing, Wiper replacement',
                    controller: titleController,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 12),
                ],
                _minimalField(
                  label: 'Session Cost (₹)',
                  hint: '0 if free / warranty',
                  controller: costController,
                  autofocus: isCompletingTask,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Date',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final picked = await _pickDate(
                      ctx,
                      initialDate: sessionDate,
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      setModalState(() => sessionDate = picked);
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: AppColors.surfaceElevatedBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateHelpers.formatDisplayDate(iso),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(Icons.calendar_today_outlined,
                            color: AppColors.textSecondary, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _minimalField(
                  label: 'Notes (Optional)',
                  hint: 'e.g. Garage name or parts replaced',
                  controller: notesController,
                  textCapitalization: TextCapitalization.sentences,
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                        color: AppColors.statusRed, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whitePrimary,
                      foregroundColor: AppColors.textDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      final workTitle = titleController.text.trim();
                      if (workTitle.isEmpty) {
                        setModalState(() =>
                            errorMsg = 'Please enter what work was done.');
                        return;
                      }
                      final rawCost = costController.text.trim();
                      final parsedCost =
                          rawCost.isEmpty ? 0.0 : double.tryParse(rawCost);
                      if (parsedCost == null || parsedCost < 0) {
                        setModalState(
                            () => errorMsg = 'Please enter a valid cost amount.');
                        return;
                      }
                      onSubmit(
                        workTitle,
                        parsedCost,
                        iso,
                        notesController.text.trim(),
                      );
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      isCompletingTask
                          ? 'Mark Completed & Save Cost'
                          : 'Save Expense',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Manual Renewal Editor for PUC, Insurance, and Driving Licence (DL).
  /// Lets the user enter remaining Days / Months / Years OR pick the exact date.
  static void showRenewalEditorSheet({
    required BuildContext context,
    required String label,
    required String currentIsoDate,
    required ValueChanged<String> onSaveIsoDate,
  }) {
    final existingDate = DateHelpers.parseIsoDate(currentIsoDate);
    DateTime? targetDate = existingDate;
    final countController = TextEditingController();
    String unit = 'Days'; // 'Days', 'Months', 'Years'

    if (existingDate != null) {
      final days = DateHelpers.daysLeftUntil(currentIsoDate) ?? 0;
      if (days >= 0) {
        countController.text = days.toString();
      }
    }

    void recalculateFromCount(StateSetter setModalState) {
      final n = int.tryParse(countController.text.trim());
      if (n == null || n < 0) return;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      setModalState(() {
        if (unit == 'Days') {
          targetDate = today.add(Duration(days: n));
        } else if (unit == 'Months') {
          targetDate = _addMonthsClamped(today, n);
        } else {
          targetDate = _addMonthsClamped(today, n * 12);
        }
      });
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isoPreview =
              targetDate != null ? DateHelpers.toIsoDate(targetDate!) : '';
          final previewLabel = isoPreview.isNotEmpty
              ? '${DateHelpers.formatDisplayDate(isoPreview)} · ${DateHelpers.formatTimeLeft(isoPreview)}'
              : 'Not set';

          return _sheetShell(
            context: ctx,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$label Renewal',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.textMuted, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Enter how much time is left or choose the expiry date.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Time Left',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.surfaceElevatedBorder),
                        ),
                        alignment: Alignment.center,
                        child: TextField(
                          controller: countController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: AppColors.whitePrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          cursorColor: AppColors.whitePrimary,
                          onChanged: (_) => recalculateFromCount(setModalState),
                          decoration: const InputDecoration(
                            hintText: 'e.g. 45',
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: ['Days', 'Months', 'Years'].map((u) {
                          final active = unit == u;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              child: InkWell(
                                onTap: () {
                                  unit = u;
                                  recalculateFromCount(setModalState);
                                  setModalState(() {});
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.whitePrimary
                                        : AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.whitePrimary
                                          : AppColors.surfaceElevatedBorder,
                                    ),
                                  ),
                                  child: Text(
                                    u,
                                    style: TextStyle(
                                      color: active
                                          ? AppColors.textDark
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: [
                    ('1m', 30, 'Days'),
                    ('3m', 90, 'Days'),
                    ('6m', 6, 'Months'),
                    ('1y', 1, 'Years'),
                  ].map((preset) {
                    return ActionChip(
                      label: Text(preset.$1,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11.5)),
                      backgroundColor: AppColors.surfaceElevated,
                      side: const BorderSide(
                          color: AppColors.surfaceElevatedBorder),
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        unit = preset.$3;
                        countController.text = preset.$2.toString();
                        recalculateFromCount(setModalState);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () async {
                    final picked = await _pickDate(
                      ctx,
                      initialDate: targetDate ?? DateTime.now(),
                    );
                    if (picked != null) {
                      setModalState(() {
                        targetDate = picked;
                        final daysLeft = DateHelpers.daysLeftUntil(
                            DateHelpers.toIsoDate(picked));
                        unit = 'Days';
                        countController.text =
                            daysLeft != null && daysLeft >= 0
                                ? daysLeft.toString()
                                : '';
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: AppColors.surfaceElevatedBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Renewal Date',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              previewLabel,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const Icon(Icons.calendar_today_outlined,
                            color: AppColors.textSecondary, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (targetDate != null) ...[
                      TextButton(
                        onPressed: () {
                          onSaveIsoDate('');
                          Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Clear',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.whitePrimary,
                            foregroundColor: AppColors.textDark,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            onSaveIsoDate(isoPreview);
                            Navigator.pop(ctx);
                          },
                          child: const Text(
                            'Save',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14.5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Minimal owner name editor dialog.
  static void showEditOwnerNameDialog({
    required BuildContext context,
    required String currentName,
    required ValueChanged<String> onSave,
  }) {
    final controller = TextEditingController(text: currentName);
    String? errorMsg;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Edit Name',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) {
                  if (errorMsg != null) setDialogState(() => errorMsg = null);
                },
                style:
                    const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                cursorColor: AppColors.whitePrimary,
                decoration: const InputDecoration(
                  hintText: 'Your full name',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                ),
              ),
              if (errorMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorMsg!,
                  style: const TextStyle(
                    color: AppColors.statusRed,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.whitePrimary,
                foregroundColor: AppColors.textDark,
              ),
              onPressed: () {
                final next = controller.text.trim();
                if (next.isEmpty) {
                  setDialogState(() => errorMsg = 'Please enter your name.');
                  return;
                }
                onSave(next);
                Navigator.pop(ctx);
              },
              child: const Text('Save',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  static DateTime _addMonthsClamped(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = date.day > maxDay ? maxDay : date.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  static Widget _minimalField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool autofocus = false,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.surfaceElevatedBorder),
          ),
          alignment: Alignment.center,
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
            ),
            cursorColor: AppColors.whitePrimary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(color: AppColors.textMuted, fontSize: 13),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
