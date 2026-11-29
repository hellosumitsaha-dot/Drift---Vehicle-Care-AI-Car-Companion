import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/models/vehicle_model.dart';
import '../../../core/navigation/fade_route.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../main_screen.dart';
import 'sign_in_screen.dart';

/// Collects essential basic details for a new user or first vehicle setup:
/// Email (read-only), Owner Full Name, Car Name/Model, Registration Number, Fuel Type.
/// Odometer tracking is intentionally excluded per app simplification.
class OnboardingDetailsScreen extends StatefulWidget {
  final String initialEmail;
  final String? initialName;

  const OnboardingDetailsScreen({
    super.key,
    required this.initialEmail,
    this.initialName,
  });

  @override
  State<OnboardingDetailsScreen> createState() =>
      _OnboardingDetailsScreenState();
}

class _OnboardingDetailsScreenState extends State<OnboardingDetailsScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _nameController;
  late final TextEditingController _vehicleNameController;
  late final TextEditingController _regController;
  String _selectedFuelType = 'Petrol';
  bool _isSubmitting = false;
  String? _nameError;
  String? _vehicleNameError;
  String? _regError;
  String? _submitError;

  final List<String> _fuelTypes = ['Petrol', 'Diesel', 'Electric', 'Hybrid'];

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _vehicleNameController = TextEditingController();
    _regController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _vehicleNameController.dispose();
    _regController.dispose();
    super.dispose();
  }

  Future<void> _handleBackToSignIn() async {
    if (_isSubmitting) return;
    await AuthService.instance.signOut();
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        FadePageRoute(
          duration: const Duration(milliseconds: 360),
          builder: (context) => const SignInScreen(),
        ),
      );
    }
  }

  Future<void> _completeSetupAndEnter() async {
    if (_isSubmitting) return;

    final ownerName = _nameController.text.trim();
    final vehicleName = _vehicleNameController.text.trim();
    final regNum = _regController.text.trim().toUpperCase();

    final String? nextNameError = ownerName.isEmpty
        ? 'Please enter your full name.'
        : null;
    final String? nextVehicleError = vehicleName.isEmpty
        ? 'Please enter your car name & model.'
        : null;
    final String? nextRegError =
        regNum.isNotEmpty && !RegExp(r'^[A-Z0-9\s-]{2,20}$').hasMatch(regNum)
        ? 'Use only letters, numbers, spaces, or hyphens.'
        : null;

    if (nextNameError != null ||
        nextVehicleError != null ||
        nextRegError != null) {
      setState(() {
        _nameError = nextNameError;
        _vehicleNameError = nextVehicleError;
        _regError = nextRegError;
        _submitError = null;
      });
      return;
    }

    setState(() {
      _nameError = null;
      _vehicleNameError = null;
      _regError = null;
      _submitError = null;
    });

    HapticFeedback.mediumImpact();
    setState(() => _isSubmitting = true);

    final owner = Owner(fullName: ownerName, email: widget.initialEmail.trim());

    final vehicle = Vehicle(
      id: '',
      name: vehicleName,
      make: vehicleName.split(' ').first,
      model: vehicleName,
      registrationNumber: regNum,
      fuelType: _selectedFuelType,
    );

    try {
      final saved = await AuthService.instance.saveUserData(
        vehicle: vehicle,
        owner: owner,
      );
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        FadePageRoute(
          duration: const Duration(milliseconds: 420),
          builder: (context) => MainScreen(
            initialVehicle: saved.vehicle,
            initialOwner: saved.owner,
            allVehicles: [saved.vehicle],
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Onboarding save error: $e');
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = 'Could not save setup. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackToSignIn();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvasDark,
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.studioBackgroundGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Top Back Row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.whitePrimary,
                          size: 20,
                        ),
                        onPressed: _handleBackToSignIn,
                      ),
                      const Spacer(),
                      const Text(
                        'ACCOUNT SETUP',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),

                // Scrollable Form Fields
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'Set Up Your Vehicle',
                          style: TextStyle(
                            fontFamily: 'sans-serif',
                            color: AppColors.whitePrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Add your first vehicle to manage repair checkups, costs, and document renewals.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildInputField(
                          controller: _emailController,
                          label: 'Google Account (Email)',
                          hint: '',
                          readOnly: true,
                        ),
                        const SizedBox(height: 16),

                        _buildInputField(
                          controller: _nameController,
                          label: 'Owner Full Name',
                          hint: 'Enter your full name',
                          errorText: _nameError,
                          onChanged: (_) {
                            if (_nameError != null) {
                              setState(() => _nameError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildInputField(
                          controller: _vehicleNameController,
                          label: 'Car Name & Model',
                          hint: 'e.g. Honda City, Hyundai Creta',
                          errorText: _vehicleNameError,
                          onChanged: (_) {
                            if (_vehicleNameError != null) {
                              setState(() => _vehicleNameError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        _buildInputField(
                          controller: _regController,
                          label: 'Registration Number (Optional)',
                          hint: 'e.g. MH01AB1234',
                          textCapitalization: TextCapitalization.characters,
                          errorText: _regError,
                          onChanged: (_) {
                            if (_regError != null) {
                              setState(() => _regError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 20),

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
                          children: _fuelTypes.map((fuel) {
                            final isSelected = _selectedFuelType == fuel;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _selectedFuelType = fuel),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.whitePrimary
                                          : AppColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.whitePrimary
                                            : AppColors.surfaceElevatedBorder,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      fuel,
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.textDark
                                            : AppColors.textSecondary,
                                        fontSize: 12.5,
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

                // Bottom CTA
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_submitError != null) ...[
                        Text(
                          _submitError!,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.whitePrimary,
                            foregroundColor: AppColors.textDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _isSubmitting
                              ? null
                              : _completeSetupAndEnter,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: AppColors.textDark,
                                  ),
                                )
                              : const Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool readOnly = false,
    TextCapitalization textCapitalization = TextCapitalization.words,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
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
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError
                  ? AppColors.statusRedBadgeBorder
                  : (readOnly
                        ? AppColors.surfaceElevatedBorder
                        : AppColors.surfaceCardBorder),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: readOnly,
                  textCapitalization: textCapitalization,
                  onChanged: onChanged,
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
        if (hasError) ...[
          const SizedBox(height: 5),
          Text(
            errorText,
            style: const TextStyle(
              color: AppColors.statusRed,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
