import 'package:flutter/material.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../widgets/sign_out_section.dart';

/// Tab 2: Selected Vehicle Details & Manual Document Renewals (PUC, Insurance, DL).
/// All renewal countdowns are user-entered manually (zero automated tracking or dummy dates).
class ProfileScreen extends StatelessWidget {
  final Vehicle vehicle;
  final Owner owner;
  final VoidCallback onOpenVehicleSelector;
  final VoidCallback onAddVehicle;
  final VoidCallback onEditVehicle;
  final VoidCallback onArchiveVehicle;
  final VoidCallback onEditPuc;
  final VoidCallback onEditInsurance;
  final VoidCallback onEditDl;

  const ProfileScreen({
    super.key,
    required this.vehicle,
    required this.owner,
    required this.onOpenVehicleSelector,
    required this.onAddVehicle,
    required this.onEditVehicle,
    required this.onArchiveVehicle,
    required this.onEditPuc,
    required this.onEditInsurance,
    required this.onEditDl,
  });

  Color _countdownColor(int? daysLeft) {
    if (daysLeft == null) return AppColors.textMuted;
    if (daysLeft < 0) return AppColors.statusRed;
    if (daysLeft <= 15) return AppColors.statusAmber;
    return AppColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    if (vehicle.isEmpty) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 64),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.directions_car_outlined,
                  color: AppColors.textMuted, size: 36),
              const SizedBox(height: 16),
              const Text(
                'No Vehicle Added',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add a vehicle to set manual PUC and Insurance renewal times.',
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
                onPressed: onAddVehicle,
                child: const Text(
                  'Add Vehicle',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 36),
              const SignOutSection(),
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
          const SizedBox(height: 16),

          // 1. HEADER + SWITCH VEHICLE PILL
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vehicle & Renewals',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.whitePrimary,
                  side:
                      const BorderSide(color: AppColors.surfaceElevatedBorder),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onOpenVehicleSelector,
                child: const Text(
                  'Switch Car',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 2. MANUAL DOCUMENT RENEWALS (PUC, INSURANCE, DL)
          const Text(
            'Manual Renewals',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap any item to manually set how much time is left.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.surfaceCardBorder),
            ),
            child: Column(
              children: [
                _buildRenewalTile(
                  title: 'PUC Renewal',
                  subtitle: 'For ${vehicle.name}',
                  isoDate: vehicle.pucExpiryDate,
                  onTap: onEditPuc,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 1),
                _buildRenewalTile(
                  title: 'Insurance Renewal',
                  subtitle: 'For ${vehicle.name}',
                  isoDate: vehicle.insuranceExpiryDate,
                  onTap: onEditInsurance,
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 1),
                _buildRenewalTile(
                  title: 'Driving Licence (DL)',
                  subtitle: 'Account holder licence',
                  isoDate: owner.dlExpiryDate,
                  onTap: onEditDl,
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // 3. VEHICLE BASIC DETAILS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vehicle Details',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: onEditVehicle,
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    color: AppColors.whitePrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.surfaceCardBorder),
            ),
            child: Column(
              children: [
                _buildInfoRow('Car Name', vehicle.name),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow(
                  'Registration Number',
                  vehicle.registrationNumber.trim().isNotEmpty
                      ? vehicle.registrationNumber
                      : 'Not added',
                ),
                const Divider(color: AppColors.surfaceCardBorder, height: 20),
                _buildInfoRow('Fuel Type', vehicle.fuelType),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Minimal Remove / Archive Vehicle Action
          Center(
            child: TextButton(
              onPressed: () => _confirmRemoveVehicle(context),
              child: const Text(
                'Remove Vehicle from Garage',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),
        ],
      ),
    );
  }

  void _confirmRemoveVehicle(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove ${vehicle.name}?',
          style: const TextStyle(
            color: AppColors.whitePrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'This vehicle will be removed from your active garage list.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              onArchiveVehicle();
            },
            child: const Text(
              'Remove',
              style: TextStyle(
                color: AppColors.statusRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRenewalTile({
    required String title,
    required String subtitle,
    required String isoDate,
    required VoidCallback onTap,
  }) {
    final daysLeft = DateHelpers.daysLeftUntil(isoDate);
    final timeLeft = DateHelpers.formatTimeLeft(isoDate);
    final dateDisplay = DateHelpers.formatDisplayDate(isoDate);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeLeft,
                  style: TextStyle(
                    color: _countdownColor(daysLeft),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (daysLeft != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    dateDisplay,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.edit_outlined,
              color: AppColors.textMuted,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
