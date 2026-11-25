import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/vehicle_model.dart';
import '../../data/mock_data.dart';
import '../widgets/frosted_capsule.dart';
import 'home/home_screen.dart';
import 'maintenance/maintenance_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  final Vehicle? initialVehicle;
  final Owner? initialOwner;

  const MainScreen({
    super.key,
    this.initialVehicle,
    this.initialOwner,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late Vehicle _vehicle;
  late Owner _owner;
  late List<ServiceRecord> _services;
  late List<FuelRecord> _fuelRecords;

  @override
  void initState() {
    super.initState();
    _vehicle = widget.initialVehicle ?? MockData.initialVehicle;
    _owner = widget.initialOwner ?? MockData.initialOwner;
    _services = List.from(MockData.initialServices);
    _fuelRecords = List.from(MockData.initialFuel);
  }

  void _handleTabSelected(int index) {
    if (_currentIndex != index) {
      HapticFeedback.lightImpact();
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _handleAddService(ServiceRecord record) {
    HapticFeedback.mediumImpact();
    setState(() {
      _services.insert(0, record);
    });
  }

  void _handleAddFuel(FuelRecord record) {
    HapticFeedback.mediumImpact();
    setState(() {
      _fuelRecords.insert(0, record);
      _vehicle = _vehicle.copyWith(currentOdometer: record.odometerKm);
    });
  }

  void _handleUpdateOdometer(double newKm) {
    HapticFeedback.mediumImpact();
    setState(() {
      _vehicle = _vehicle.copyWith(currentOdometer: newKm);
    });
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
                    onNavigateTab: _handleTabSelected,
                    onAddService: _handleAddService,
                    onAddFuel: _handleAddFuel,
                  ),

                  // 1: Maintenance (Service & Repairs)
                  MaintenanceScreen(
                    vehicle: _vehicle,
                    services: _services,
                    onAddService: _handleAddService,
                  ),

                  // 2: My Vehicle (Details & Documents)
                  ProfileScreen(
                    vehicle: _vehicle,
                    owner: _owner,
                    fuelRecords: _fuelRecords,
                    onUpdateOdometer: _handleUpdateOdometer,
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
