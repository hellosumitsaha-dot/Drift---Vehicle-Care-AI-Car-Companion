import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/garage_model.dart';
import '../../../core/models/service_catalog_model.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/quick_modals.dart';
import 'booking_detail_screen.dart';

class RequestServiceScreen extends StatefulWidget {
  final Vehicle? initialVehicle;
  final Garage? preselectedGarage;

  const RequestServiceScreen({
    super.key,
    this.initialVehicle,
    this.preselectedGarage,
  });

  @override
  State<RequestServiceScreen> createState() => _RequestServiceScreenState();
}

class _RequestServiceScreenState extends State<RequestServiceScreen> {
  int _currentStep = 0; // 0: Vehicle, 1: Service Type, 2: Garage, 3: Problem/Date, 4: Review

  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;

  List<ServiceCatalogItem> _catalog = [];
  ServiceCatalogItem? _selectedCatalogItem;
  final TextEditingController _customServiceController = TextEditingController();

  List<Garage> _garages = [];
  Garage? _selectedGarage;
  String _selectedArea = 'All';

  final TextEditingController _complaintController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime _preferredDate = DateTime.now().add(const Duration(days: 1));
  String _preferredTime = '10:00 AM';

  bool _isLoading = true;
  bool _isSubmitting = false;

  final List<String> _timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:30 AM',
    '02:00 PM',
    '03:30 PM',
    '05:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _customServiceController.dispose();
    _complaintController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      final vehicles = await AuthService.instance.vehicleRepo.fetchVehicles();
      final catalog = await AuthService.instance.serviceCatalogRepo.fetchCatalog();
      final garages = await AuthService.instance.garageRepo.fetchGarages();

      if (mounted) {
        setState(() {
          _vehicles = vehicles;
          _catalog = catalog;
          _garages = garages;

          if (widget.initialVehicle != null && !widget.initialVehicle!.isEmpty) {
            _selectedVehicle = widget.initialVehicle;
          } else if (_vehicles.isNotEmpty) {
            _selectedVehicle = _vehicles.first;
          }

          if (widget.preselectedGarage != null) {
            _selectedGarage = widget.preselectedGarage;
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('RequestServiceScreen load notice: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  IconData _getIconForService(String iconName) {
    switch (iconName) {
      case 'oil_barrel_rounded':
        return Icons.oil_barrel_rounded;
      case 'disc_full_rounded':
        return Icons.disc_full_rounded;
      case 'tire_repair_rounded':
        return Icons.tire_repair_rounded;
      case 'battery_charging_full_rounded':
        return Icons.battery_charging_full_rounded;
      case 'ac_unit_rounded':
        return Icons.ac_unit_rounded;
      case 'local_car_wash_rounded':
        return Icons.local_car_wash_rounded;
      case 'format_paint_rounded':
        return Icons.format_paint_rounded;
      case 'swap_vert_rounded':
        return Icons.swap_vert_rounded;
      case 'settings_suggest_rounded':
        return Icons.settings_suggest_rounded;
      case 'electrical_services_rounded':
        return Icons.electrical_services_rounded;
      case 'more_horiz_rounded':
        return Icons.more_horiz_rounded;
      default:
        return Icons.build_rounded;
    }
  }

  Future<void> _submitRequest() async {
    if (_isSubmitting) return;

    if (_selectedVehicle == null || _selectedVehicle!.isEmpty) {
      _showError('Please select a vehicle.');
      return;
    }
    if (_selectedCatalogItem == null) {
      _showError('Please select a service type.');
      return;
    }
    if (_selectedCatalogItem!.isOther && _customServiceController.text.trim().length < 3) {
      _showError('Please describe your custom service (minimum 3 characters).');
      return;
    }
    if (_selectedGarage == null) {
      _showError('Please select a registered Drift garage.');
      return;
    }
    if (_complaintController.text.trim().length < 10) {
      _showError('Please describe the problem or requirement (minimum 10 characters).');
      return;
    }

    final currentUser = AuthService.instance.authRepo.currentUser;
    final customerId = currentUser?.id ?? _selectedVehicle!.userId;
    if (customerId == null || customerId.isEmpty) {
      _showError('You must be signed in to submit a service request.');
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() => _isSubmitting = true);

    final newBooking = Booking(
      id: '',
      customerId: customerId,
      vehicleId: _selectedVehicle!.id,
      garageId: _selectedGarage!.id,
      serviceCatalogId: _selectedCatalogItem!.isOther ? null : _selectedCatalogItem!.id,
      customServiceType: _selectedCatalogItem!.isOther ? _customServiceController.text.trim() : null,
      customerComplaint: _complaintController.text.trim(),
      preferredDate: _preferredDate,
      preferredTime: _preferredTime,
      notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      status: 'requested',
      quoteStatus: 'pending',
      createdAt: DateTime.now(),
    );

    try {
      final created = await AuthService.instance.bookingRepo.createServiceRequest(newBooking);

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      // Show confirmation dialog before taking user to request timeline
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return Dialog(
            backgroundColor: AppColors.surfaceCard,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.statusGreen.withValues(alpha: 0.15),
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: AppColors.statusGreen, size: 36),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Service Request Sent',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Request sent to ${_selectedGarage!.name}.\nThey will review your vehicle and send a quote.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.whitePrimary,
                        foregroundColor: AppColors.textDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pushReplacement(
                          context,
                          PageRouteBuilder(
                            transitionDuration: const Duration(milliseconds: 400),
                            pageBuilder: (context, anim, secAnim) => BookingDetailScreen(booking: created),
                            transitionsBuilder: (context, anim, secAnim, child) => FadeTransition(opacity: anim, child: child),
                          ),
                        );
                      },
                      child: const Text('View Request & Quote Status', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError('Failed to submit request: $e. Tap to retry.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.statusRedBadgeBg,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.canvasDark,
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.studioBackgroundGradient),
          child: const Center(child: CircularProgressIndicator(color: AppColors.whitePrimary)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.studioBackgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // 1. TOP APP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.whitePrimary, size: 20),
                      onPressed: () {
                        if (_currentStep > 0) {
                          setState(() => _currentStep--);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Request a Service',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          'Step ${_currentStep + 1} of 5 • ${_getStepTitle(_currentStep)}',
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
              ),

              // 2. PROGRESS STEP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: List.generate(5, (index) {
                    final isCompleted = index < _currentStep;
                    final isCurrent = index == _currentStep;
                    return Expanded(
                      child: Container(
                        height: 3,
                        margin: EdgeInsets.only(right: index < 4 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: isCompleted || isCurrent
                              ? AppColors.whitePrimary
                              : AppColors.surfaceElevatedBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // 3. STEP CONTENT
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: _buildCurrentStepContent(),
                ),
              ),

              // 4. BOTTOM ACTION ROW
              _buildBottomAction(),
            ],
          ),
        ),
      ),
    );
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Select Vehicle';
      case 1:
        return 'What do you need?';
      case 2:
        return 'Choose a Drift Garage';
      case 3:
        return 'Describe Problem & Schedule';
      case 4:
        return 'Review & Send Request';
      default:
        return '';
    }
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStepVehicle();
      case 1:
        return _buildStepServiceType();
      case 2:
        return _buildStepGarage();
      case 3:
        return _buildStepProblemDetails();
      case 4:
        return _buildStepReview();
      default:
        return const SizedBox.shrink();
    }
  }

  // STEP 1 — SELECT VEHICLE
  Widget _buildStepVehicle() {
    if (_vehicles.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.surfaceCardBorder),
        ),
        child: Column(
          children: [
            const Icon(Icons.directions_car_outlined, color: AppColors.textMuted, size: 48),
            const SizedBox(height: 16),
            const Text(
              'No Vehicles Registered',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add your car to request service from registered Drift garages.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.whitePrimary,
                foregroundColor: AppColors.textDark,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                QuickModals.showAddVehicleDialog(
                  context: context,
                  onAdd: (newVeh) async {
                    try {
                      final created = await AuthService.instance.vehicleRepo.createVehicle(newVeh);
                      setState(() {
                        _vehicles.add(created);
                        _selectedVehicle = created;
                      });
                    } catch (_) {
                      setState(() {
                        _vehicles.add(newVeh);
                        _selectedVehicle = newVeh;
                      });
                    }
                  },
                );
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Your First Car', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Which car needs service?',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Select from your verified garage.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 18),
        ..._vehicles.map((v) {
          final isSelected = _selectedVehicle?.id == v.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              gradient: isSelected ? null : AppColors.cardGradient,
              color: isSelected ? AppColors.surfaceElevated : null,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppColors.whitePrimary : AppColors.surfaceCardBorder,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _selectedVehicle = v);
              },
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevated,
                      ),
                      child: Icon(
                        Icons.directions_car_rounded,
                        color: isSelected ? AppColors.textDark : AppColors.whitePrimary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${v.registrationNumber} • ${v.currentOdometer.toInt()} km • ${v.fuelType}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: isSelected ? AppColors.whitePrimary : AppColors.textMuted,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.whitePrimary,
            side: const BorderSide(color: AppColors.surfaceElevatedBorder),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            minimumSize: const Size(double.infinity, 46),
          ),
          onPressed: () {
            QuickModals.showAddVehicleDialog(
              context: context,
              onAdd: (newVeh) async {
                try {
                  final created = await AuthService.instance.vehicleRepo.createVehicle(newVeh);
                  setState(() {
                    _vehicles.add(created);
                    _selectedVehicle = created;
                  });
                } catch (_) {
                  setState(() {
                    _vehicles.add(newVeh);
                    _selectedVehicle = newVeh;
                  });
                }
              },
            );
          },
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Another Car', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  // STEP 2 — WHAT DO YOU NEED? (SERVICE TYPES)
  Widget _buildStepServiceType() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What service do you need?',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose a standard package or specify custom requirements.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 18),

        // Grid of services
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
          ),
          itemCount: _catalog.length,
          itemBuilder: (context, index) {
            final item = _catalog[index];
            final isSelected = _selectedCatalogItem?.slug == item.slug;

            return InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _selectedCatalogItem = item);
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: isSelected ? null : AppColors.cardGradient,
                  color: isSelected ? AppColors.surfaceElevated : null,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? AppColors.whitePrimary : AppColors.surfaceCardBorder,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      _getIconForService(item.icon),
                      color: isSelected ? AppColors.whitePrimary : AppColors.textSecondary,
                      size: 26,
                    ),
                    Text(
                      item.name,
                      style: TextStyle(
                        color: isSelected ? AppColors.whitePrimary : AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        // If "Other" selected, show custom text input
        if (_selectedCatalogItem?.isOther == true) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.whitePrimary, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Describe the service you need (3–80 characters)',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _customServiceController,
                  maxLength: 80,
                  style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Ceramic coating, Sunroof leak inspection',
                    hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    border: InputBorder.none,
                    counterStyle: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // STEP 3 — CHOOSE REGISTERED DRIFT GARAGE
  Widget _buildStepGarage() {
    final areas = ['All', 'Bandra West', 'Worli', 'Andheri West', 'Powai', 'Lower Parel', 'BKC'];
    final filteredGarages = _selectedArea == 'All'
        ? _garages
        : _garages.where((g) => g.area == _selectedArea).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select a Registered Drift Garage',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Only verified Drift partner garages receive requests and send quotes.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 14),

        // Area filter pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: areas.map((area) {
              final isSel = _selectedArea == area;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(area),
                  selected: isSel,
                  selectedColor: AppColors.whitePrimary,
                  backgroundColor: AppColors.surfaceElevated,
                  labelStyle: TextStyle(
                    color: isSel ? AppColors.textDark : AppColors.textSecondary,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _selectedArea = area),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        if (filteredGarages.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.surfaceCardBorder),
            ),
            child: const Center(
              child: Text(
                'No registered garages in this area yet.\nTry selecting "All" or a nearby area.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          )
        else
          ...filteredGarages.map((g) {
            final isSelected = _selectedGarage?.id == g.id;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                gradient: isSelected ? null : AppColors.cardGradient,
                color: isSelected ? AppColors.surfaceElevated : null,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.whitePrimary : AppColors.surfaceCardBorder,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _selectedGarage = g);
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    g.name,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (g.isDemo) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.statusCyan.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.statusCyan, width: 0.8),
                                    ),
                                    child: const Text(
                                      'Demo',
                                      style: TextStyle(
                                        color: AppColors.statusCyan,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_off,
                            color: isSelected ? AppColors.whitePrimary : AppColors.textMuted,
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${g.area} • ${g.address}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                      if (g.services.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: g.services.take(3).map((s) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.surfaceElevatedBorder, width: 0.8),
                              ),
                              child: Text(
                                s,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  // STEP 4 — DESCRIBE PROBLEM & SCHEDULE (NO COST FIELD)
  Widget _buildStepProblemDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Describe the Problem',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Explain symptoms, abnormal sounds, or requests (min 10 chars).',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 14),

        // Complaint text area
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.surfaceElevatedBorder),
          ),
          child: TextField(
            controller: _complaintController,
            maxLines: 4,
            style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'e.g. Squeaking sound from front left brake when coming to a complete stop at low speed.',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
              border: InputBorder.none,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),

        const SizedBox(height: 20),
        const Text(
          'Preferred Appointment Date',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),

        // Date Picker Button
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _preferredDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 60)),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.dark().copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: AppColors.whitePrimary,
                      onPrimary: AppColors.textDark,
                      surface: AppColors.surfaceCard,
                      onSurface: AppColors.whitePrimary,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              setState(() => _preferredDate = picked);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceElevatedBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, color: AppColors.whitePrimary, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      '${_preferredDate.day} ${_getMonthName(_preferredDate.month)} ${_preferredDate.year}',
                      style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_drop_down_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
        const Text(
          'Preferred Time Slot',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _timeSlots.map((slot) {
            final isSel = _preferredTime == slot;
            return ChoiceChip(
              label: Text(slot),
              selected: isSel,
              selectedColor: AppColors.whitePrimary,
              backgroundColor: AppColors.surfaceElevated,
              labelStyle: TextStyle(
                color: isSel ? AppColors.textDark : AppColors.textSecondary,
                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12,
              ),
              onSelected: (_) => setState(() => _preferredTime = slot),
            );
          }).toList(),
        ),

        const SizedBox(height: 20),
        const Text(
          'Additional Notes (Optional)',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceElevatedBorder),
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 2,
            style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'e.g. Please check washer fluid level as well',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  // STEP 5 — REVIEW & SEND (NO COST)
  Widget _buildStepReview() {
    final serviceName = _selectedCatalogItem?.isOther == true
        ? _customServiceController.text.trim()
        : _selectedCatalogItem?.name ?? 'General Service';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Review Service Request',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'No cost is entered by you. The garage will send a quote.',
          style: TextStyle(color: AppColors.statusCyan, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.surfaceCardBorder),
          ),
          child: Column(
            children: [
              _buildReviewRow('Vehicle', '${_selectedVehicle?.name}\n(${_selectedVehicle?.registrationNumber})'),
              const Divider(color: AppColors.surfaceCardBorder, height: 24),
              _buildReviewRow('Service Required', serviceName),
              const Divider(color: AppColors.surfaceCardBorder, height: 24),
              _buildReviewRow('Selected Garage', '${_selectedGarage?.name}\n(${_selectedGarage?.area})'),
              const Divider(color: AppColors.surfaceCardBorder, height: 24),
              _buildReviewRow('Preferred Time', '${_preferredDate.day} ${_getMonthName(_preferredDate.month)} • $_preferredTime'),
              const Divider(color: AppColors.surfaceCardBorder, height: 24),
              _buildReviewRow('Complaint Summary', _complaintController.text.trim()),
            ],
          ),
        ),

        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceElevatedBorder),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.statusCyan, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Once sent, the garage will review your request and send an itemized quote with price and duration.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Widget _buildBottomAction() {
    final isLastStep = _currentStep == 4;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        border: const Border(top: BorderSide(color: AppColors.surfaceElevatedBorder)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.whitePrimary,
            foregroundColor: AppColors.textDark,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: _isSubmitting
              ? null
              : () {
                  if (isLastStep) {
                    _submitRequest();
                  } else {
                    _validateAndProceed();
                  }
                },
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: AppColors.textDark, strokeWidth: 2),
                )
              : Text(
                  isLastStep ? 'Send Service Request' : 'Continue',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
        ),
      ),
    );
  }

  void _validateAndProceed() {
    if (_currentStep == 0) {
      if (_selectedVehicle == null || _selectedVehicle!.isEmpty) {
        _showError('Please select a vehicle to proceed.');
        return;
      }
    } else if (_currentStep == 1) {
      if (_selectedCatalogItem == null) {
        _showError('Please choose what service you need.');
        return;
      }
      if (_selectedCatalogItem!.isOther && _customServiceController.text.trim().length < 3) {
        _showError('Please describe the custom service (minimum 3 characters).');
        return;
      }
    } else if (_currentStep == 2) {
      if (_selectedGarage == null) {
        _showError('Please select a registered Drift garage.');
        return;
      }
    } else if (_currentStep == 3) {
      if (_complaintController.text.trim().length < 10) {
        _showError('Please describe your problem or complaint (min 10 characters).');
        return;
      }
    }

    HapticFeedback.lightImpact();
    setState(() => _currentStep++);
  }
}
