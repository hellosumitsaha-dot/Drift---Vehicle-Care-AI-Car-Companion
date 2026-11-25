import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/vehicle_model.dart';
import '../auth/sign_in_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Vehicle vehicle;
  final Owner owner;
  final List<FuelRecord> fuelRecords;
  final Function(double) onUpdateOdometer;
  final VoidCallback? onAddVehicle;

  const ProfileScreen({
    super.key,
    required this.vehicle,
    required this.owner,
    required this.fuelRecords,
    required this.onUpdateOdometer,
    this.onAddVehicle,
  });

  @override
  Widget build(BuildContext context) {
    if (vehicle.isEmpty) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceElevated,
                  border: Border.all(color: AppColors.surfaceCardBorder),
                ),
                child: const Icon(Icons.directions_car_outlined, color: AppColors.textMuted, size: 36),
              ),
              const SizedBox(height: 20),
              const Text(
                'No Vehicle in Garage',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add your car to monitor documents, update odometer, and manage registration information.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whitePrimary,
                  foregroundColor: AppColors.textDark,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: onAddVehicle,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add Your Car',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              const SizedBox(height: 48),
              _buildSignOutSection(context),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),

          // 1. TOP HEADER (Avatar + Title + Quick Actions)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceElevated,
                      border: Border.all(color: AppColors.whitePrimary, width: 1.5),
                    ),
                    child: const Icon(Icons.directions_car_rounded, color: AppColors.whitePrimary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Vehicle',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Details & Documents',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Active status chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
                ),
                child: const Text(
                  '● Active',
                  style: TextStyle(
                    color: AppColors.whitePrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 2. VEHICLE PROFILE & TRACKING CARD (03. Vehicle Profile & Tracking)
          const Text(
            'Vehicle Profile & Tracking',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
            ),
            child: Column(
              children: [
                _buildInfoRow('Car Name', vehicle.name),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Brand & Model', '${vehicle.make} ${vehicle.model}'),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Manufacturing Year', '${vehicle.year}'),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Registration Number', vehicle.registrationNumber),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // Interactive Odometer Tap Row
                InkWell(
                  onTap: () => _showEditOdoDialog(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current Odometer',
                              style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 2),
                            Text('Tap to update', style: TextStyle(color: AppColors.whitePrimary, fontSize: 11)),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '${vehicle.currentOdometer.toStringAsFixed(0)} km',
                              style: const TextStyle(
                                color: AppColors.whitePrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.edit_outlined, size: 14, color: AppColors.whitePrimary),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                _buildInfoRow('Daily Kilometres', '${vehicle.dailyKm.toStringAsFixed(1)} km / day'),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Total Distance Driven', '${vehicle.totalKm.toStringAsFixed(0)} km'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 3. OWNER PROFILE CARD (Owner details, address, contact)
          const Text(
            'Owner Information',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
            ),
            child: Column(
              children: [
                _buildInfoRow('Owner Full Name', owner.fullName),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Contact Number', owner.phone),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Email Address', owner.email),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Registered Address', owner.address),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 4. DOCUMENTS & EXPIRY ALERTS (02. Documents & Expiry Alerts)
          const Text(
            'Official Documents & Expiries',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
            ),
            child: Column(
              children: [
                // Car Insurance Expiry
                _buildDocItem(
                  icon: Icons.shield_rounded,
                  iconColor: AppColors.whitePrimary,
                  title: 'Car Insurance Policy',
                  subtitle: 'Expires: ${vehicle.insuranceExpiryDate}',
                  badge: '${vehicle.insuranceDaysLeft} Days Left',
                  badgeBg: AppColors.statusGreenBadgeBg,
                  badgeColor: AppColors.statusGreen,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // PUC Certificate Expiry
                _buildDocItem(
                  icon: Icons.eco_rounded,
                  iconColor: AppColors.statusAmber,
                  title: 'PUC Certificate',
                  subtitle: 'Expires: ${vehicle.pucExpiryDate}',
                  badge: '${vehicle.pucDaysLeft} Days Left (Renew Soon)',
                  badgeBg: AppColors.statusAmberBadgeBg,
                  badgeColor: AppColors.statusAmber,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // Vehicle RC Information
                _buildDocItem(
                  icon: Icons.badge_rounded,
                  iconColor: AppColors.statusCyan,
                  title: 'Vehicle Registration Certificate (RC)',
                  subtitle: 'RC No: ${vehicle.rcNumber}',
                  badge: 'Verified',
                  badgeBg: AppColors.surfaceElevated,
                  badgeColor: AppColors.whitePrimary,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // Driving Licence Details & Expiry
                _buildDocItem(
                  icon: Icons.credit_card_rounded,
                  iconColor: AppColors.statusPurple,
                  title: 'Driving Licence (DL)',
                  subtitle: '${vehicle.drivingLicenceNumber} • Exp: ${vehicle.drivingLicenceExpiry}',
                  badge: 'Valid till 2030',
                  badgeBg: AppColors.surfaceElevated,
                  badgeColor: AppColors.whitePrimary,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // FASTag Information
                _buildDocItem(
                  icon: Icons.toll_rounded,
                  iconColor: AppColors.whitePrimary,
                  title: 'FASTag Electronic Toll',
                  subtitle: 'ICICI Bank FASTag • Barcode Linked',
                  badge: '₹ ${vehicle.fastagBalance.toStringAsFixed(0)} Active',
                  badgeBg: AppColors.surfaceElevated,
                  badgeColor: AppColors.whitePrimary,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),

                // Warranty Expiry
                _buildDocItem(
                  icon: Icons.verified_rounded,
                  iconColor: AppColors.whitePrimary,
                  title: 'Manufacturer Warranty',
                  subtitle: '5-Year Extended Warranty until ${vehicle.warrantyExpiryDate}',
                  badge: 'Active Cover',
                  badgeBg: AppColors.surfaceElevated,
                  badgeColor: AppColors.whitePrimary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 5. FUEL REFILL HISTORY SUMMARY
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Fuel Refill History',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${fuelRecords.length} Refills',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...fuelRecords.map((fuel) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(18),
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
                    child: const Icon(Icons.local_gas_station_rounded, color: AppColors.statusAmber, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fuel.fuelStation,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${fuel.fuelDate} • ${fuel.quantityLiters.toStringAsFixed(1)} L @ ₹${fuel.pricePerLiter}/L',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹ ${fuel.totalCost.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.whitePrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 32),

          // 6. ACCOUNT ACTIONS & SIGN OUT (Minimal, Studio Dark theme, normal look)
          _buildSignOutSection(context),

          const SizedBox(height: 120), // Clear bottom capsule
        ],
      ),
    );
  }

  Widget _buildSignOutSection(BuildContext context) {
    return InkWell(
      onTap: () => _handleSignOut(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.surfaceElevatedBorder,
            width: 1,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout_rounded,
              color: AppColors.textSecondary,
              size: 18,
            ),
            SizedBox(width: 10),
            Text(
              'Sign Out of Drift',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSignOut(BuildContext context) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Sign Out?',
          style: TextStyle(
            color: AppColors.whitePrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'You will be returned to the sign-in screen and will need to authenticate again to access your vehicle.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surfaceElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.surfaceElevatedBorder, width: 1),
              ),
            ),
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await AuthService.instance.signOut();
              if (!context.mounted) return;
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 500),
                  pageBuilder: (context, anim, secAnim) => const SignInScreen(),
                  transitionsBuilder: (context, anim, secAnim, child) =>
                      FadeTransition(opacity: anim, child: child),
                ),
                (route) => false,
              );
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.whitePrimary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditOdoDialog(BuildContext context) {
    final controller = TextEditingController(text: vehicle.currentOdometer.toInt().toString());
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Update Odometer', style: TextStyle(color: AppColors.textPrimary)),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Kilometres Driven',
              labelStyle: TextStyle(color: AppColors.textSecondary),
              suffixText: 'km',
              suffixStyle: TextStyle(color: AppColors.whitePrimary),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.whitePrimary),
              onPressed: () {
                final newKm = double.tryParse(controller.text);
                if (newKm != null) {
                  onUpdateOdometer(newKm);
                }
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildDocItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeBg,
    required Color badgeColor,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Text(
          badge,
          style: TextStyle(
            color: badgeColor.withValues(alpha: 0.65),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
