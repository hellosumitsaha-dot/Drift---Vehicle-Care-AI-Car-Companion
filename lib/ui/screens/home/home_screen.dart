import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/bmw_hero_section.dart';
import '../../widgets/quick_modals.dart';
import '../service_request/booking_detail_screen.dart';
import '../service_request/notifications_sheet.dart';
import '../service_request/request_service_screen.dart';

class HomeScreen extends StatefulWidget {
  final Vehicle vehicle;
  final Owner owner;
  final List<ServiceRecord> services;
  final List<FuelRecord> fuelRecords;
  final List<Vehicle>? vehicles;
  final Function(int) onNavigateTab;
  final Function(ServiceRecord) onAddService;
  final Function(FuelRecord) onAddFuel;
  final Function(Vehicle)? onSwitchVehicle;
  final VoidCallback? onAddVehicle;

  const HomeScreen({
    super.key,
    required this.vehicle,
    required this.owner,
    required this.services,
    required this.fuelRecords,
    this.vehicles,
    required this.onNavigateTab,
    required this.onAddService,
    required this.onAddFuel,
    this.onSwitchVehicle,
    this.onAddVehicle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';
  int _unreadNotificationCount = 0;
  List<Booking> _activeBookings = [];

  @override
  void initState() {
    super.initState();
    _loadLiveStatus();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadLiveStatus();
  }

  Future<void> _loadLiveStatus() async {
    final userId = AuthService.instance.currentUser?.id;
    if (userId == null || userId.isEmpty) return;
    try {
      final notifs = await AuthService.instance.notificationRepo.fetchNotifications(userId);
      final bookings = await AuthService.instance.bookingRepo.fetchCustomerBookings(userId);
      if (mounted) {
        setState(() {
          _unreadNotificationCount = notifs.where((n) => !n.isRead).length;
          _activeBookings = bookings
              .where((b) => b.status != 'completed' && b.status != 'cancelled' && b.status != 'rejected')
              .toList();
        });
      }
    } catch (e) {
      debugPrint('HomeScreen _loadLiveStatus notice: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_SearchItem> _buildSearchIndex() {
    final List<_SearchItem> items = [];

    // 1. Services & Maintenance records
    for (final srv in widget.services) {
      items.add(_SearchItem(
        title: srv.title,
        subtitle: '${srv.serviceDate} • ₹${srv.costAmount.toStringAsFixed(0)} • ${srv.serviceCentreName}',
        category: 'Services',
        categoryColor: AppColors.whitePrimary,
        icon: Icons.build_circle_outlined,
        searchBlob: '${srv.title} ${srv.serviceCentreName} ${srv.category} ${srv.notes} ${srv.mileageKm}',
        onTap: () => widget.onNavigateTab(1),
      ));
    }

    // 2. Official Documents & Legal
    items.add(_SearchItem(
      title: 'Car Insurance Policy',
      subtitle: 'Expires ${widget.vehicle.insuranceExpiryDate} • ${widget.vehicle.insuranceDaysLeft} Days Left',
      category: 'Docs',
      categoryColor: AppColors.statusGreen,
      icon: Icons.verified_user_outlined,
      searchBlob: 'insurance car policy validity expiry coverage hdfc ergo bajaj',
      onTap: () => widget.onNavigateTab(2),
    ));

    items.add(_SearchItem(
      title: 'PUC Certificate',
      subtitle: 'Expires ${widget.vehicle.pucExpiryDate} • ${widget.vehicle.pucDaysLeft} Days Left',
      category: 'Docs',
      categoryColor: AppColors.statusAmber,
      icon: Icons.eco_outlined,
      searchBlob: 'puc pollution emission certificate valid test green',
      onTap: () => widget.onNavigateTab(2),
    ));

    items.add(_SearchItem(
      title: 'Vehicle Registration (RC)',
      subtitle: 'RC: ${widget.vehicle.rcNumber} • Verified Active',
      category: 'Docs',
      categoryColor: AppColors.statusCyan,
      icon: Icons.badge_outlined,
      searchBlob: 'rc registration number vehicle plate owner identity maharashtra',
      onTap: () => widget.onNavigateTab(2),
    ));

    items.add(_SearchItem(
      title: 'FASTag Electronic Toll',
      subtitle: 'Balance: ₹${widget.vehicle.fastagBalance.toStringAsFixed(0)} • Linked Active',
      category: 'Docs',
      categoryColor: AppColors.statusGreen,
      icon: Icons.toll_outlined,
      searchBlob: 'fastag toll electronic rfid balance recharge highway',
      onTap: () => widget.onNavigateTab(2),
    ));

    items.add(_SearchItem(
      title: 'Driving Licence',
      subtitle: 'Licence: ${widget.vehicle.drivingLicenceNumber} • Exp: ${widget.vehicle.drivingLicenceExpiry}',
      category: 'Docs',
      categoryColor: AppColors.statusPurple,
      icon: Icons.credit_card_outlined,
      searchBlob: 'driving licence dl permit rto transport driver identity',
      onTap: () => widget.onNavigateTab(2),
    ));

    // 3. Fuel Logs
    for (final fuel in widget.fuelRecords) {
      items.add(_SearchItem(
        title: '${fuel.fuelStation} Refill',
        subtitle: '${fuel.fuelDate} • ${fuel.quantityLiters}L @ ₹${fuel.pricePerLiter}/L (₹${fuel.totalCost.toStringAsFixed(0)})',
        category: 'Fuel',
        categoryColor: AppColors.statusAmber,
        icon: Icons.local_gas_station_rounded,
        searchBlob: 'fuel petrol gas refill ${fuel.fuelStation} ${fuel.fuelDate} ${fuel.odometerKm} shell bpcl hpcl iocl',
        onTap: () => widget.onNavigateTab(2),
      ));
    }

    // 4. Vehicle Specs & Health Telemetry
    items.add(_SearchItem(
      title: 'Engine Oil & Synthetic Filter',
      subtitle: 'Last: ${widget.vehicle.lastOilChangeDate} (15.2k km) • Due: ${widget.vehicle.nextServiceDueDate}',
      category: 'Specs',
      categoryColor: AppColors.statusCyan,
      icon: Icons.oil_barrel_outlined,
      searchBlob: 'engine oil synthetic 0w-30 filter castrol edge microfilter service due',
      onTap: () => widget.onNavigateTab(1),
    ));

    items.add(_SearchItem(
      title: 'Tyre Pressure & Tread Condition',
      subtitle: 'Front: ${widget.vehicle.tyrePressureFrontPsi} PSI • Rear: ${widget.vehicle.tyrePressureRearPsi} PSI • ${widget.vehicle.tyreCondition}',
      category: 'Specs',
      categoryColor: AppColors.statusCyan,
      icon: Icons.tire_repair_rounded,
      searchBlob: 'tyre tire pressure psi front rear tread depth michelin pilot sport 4s',
      onTap: () => widget.onNavigateTab(1),
    ));

    items.add(_SearchItem(
      title: 'Battery Health Status',
      subtitle: '${widget.vehicle.batteryHealthPct}% Optimal Health • Voltage 12.8V',
      category: 'Specs',
      categoryColor: AppColors.statusGreen,
      icon: Icons.battery_charging_full_rounded,
      searchBlob: 'battery health voltage charge power electric starter alternator agm',
      onTap: () => widget.onNavigateTab(1),
    ));

    items.add(_SearchItem(
      title: 'BSI+ Service Package & Warranty',
      subtitle: '${widget.vehicle.freeServiceTracking} • Warranty to ${widget.vehicle.warrantyExpiryDate}',
      category: 'Specs',
      categoryColor: AppColors.whitePrimary,
      icon: Icons.verified_outlined,
      searchBlob: 'warranty bsi service package maintenance free bmw infinity motors plan',
      onTap: () => widget.onNavigateTab(1),
    ));

    items.add(_SearchItem(
      title: 'Odometer & Daily Tracking',
      subtitle: 'Odometer: ${widget.vehicle.currentOdometer.toStringAsFixed(0)} km • Daily Avg: ${widget.vehicle.dailyKm} km',
      category: 'Specs',
      categoryColor: AppColors.whitePrimary,
      icon: Icons.speed_rounded,
      searchBlob: 'odometer mileage km distance speedometer tracking tracking speed',
      onTap: () => widget.onNavigateTab(2),
    ));

    return items;
  }

  List<_SearchItem> _getFilteredResults() {
    final query = _searchQuery.toLowerCase().trim();
    if (query.isEmpty) return [];

    final all = _buildSearchIndex();
    return all.where((item) {
      final matchesQuery = item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.searchBlob.toLowerCase().contains(query);
      final matchesFilter = _selectedFilter == 'All' || item.category == _selectedFilter;
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = _searchQuery.isNotEmpty;
    final searchResults = _getFilteredResults();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),

          // 1. BMW MINIMALIST TOP APP BAR (Bell • Vehicle Model • Car Garage)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Notification Bell with unread badge
                InkWell(
                  onTap: () async {
                    HapticFeedback.lightImpact();
                    await NotificationsSheet.show(context);
                    _loadLiveStatus();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.whitePrimary,
                          size: 26,
                        ),
                      ),
                      if (_unreadNotificationCount > 0)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.statusCyan,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.statusCyan.withValues(alpha: 0.8),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Vehicle Model in Center with Multi-Vehicle Switcher
                InkWell(
                  onTap: () {
                    final vehs = widget.vehicles ?? [widget.vehicle];
                    QuickModals.showVehicleSelectorSheet(
                      context: context,
                      vehicles: vehs,
                      activeVehicle: widget.vehicle,
                      onSelectVehicle: (v) => widget.onSwitchVehicle?.call(v),
                      onAddVehicle: () => widget.onAddVehicle?.call(),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.vehicle.isEmpty ? 'Your Garage' : widget.vehicle.name,
                          style: const TextStyle(
                            color: AppColors.whitePrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        if ((widget.vehicles?.length ?? 1) > 1) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.whitePrimary,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Car Icon on Right (Opens Vehicle Garage)
                InkWell(
                  onTap: () {
                    final vehs = widget.vehicles ?? [widget.vehicle];
                    QuickModals.showVehicleSelectorSheet(
                      context: context,
                      vehicles: vehs,
                      activeVehicle: widget.vehicle,
                      onSelectVehicle: (v) => widget.onSwitchVehicle?.call(v),
                      onAddVehicle: () => widget.onAddVehicle?.call(),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(
                      Icons.directions_car_outlined,
                      color: AppColors.whitePrimary,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 2. HERO SECTION OR EMPTY GARAGE
          if (widget.vehicle.isEmpty)
            _buildEmptyGarageBanner(context)
          else
            BmwHeroSection(
              vehicleName: widget.vehicle.name,
              ownerName: widget.owner.fullName,
            ),

          const SizedBox(height: 18),

          // 3. INTERACTIVE GENERAL SEARCH BAR (App-Wide Search)
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isSearching ? AppColors.whitePrimary : AppColors.surfaceCardBorder,
                width: isSearching ? 1.4 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(
                      color: AppColors.whitePrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    cursorColor: AppColors.whitePrimary,
                    decoration: const InputDecoration(
                      hintText: 'Search services, docs, fuel, specs...',
                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (isSearching)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 19),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 4. EITHER LIVE SEARCH RESULTS OR NORMAL CONTENT
          if (isSearching) ...[
            _buildSearchResultsView(searchResults),
          ] else ...[
            // 4A. ACTIVE SERVICE REQUEST BANNER
            if (_activeBookings.isNotEmpty) ...[
              _buildActiveBookingsBanner(context),
              const SizedBox(height: 16),
            ],

            // 4B. QUICK ACTION: REQUEST SERVICE
            _buildRequestServiceBanner(context),
            const SizedBox(height: 22),

            // 4C. DOCUMENTS & EXPIRY ALERTS PREVIEW (Adjusted spacing directly below Search Bar)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Documents & Expiry Alerts',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                InkWell(
                  onTap: () => widget.onNavigateTab(2),
                  child: const Text(
                    'Manage',
                    style: TextStyle(
                      color: AppColors.whitePrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildDocRow('Car Insurance', widget.vehicle.insuranceExpiryDate, '${widget.vehicle.insuranceDaysLeft} Days Left', AppColors.statusGreenBadgeBg, AppColors.statusGreen),
                  const Divider(color: AppColors.surfaceCardBorder, height: 20),
                  _buildDocRow('PUC Certificate', widget.vehicle.pucExpiryDate, '${widget.vehicle.pucDaysLeft} Days Left', AppColors.statusAmberBadgeBg, AppColors.statusAmber),
                  const Divider(color: AppColors.surfaceCardBorder, height: 20),
                  _buildDocRow('Vehicle RC', widget.vehicle.rcNumber, 'Verified', AppColors.surfaceElevated, AppColors.whitePrimary),
                  const Divider(color: AppColors.surfaceCardBorder, height: 20),
                  _buildDocRow('FASTag Balance', '₹ ${widget.vehicle.fastagBalance.toStringAsFixed(0)}', 'Active', AppColors.statusGreenBadgeBg, AppColors.statusGreen),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 4B. RECENT ACTIVITIES FEED
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activities',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                InkWell(
                  onTap: () => widget.onNavigateTab(1),
                  child: const Text(
                    'See all',
                    style: TextStyle(
                      color: AppColors.whitePrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...widget.services.take(3).map((srv) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
                      ),
                      child: const Icon(Icons.build_rounded, color: AppColors.whitePrimary, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            srv.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${srv.serviceDate} • ${srv.serviceCentreName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹ ${srv.costAmount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.whitePrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Completed',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],

          const SizedBox(height: 120), // Clearance for bottom fixed frosted capsule
        ],
      ),
    );
  }

  // LIVE SEARCH RESULTS WIDGET
  Widget _buildSearchResultsView(List<_SearchItem> results) {
    final categories = ['All', 'Services', 'Docs', 'Fuel', 'Specs'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: categories.map((cat) {
              final isSelected = _selectedFilter == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedFilter = cat;
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevatedBorder,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: isSelected ? AppColors.textDark : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Count Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${results.length} record${results.length == 1 ? '' : 's'} found',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'for "$_searchQuery"',
              style: const TextStyle(
                color: AppColors.whitePrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Results List
        if (results.isEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  color: AppColors.textMuted,
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  'No records found for "$_searchQuery"',
                  style: const TextStyle(
                    color: AppColors.whitePrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Try searching for "oil", "insurance", "puc", "shell", "tyre" or "battery"',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          ...results.map((item) {
            return InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
                      ),
                      child: Icon(item.icon, color: item.categoryColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                item.category.toUpperCase(),
                                style: TextStyle(
                                  color: item.categoryColor.withValues(alpha: 0.65),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.whitePrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildDocRow(String title, String subtitle, String badge, Color badgeBg, Color badgeTextColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ],
        ),
        Text(
          badge,
          style: TextStyle(
            color: badgeTextColor.withValues(alpha: 0.65),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
  Widget _buildEmptyGarageBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceCardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceElevated,
              border: Border.all(color: AppColors.surfaceCardBorder),
            ),
            child: const Icon(Icons.directions_car_outlined, color: AppColors.textMuted, size: 28),
          ),
          const SizedBox(height: 14),
          const Text(
            'Your Garage is Empty',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add your vehicle to request service quotes from verified garages, monitor documents, and manage maintenance.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whitePrimary,
              foregroundColor: AppColors.textDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () => widget.onAddVehicle?.call(),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text(
              'Add Your First Car',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestServiceBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceElevated,
              border: Border.all(color: AppColors.surfaceElevatedBorder),
            ),
            child: const Icon(Icons.build_rounded, color: AppColors.whitePrimary, size: 20),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request a Service',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Verified Drift garages provide quotes • No customer pricing',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whitePrimary,
              foregroundColor: AppColors.textDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              minimumSize: Size.zero,
            ),
            onPressed: () async {
              HapticFeedback.lightImpact();
              if (widget.vehicle.isEmpty) {
                widget.onAddVehicle?.call();
                return;
              }
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RequestServiceScreen(initialVehicle: widget.vehicle),
                ),
              );
              _loadLiveStatus();
            },
            child: const Text(
              'Request',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveBookingsBanner(BuildContext context) {
    final b = _activeBookings.first;
    final isQuoted = b.quoteStatus == 'sent' && b.activeEstimate != null;
    final isConfirmed = b.status == 'confirmed' || b.quoteStatus == 'approved';

    final Color color = isQuoted
        ? AppColors.statusCyan
        : isConfirmed
            ? AppColors.statusGreen
            : AppColors.statusAmber;

    final String statusText = isQuoted
        ? 'Quote Received: ₹${b.activeEstimate!.total.toStringAsFixed(0)} • Review Now'
        : isConfirmed
            ? 'Confirmed • Appointment Scheduled'
            : 'Service Requested • Awaiting Quote';

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isQuoted ? AppColors.statusCyan.withValues(alpha: 0.5) : AppColors.surfaceCardBorder,
          width: isQuoted ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            HapticFeedback.lightImpact();
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BookingDetailScreen(booking: b)),
            );
            _loadLiveStatus();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.15),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Icon(
                    isQuoted ? Icons.receipt_long_rounded : Icons.pending_actions_rounded,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              b.garageName ?? 'Drift Partner Garage',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (b.garageIsDemo) ...[
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.statusAmber.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.statusAmber, width: 0.7),
                              ),
                              child: const Text('DEMO', style: TextStyle(color: AppColors.statusAmber, fontSize: 8.5, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        statusText,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: color, size: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchItem {
  final String title;
  final String subtitle;
  final String category;
  final Color categoryColor;
  final IconData icon;
  final String searchBlob;
  final VoidCallback onTap;

  _SearchItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.categoryColor,
    required this.icon,
    required this.searchBlob,
    required this.onTap,
  });
}
