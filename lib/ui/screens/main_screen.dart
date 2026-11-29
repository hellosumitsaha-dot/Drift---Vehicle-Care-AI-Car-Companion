import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/gear_chat_model.dart';
import '../../core/models/vehicle_model.dart';
import '../../core/navigation/fade_route.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/fixed_bottom_nav_bar.dart';
import '../widgets/gear_chat_sheet.dart';
import '../widgets/quick_modals.dart';
import 'home/home_screen.dart';
import 'maintenance/maintenance_screen.dart';
import 'profile/profile_screen.dart';
import 'profile/user_profile_screen.dart';

/// Root container managing active vehicle state, strictly isolated per-vehicle
/// checkup reminders, repair session costs, manual renewals, and 4-tab navigation.
class MainScreen extends StatefulWidget {
  final Vehicle? initialVehicle;
  final Owner? initialOwner;
  final List<Vehicle>? allVehicles;
  final List<Reminder>? initialReminders;
  final List<ServiceRecord>? initialExpenses;

  const MainScreen({
    super.key,
    this.initialVehicle,
    this.initialOwner,
    this.allVehicles,
    this.initialReminders,
    this.initialExpenses,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<bool> _visitedTabs = [true, false, false, false];

  late Vehicle _vehicle;
  late Owner _owner;
  List<Vehicle> _vehicles = [];
  List<Reminder> _reminders = [];
  List<ServiceRecord> _expenses = [];

  @override
  void initState() {
    super.initState();
    _vehicle = widget.initialVehicle ??
        (widget.allVehicles != null && widget.allVehicles!.isNotEmpty
            ? widget.allVehicles!.first
            : Vehicle.empty());
    _owner = widget.initialOwner ?? Owner(fullName: '', email: '');
    _vehicles = widget.allVehicles != null && widget.allVehicles!.isNotEmpty
        ? List.from(widget.allVehicles!)
        : (_vehicle.isEmpty ? [] : [_vehicle]);
    _reminders = widget.initialReminders != null
        ? List<Reminder>.from(widget.initialReminders!)
        : [];
    _expenses = widget.initialExpenses != null
        ? List<ServiceRecord>.from(widget.initialExpenses!)
        : [];

    if (widget.initialReminders == null && widget.initialExpenses == null) {
      _loadInitialCloudData();
    }
  }

  Future<void> _loadInitialCloudData() async {
    try {
      // 1. Sync owner profile if missing or refresh latest from cloud
      final email = _owner.email.isNotEmpty
          ? _owner.email
          : await AuthService.instance.getCurrentEmail();
      if (email != null && email.isNotEmpty) {
        final saved = await AuthService.instance.getSavedUserData(email);
        if (saved.owner != null && mounted) {
          _owner = saved.owner!;
        }
        if (saved.allVehicles.isNotEmpty && mounted) {
          _vehicles = saved.allVehicles;
          _vehicle = saved.vehicle ?? _vehicles.first;
        }
      }

      // 2. Also ensure latest active vehicle dataset is fetched
      if (!_vehicle.isEmpty && _vehicle.id.isNotEmpty) {
        await _fetchDatasetForVehicle(_vehicle);
      } else if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('MainScreen _loadInitialCloudData notice: $e');
      if (mounted) setState(() {});
    }
  }

  /// Fetches reminders and expenses strictly for [targetVehicle].
  /// Clears existing dataset first and checks active vehicle ID after await
  /// so rapid vehicle switching never cross-contaminates data between cars.
  Future<void> _fetchDatasetForVehicle(Vehicle targetVehicle) async {
    if (targetVehicle.id.isEmpty) {
      if (mounted) {
        setState(() {
          _reminders = [];
          _expenses = [];
        });
      }
      return;
    }

    try {
      final results = await Future.wait([
        AuthService.instance.reminderRepo.fetchReminders(targetVehicle.id),
        AuthService.instance.serviceRepo.fetchServices(targetVehicle.id),
      ]);

      if (!mounted || _vehicle.id != targetVehicle.id) return;
      setState(() {
        _reminders = results[0] as List<Reminder>;
        _expenses = results[1] as List<ServiceRecord>;
      });
    } catch (e) {
      debugPrint('MainScreen _fetchDatasetForVehicle notice: $e');
    }
  }

  void _handleTabSelected(int index) {
    if (_currentIndex != index) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentIndex = index;
        _visitedTabs[index] = true;
      });
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.statusRedBadgeBg,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---- Vehicle Management ----

  void _openVehicleSelector() {
    QuickModals.showVehicleSelectorSheet(
      context: context,
      vehicles: _vehicles,
      activeVehicle: _vehicle,
      onSelectVehicle: _handleSwitchVehicle,
      onAddVehicle: _openAddVehicleModal,
    );
  }

  Future<void> _handleSwitchVehicle(Vehicle nextVehicle) async {
    if (nextVehicle.id == _vehicle.id) return;
    HapticFeedback.lightImpact();

    setState(() {
      _vehicle = nextVehicle;
      _reminders = [];
      _expenses = [];
    });

    await AuthService.instance.vehicleRepo.setActiveVehicleId(nextVehicle.id);
    await _fetchDatasetForVehicle(nextVehicle);
  }

  void _openAddVehicleModal() {
    QuickModals.showVehicleFormDialog(
      context: context,
      onSave: (newVeh) async {
        HapticFeedback.mediumImpact();
        try {
          final created =
              await AuthService.instance.vehicleRepo.createVehicle(newVeh);
          if (!mounted) return;
          setState(() {
            _vehicles = [..._vehicles, created];
            _vehicle = created;
            _reminders = [];
            _expenses = [];
          });
          await _fetchDatasetForVehicle(created);
          _showNotice('${created.name} added.');
        } catch (e) {
          debugPrint('Add vehicle error: $e');
          _showError('Could not save vehicle. Please check your connection.');
        }
      },
    );
  }

  void _openEditVehicleModal() {
    if (_vehicle.isEmpty) return;
    QuickModals.showVehicleFormDialog(
      context: context,
      initialVehicle: _vehicle,
      onSave: (edited) async {
        await _persistVehicleUpdate(edited, successMessage: 'Vehicle updated.');
      },
    );
  }

  Future<void> _persistVehicleUpdate(
    Vehicle updated, {
    String? successMessage,
  }) async {
    try {
      final saved =
          await AuthService.instance.vehicleRepo.updateVehicle(updated);
      if (!mounted) return;
      setState(() {
        _vehicle = saved;
        final idx = _vehicles.indexWhere((v) => v.id == saved.id);
        if (idx != -1) {
          final nextList = List<Vehicle>.from(_vehicles);
          nextList[idx] = saved;
          _vehicles = nextList;
        }
      });
      if (successMessage != null) _showNotice(successMessage);
    } catch (e) {
      debugPrint('Update vehicle error: $e');
      _showError('Could not update vehicle. Please try again.');
    }
  }

  Future<void> _handleArchiveActiveVehicle() async {
    if (_vehicle.isEmpty || _vehicle.id.isEmpty) return;
    final removedId = _vehicle.id;
    final removedName = _vehicle.name;
    try {
      await AuthService.instance.vehicleRepo.archiveVehicle(removedId);
      if (!mounted) return;
      final remaining = _vehicles.where((v) => v.id != removedId).toList();
      final nextActive =
          remaining.isNotEmpty ? remaining.first : Vehicle.empty();
      setState(() {
        _vehicles = remaining;
        _vehicle = nextActive;
        _reminders = [];
        _expenses = [];
      });
      if (!nextActive.isEmpty) {
        await AuthService.instance.vehicleRepo.setActiveVehicleId(nextActive.id);
        await _fetchDatasetForVehicle(nextActive);
      }
      _showNotice('$removedName removed.');
    } catch (e) {
      debugPrint('Archive vehicle error: $e');
      _showError('Failed to remove vehicle.');
    }
  }

  // ---- Manual Renewals (PUC, Insurance, DL) ----

  void _openEditPuc() {
    if (_vehicle.isEmpty) return;
    QuickModals.showRenewalEditorSheet(
      context: context,
      label: 'PUC',
      currentIsoDate: _vehicle.pucExpiryDate,
      onSaveIsoDate: (iso) {
        _persistVehicleUpdate(
          _vehicle.copyWith(pucExpiryDate: iso),
          successMessage: iso.isEmpty ? 'PUC renewal cleared.' : 'PUC updated.',
        );
      },
    );
  }

  void _openEditInsurance() {
    if (_vehicle.isEmpty) return;
    QuickModals.showRenewalEditorSheet(
      context: context,
      label: 'Insurance',
      currentIsoDate: _vehicle.insuranceExpiryDate,
      onSaveIsoDate: (iso) {
        _persistVehicleUpdate(
          _vehicle.copyWith(insuranceExpiryDate: iso),
          successMessage:
              iso.isEmpty ? 'Insurance renewal cleared.' : 'Insurance updated.',
        );
      },
    );
  }

  void _openEditDl() {
    QuickModals.showRenewalEditorSheet(
      context: context,
      label: 'Driving Licence',
      currentIsoDate: _owner.dlExpiryDate,
      onSaveIsoDate: (iso) async {
        try {
          final updatedOwner = await AuthService.instance.updateOwnerProfile(
            _owner.copyWith(dlExpiryDate: iso),
          );
          if (!mounted) return;
          setState(() => _owner = updatedOwner);
          _showNotice(iso.isEmpty
              ? 'Driving Licence renewal cleared.'
              : 'Driving Licence updated.');
        } catch (e) {
          debugPrint('Update DL error: $e');
          _showError('Could not save Driving Licence date.');
        }
      },
    );
  }

  void _openEditOwnerName() {
    QuickModals.showEditOwnerNameDialog(
      context: context,
      currentName: _owner.fullName,
      onSave: (name) async {
        try {
          final updatedOwner = await AuthService.instance.updateOwnerProfile(
            _owner.copyWith(fullName: name),
          );
          if (!mounted) return;
          setState(() => _owner = updatedOwner);
          _showNotice('Profile name updated.');
        } catch (e) {
          debugPrint('Update name error: $e');
          _showError('Could not update profile name.');
        }
      },
    );
  }

  // ---- Repair Checkups & Session Costs ----

  void _openAddReminder() {
    if (_vehicle.isEmpty || _vehicle.id.isEmpty) {
      _openAddVehicleModal();
      return;
    }
    QuickModals.showReminderEditorSheet(
      context: context,
      vehicleId: _vehicle.id,
      onSave: (reminder) async {
        try {
          final saved =
              await AuthService.instance.reminderRepo.addReminder(reminder);
          if (!mounted || _vehicle.id != saved.vehicleId) return;
          setState(() {
            _reminders = [..._reminders, saved]
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
          });
        } catch (e) {
          debugPrint('Add reminder error: $e');
          _showError('Could not save reminder.');
        }
      },
    );
  }

  void _openEditReminder(Reminder reminder) {
    QuickModals.showReminderEditorSheet(
      context: context,
      vehicleId: _vehicle.id,
      initialReminder: reminder,
      onSave: (edited) async {
        try {
          final saved =
              await AuthService.instance.reminderRepo.updateReminder(edited);
          if (!mounted) return;
          setState(() {
            _reminders = _reminders
                .map((r) => r.id == saved.id ? saved : r)
                .toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
          });
        } catch (e) {
          debugPrint('Update reminder error: $e');
          _showError('Could not update reminder.');
        }
      },
    );
  }

  Future<void> _handleDeleteReminder(Reminder reminder) async {
    try {
      await AuthService.instance.reminderRepo.deleteReminder(reminder.id);
      if (!mounted) return;
      setState(() {
        _reminders = _reminders.where((r) => r.id != reminder.id).toList();
      });
    } catch (e) {
      debugPrint('Delete reminder error: $e');
      _showError('Could not delete reminder.');
    }
  }

  void _openCompleteReminder(Reminder reminder) {
    QuickModals.showLogCostSheet(
      context: context,
      completedReminderTitle: reminder.title,
      onSubmit: (title, cost, isoDate, notes) async {
        final targetVehicleId = _vehicle.id;
        if (targetVehicleId.isEmpty) return;

        try {
          final expenseRecord = ServiceRecord(
            id: '',
            vehicleId: targetVehicleId,
            title: title,
            serviceDate: isoDate,
            costAmount: cost,
            category: 'Repair',
            notes: notes.isNotEmpty
                ? notes
                : (reminder.description ?? ''),
          );

          final savedExpense = await AuthService.instance.serviceRepo
              .addService(targetVehicleId, expenseRecord);
          await AuthService.instance.reminderRepo
              .toggleReminder(reminder.id, true);

          if (!mounted || _vehicle.id != targetVehicleId) return;
          setState(() {
            _expenses = [savedExpense, ..._expenses];
            _reminders = _reminders
                .map((r) =>
                    r.id == reminder.id ? r.copyWith(isCompleted: true) : r)
                .toList();
          });
          _showNotice('Completed and cost added to monthly report.');
        } catch (e) {
          debugPrint('Complete reminder error: $e');
          _showError('Failed to save completion and cost.');
        }
      },
    );
  }

  void _openLogStandaloneExpense() {
    if (_vehicle.isEmpty || _vehicle.id.isEmpty) {
      _openAddVehicleModal();
      return;
    }
    QuickModals.showLogCostSheet(
      context: context,
      onSubmit: (title, cost, isoDate, notes) async {
        final targetVehicleId = _vehicle.id;
        try {
          final record = ServiceRecord(
            id: '',
            vehicleId: targetVehicleId,
            title: title,
            serviceDate: isoDate,
            costAmount: cost,
            category: 'Repair',
            notes: notes,
          );
          final saved = await AuthService.instance.serviceRepo
              .addService(targetVehicleId, record);
          if (!mounted || _vehicle.id != targetVehicleId) return;
          setState(() {
            _expenses = [saved, ..._expenses];
          });
          _showNotice('Expense added to monthly report.');
        } catch (e) {
          debugPrint('Add expense error: $e');
          _showError('Could not save expense.');
        }
      },
    );
  }

  Future<void> _handleDeleteExpense(ServiceRecord record) async {
    try {
      await AuthService.instance.serviceRepo.deleteService(record.id);
      if (!mounted) return;
      setState(() {
        _expenses = _expenses.where((e) => e.id != record.id).toList();
      });
    } catch (e) {
      debugPrint('Delete expense error: $e');
      _showError('Could not delete expense.');
    }
  }

  void _openGearChat() {
    final resolvedUid =
        AuthService.instance.currentUser?.id ??
        (_owner.id != null && _owner.id!.isNotEmpty ? _owner.id : null) ??
        _owner.email;
    if (resolvedUid.trim().isEmpty) return;

    GearChatSheet.show(
      context: context,
      userId: resolvedUid,
      activeVehicleId: _vehicle.id.isNotEmpty ? _vehicle.id : null,
      onConfirmAction: _handleGearConfirmedAction,
    );
  }

  void _handleGearConfirmedAction(GearSuggestedAction action) {
    switch (action) {
      case GearSuggestedAction.addReminder:
        _openAddReminder();
      case GearSuggestedAction.logCost:
        _openLogStandaloneExpense();
      case GearSuggestedAction.editPuc:
        _openEditPuc();
      case GearSuggestedAction.editInsurance:
        _openEditInsurance();
      case GearSuggestedAction.editDl:
        _openEditDl();
      case GearSuggestedAction.openCheckups:
        _handleTabSelected(1);
      case GearSuggestedAction.openRenewals:
        _handleTabSelected(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.studioBackgroundGradient,
        ),
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: FadeTabStack(
                  index: _currentIndex,
                  children: [
                    // 0: Home Overview
                    HomeScreen(
                      vehicle: _vehicle,
                      owner: _owner,
                      vehicles: _vehicles,
                      reminders: _reminders,
                      expenses: _expenses,
                      onNavigateTab: _handleTabSelected,
                      onOpenVehicleSelector: _openVehicleSelector,
                      onAddVehicle: _openAddVehicleModal,
                      onAddReminder: _openAddReminder,
                      onCompleteReminder: _openCompleteReminder,
                      onLogExpense: _openLogStandaloneExpense,
                      onEditPuc: _openEditPuc,
                      onEditInsurance: _openEditInsurance,
                      onEditDl: _openEditDl,
                    ),

                    // 1: Checkups & Monthly Finance Report
                    _visitedTabs[1]
                        ? MaintenanceScreen(
                            vehicle: _vehicle,
                            reminders: _reminders,
                            expenses: _expenses,
                            onOpenVehicleSelector: _openVehicleSelector,
                            onAddVehicle: _openAddVehicleModal,
                            onAddReminder: _openAddReminder,
                            onEditReminder: _openEditReminder,
                            onDeleteReminder: _handleDeleteReminder,
                            onCompleteReminder: _openCompleteReminder,
                            onLogExpense: _openLogStandaloneExpense,
                            onDeleteExpense: _handleDeleteExpense,
                          )
                        : const SizedBox.shrink(),

                    // 2: Vehicle & Manual Renewals
                    _visitedTabs[2]
                        ? ProfileScreen(
                            vehicle: _vehicle,
                            owner: _owner,
                            onOpenVehicleSelector: _openVehicleSelector,
                            onAddVehicle: _openAddVehicleModal,
                            onEditVehicle: _openEditVehicleModal,
                            onArchiveVehicle: _handleArchiveActiveVehicle,
                            onEditPuc: _openEditPuc,
                            onEditInsurance: _openEditInsurance,
                            onEditDl: _openEditDl,
                          )
                        : const SizedBox.shrink(),

                    // 3: Account Profile & Garage
                    _visitedTabs[3]
                        ? UserProfileScreen(
                            owner: _owner,
                            activeVehicle: _vehicle,
                            vehicles: _vehicles,
                            onSwitchVehicle: _handleSwitchVehicle,
                            onAddVehicle: _openAddVehicleModal,
                            onEditOwnerName: _openEditOwnerName,
                            onEditDl: _openEditDl,
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Navigation Bar with Thin Divider & Centered Gear AI
            FixedBottomNavBar(
              selectedIndex: _currentIndex,
              onTabSelected: _handleTabSelected,
              onGearTap: _openGearChat,
            ),
          ],
        ),
      ),
    );
  }
}
