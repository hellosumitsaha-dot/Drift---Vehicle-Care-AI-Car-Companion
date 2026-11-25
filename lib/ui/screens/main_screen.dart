import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/vehicle_model.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/frosted_capsule.dart';
import '../widgets/quick_modals.dart';
import 'home/home_screen.dart';
import 'maintenance/maintenance_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  final Vehicle? initialVehicle;
  final Owner? initialOwner;
  final List<Vehicle>? allVehicles;

  const MainScreen({
    super.key,
    this.initialVehicle,
    this.initialOwner,
    this.allVehicles,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late Vehicle _vehicle;
  late Owner _owner;
  List<Vehicle> _vehicles = [];
  List<ServiceRecord> _services = [];
  List<FuelRecord> _fuelRecords = [];

  @override
  void initState() {
    super.initState();
    _vehicle = widget.initialVehicle ??
        (widget.allVehicles != null && widget.allVehicles!.isNotEmpty
            ? widget.allVehicles!.first
            : Vehicle.empty());
    _owner = widget.initialOwner ??
        Owner(fullName: 'Car Owner', email: '', phone: '', address: '');
    _vehicles = widget.allVehicles != null && widget.allVehicles!.isNotEmpty
        ? List.from(widget.allVehicles!)
        : (_vehicle.isEmpty ? [] : [_vehicle]);
    _services = [];
    _fuelRecords = [];

    _loadDataFromCloud();
  }

  Future<void> _loadDataFromCloud() async {
    try {
      // 1. Fetch real vehicles if user has an account
      final fetchedVehicles = await AuthService.instance.vehicleRepo.fetchVehicles();
      if (fetchedVehicles.isNotEmpty) {
        _vehicles = fetchedVehicles;
        final activeId = await AuthService.instance.vehicleRepo.getActiveVehicleId();
        _vehicle = _vehicles.firstWhere(
          (v) => v.id == activeId,
          orElse: () => _vehicles.first,
        );
      }

      // 2. Fetch service records for active vehicle
      final services = await AuthService.instance.serviceRepo.fetchServices(_vehicle.id);
      if (services.isNotEmpty) {
        _services = services;
      }

      // 3. Fetch fuel records for active vehicle
      final fuel = await AuthService.instance.fuelRepo.fetchFuelRecords(_vehicle.id);
      if (fuel.isNotEmpty) {
        _fuelRecords = fuel;
      }
    } catch (e) {
      debugPrint('MainScreen _loadDataFromCloud notice: $e');
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _handleTabSelected(int index) {
    if (_currentIndex != index) {
      HapticFeedback.lightImpact();
      setState(() {
        _currentIndex = index;
      });
    }
  }

  Future<void> _handleAddService(ServiceRecord record) async {
    HapticFeedback.mediumImpact();
    setState(() {
      _services.insert(0, record);
    });

    try {
      final saved = await AuthService.instance.serviceRepo.addService(_vehicle.id, record);
      if (mounted) {
        setState(() {
          final idx = _services.indexOf(record);
          if (idx != -1) _services[idx] = saved;
        });
      }
    } catch (e) {
      debugPrint('Supabase save service notice: $e');
    }
  }

  Future<void> _handleAddFuel(FuelRecord record) async {
    HapticFeedback.mediumImpact();
    final updatedVehicle = _vehicle.copyWith(currentOdometer: record.odometerKm, totalKm: record.odometerKm);
    setState(() {
      _fuelRecords.insert(0, record);
      _vehicle = updatedVehicle;
    });

    try {
      final saved = await AuthService.instance.fuelRepo.addFuelRecord(_vehicle.id, record);
      await AuthService.instance.vehicleRepo.updateVehicle(updatedVehicle);
      if (mounted) {
        setState(() {
          final idx = _fuelRecords.indexOf(record);
          if (idx != -1) _fuelRecords[idx] = saved;
        });
      }
    } catch (e) {
      debugPrint('Supabase save fuel notice: $e');
    }
  }

  Future<void> _handleUpdateOdometer(double newKm) async {
    HapticFeedback.mediumImpact();
    final updatedVehicle = _vehicle.copyWith(currentOdometer: newKm, totalKm: newKm);
    setState(() {
      _vehicle = updatedVehicle;
      final idx = _vehicles.indexWhere((v) => v.id == updatedVehicle.id);
      if (idx != -1) _vehicles[idx] = updatedVehicle;
    });

    try {
      await AuthService.instance.vehicleRepo.updateVehicle(updatedVehicle);
    } catch (e) {
      debugPrint('Supabase update odometer notice: $e');
    }
  }

  Future<void> _handleSwitchVehicle(Vehicle newVehicle) async {
    HapticFeedback.lightImpact();
    setState(() {
      _vehicle = newVehicle;
    });
    await AuthService.instance.vehicleRepo.setActiveVehicleId(newVehicle.id);

    // Refresh records for newly selected vehicle
    try {
      if (newVehicle.id.isNotEmpty) {
        final srvs = await AuthService.instance.serviceRepo.fetchServices(newVehicle.id);
        final fuel = await AuthService.instance.fuelRepo.fetchFuelRecords(newVehicle.id);
        if (mounted) {
          setState(() {
            _services = srvs;
            _fuelRecords = fuel;
          });
        }
      }
    } catch (e) {
      debugPrint('Switch vehicle data notice: $e');
    }
  }

  void _handleAddVehiclePrompt() {
    QuickModals.showAddVehicleDialog(
      context: context,
      onAdd: (newVeh) async {
        HapticFeedback.heavyImpact();
        try {
          final created = await AuthService.instance.vehicleRepo.createVehicle(newVeh);
          setState(() {
            _vehicles.add(created);
            _vehicle = created;
            _services = [];
            _fuelRecords = [];
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${created.name} added to your garage!'),
              backgroundColor: AppColors.statusGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } catch (e) {
          debugPrint('Add vehicle notice: $e');
          // Offline fallback
          setState(() {
            _vehicles.add(newVeh);
            _vehicle = newVeh;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: Container(
        // BMW Studio Charcoal-to-Graphite Background Gradient
        decoration: const BoxDecoration(
          gradient: AppColors.studioBackgroundGradient,
        ),
        child: Stack(
          children: [
            // 1. PRIMARY SCREEN CONTENT
            SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  // 0: Home (Overview)
                  HomeScreen(
                    vehicle: _vehicle,
                    owner: _owner,
                    services: _services,
                    fuelRecords: _fuelRecords,
                    vehicles: _vehicles,
                    onNavigateTab: _handleTabSelected,
                    onAddService: _handleAddService,
                    onAddFuel: _handleAddFuel,
                    onSwitchVehicle: _handleSwitchVehicle,
                    onAddVehicle: _handleAddVehiclePrompt,
                  ),

                  // 1: Maintenance (Service & Repairs)
                  MaintenanceScreen(
                    vehicle: _vehicle,
                    services: _services,
                    onAddService: _handleAddService,
                    onAddVehicle: _handleAddVehiclePrompt,
                  ),

                  // 2: My Vehicle (Details & Documents)
                  ProfileScreen(
                    vehicle: _vehicle,
                    owner: _owner,
                    fuelRecords: _fuelRecords,
                    onUpdateOdometer: _handleUpdateOdometer,
                    onAddVehicle: _handleAddVehiclePrompt,
                  ),
                ],
              ),
            ),

            // 2. SUBTLE VIGNETTE BEHIND THE CAPSULE (Fixed Position)
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: BottomVignetteOverlay(),
            ),

            // 3. FROSTED GLASS CAPSULE FLOATING BOTTOM NAVIGATION (Fixed Position)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 16,
              left: 0,
              right: 0,
              child: Center(
                child: FrostedBottomNavBar(
                  selectedIndex: _currentIndex,
                  onTabSelected: _handleTabSelected,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
