import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../main_screen.dart';

/// Screen 3: Collects essential basic details (Owner Name, Car Name, RC, Odometer, Fuel Type)
/// before entering the main app and displaying all screens.
class OnboardingDetailsScreen extends StatefulWidget {
  final String initialEmail;
  final String? initialName;

  const OnboardingDetailsScreen({
    super.key,
    required this.initialEmail,
    this.initialName,
  });

  @override
  State<OnboardingDetailsScreen> createState() => _OnboardingDetailsScreenState();
}

class _OnboardingDetailsScreenState extends State<OnboardingDetailsScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _nameController;
  late final TextEditingController _vehicleNameController;
  late final TextEditingController _regController;
  late final TextEditingController _odoController;
  String _selectedFuelType = 'Petrol';
  bool _isSubmitting = false;

  final List<String> _fuelTypes = ['Petrol', 'Diesel', 'Electric', 'Hybrid'];

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _vehicleNameController = TextEditingController();
    _regController = TextEditingController();
    _odoController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _vehicleNameController.dispose();
    _regController.dispose();
    _odoController.dispose();
    super.dispose();
  }

  Future<void> _completeSetupAndEnter() async {
    if (_isSubmitting) return;

    final ownerName = _nameController.text.trim();
    final vehicleName = _vehicleNameController.text.trim();
    final regNum = _regController.text.trim();
    final odoKm = double.tryParse(_odoController.text.trim()) ?? 18420.0;

    if (ownerName.isEmpty || vehicleName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide your name and vehicle model.'),
          backgroundColor: AppColors.statusRedBadgeBg,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() => _isSubmitting = true);

    // Build the initialized models with user-provided details
    final updatedOwner = Owner(
      fullName: ownerName,
      email: widget.initialEmail.isNotEmpty ? widget.initialEmail : '',
      phone: '',
      address: '',
    );

    final updatedVehicle = Vehicle(
      id: '',
      name: vehicleName,
      make: vehicleName.split(' ').first,
      model: vehicleName,
      year: DateTime.now().year,
      registrationNumber: regNum,
      currentOdometer: odoKm,
      dailyKm: 0.0,
      totalKm: odoKm,
      fuelType: _selectedFuelType,
      lastOilChangeDate: 'N/A',
      lastOilChangeKm: 0.0,
      nextServiceDueDate: 'Pending',
      nextServiceDueKm: odoKm + 10000,
      tyrePressureFrontPsi: 32.0,
      tyrePressureRearPsi: 32.0,
      tyreCondition: 'Good',
      batteryHealthPct: 100,
      warrantyExpiryDate: 'N/A',
      freeServiceTracking: 'N/A',
      rcNumber: regNum,
      insuranceExpiryDate: 'N/A',
      insuranceDaysLeft: 0,
      pucExpiryDate: 'N/A',
      pucDaysLeft: 0,
      drivingLicenceNumber: '',
      drivingLicenceExpiry: '',
      fastagBalance: 0.0,
    );

    // Save profile and vehicle data to Supabase and Local Cache
    try {
      await AuthService.instance.saveUserData(
        vehicle: updatedVehicle,
        owner: updatedOwner,
      );
    } catch (e) {
      debugPrint('Onboarding save error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save vehicle: $e'),
          backgroundColor: AppColors.statusRedBadgeBg,
          action: SnackBarAction(
            label: 'Retry',
            textColor: AppColors.whitePrimary,
            onPressed: _completeSetupAndEnter,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, anim, secAnim) => MainScreen(
          initialVehicle: updatedVehicle,
          initialOwner: updatedOwner,
          allVehicles: [updatedVehicle],
        ),
        transitionsBuilder: (context, animation, secAnim, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.studioBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. TOP APP BAR / BACK ROW
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.whitePrimary, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
                      ),
                      child: const Text(
                        'STEP 2 OF 2',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. SCROLLABLE FORM FIELDS
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),

                      // Title & Subtitle
                      const Text(
                        'Vehicle & Profile Setup',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          color: AppColors.whitePrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Enter your vehicle details to personalize your telemetry, service logs, and maintenance tracker.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Input 0: Google Account (Email) - Read Only
                      _buildInputField(
                        controller: _emailController,
                        label: 'Google Account (Email)',
                        hint: '',
                        icon: Icons.alternate_email_rounded,
                        readOnly: true,
                      ),

                      const SizedBox(height: 16),

                      // Input 1: Owner Name
                      _buildInputField(
                        controller: _nameController,
                        label: 'Owner Full Name',
                        hint: 'e.g. John Doe',
                        icon: Icons.person_outline_rounded,
                      ),

                      const SizedBox(height: 16),

                      // Input 2: Vehicle Name / Model
                      _buildInputField(
                        controller: _vehicleNameController,
                        label: 'Car Name & Model',
                        hint: 'e.g. Honda City, Porsche 911',
                        icon: Icons.directions_car_outlined,
                      ),

                      const SizedBox(height: 16),

                      // Input 3: Registration Plate Number
                      _buildInputField(
                        controller: _regController,
                        label: 'Registration Number (RC)',
                        hint: 'e.g. MH01AB1234',
                        icon: Icons.badge_outlined,
                      ),

                      const SizedBox(height: 16),

                      // Input 4: Current Odometer
                      _buildInputField(
                        controller: _odoController,
                        label: 'Current Odometer (km)',
                        hint: 'e.g. 15000',
                        icon: Icons.speed_rounded,
                        keyboardType: TextInputType.number,
                      ),

                      const SizedBox(height: 18),

                      // Fuel / Powertrain Type Selector
                      const Text(
                        'Powertrain Type',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: _fuelTypes.map((fuel) {
                          final isSelected = _selectedFuelType == fuel;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: InkWell(
                                onTap: () {
                                  setState(() => _selectedFuelType = fuel);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevatedBorder,
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    fuel,
                                    style: TextStyle(
                                      color: isSelected ? AppColors.textDark : AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // 3. BOTTOM CTA BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                child: InkWell(
                  onTap: _completeSetupAndEnter,
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    height: 52,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.whitePrimary,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.textDark,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Start Drifting',
                                style: TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.textDark,
                                size: 18,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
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
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: readOnly
                  ? AppColors.surfaceElevatedBorder
                  : AppColors.surfaceCardBorder,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: readOnly ? AppColors.textMuted : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: readOnly,
                  keyboardType: keyboardType,
                  style: TextStyle(
                    color: readOnly
                        ? AppColors.textSecondary
                        : AppColors.whitePrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: AppColors.whitePrimary,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (readOnly)
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: AppColors.textMuted,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
