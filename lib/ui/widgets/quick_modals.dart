import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/vehicle_model.dart';

class QuickModals {
  QuickModals._();

  static void showLogServiceDialog({
    required BuildContext context,
    required Function(ServiceRecord) onSave,
  }) {
    final titleController = TextEditingController(text: 'Full Synthetic Engine Oil Change');
    final centreController = TextEditingController(text: 'Infinity BMW Service Hub');
    final costController = TextEditingController(text: '4500');
    final kmController = TextEditingController(text: '18450');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Log Vehicle Service',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField('Service Description', titleController, Icons.build_circle_outlined),
              const SizedBox(height: 12),
              _buildTextField('Service Centre Name', centreController, Icons.storefront_outlined),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField('Cost (₹)', costController, Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField('Odometer (km)', kmController, Icons.speed_rounded, keyboardType: TextInputType.number),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whitePrimary,
                    foregroundColor: AppColors.textDark,
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    final newRecord = ServiceRecord(
                      id: 'srv_${DateTime.now().millisecondsSinceEpoch}',
                      title: titleController.text.trim(),
                      serviceDate: 'Today',
                      mileageKm: double.tryParse(kmController.text) ?? 18450,
                      costAmount: double.tryParse(costController.text) ?? 4500,
                      serviceCentreName: centreController.text.trim(),
                      category: 'Routine',
                      status: 'Completed',
                    );
                    onSave(newRecord);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Save Service Entry',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showRefillFuelDialog({
    required BuildContext context,
    required Function(FuelRecord) onSave,
  }) {
    final stationController = TextEditingController(text: 'Shell V-Power Super');
    final litersController = TextEditingController(text: '45.0');
    final priceController = TextEditingController(text: '104.5');
    final odoController = TextEditingController(text: '18420');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Log Fuel Refill',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField('Fuel Station', stationController, Icons.local_gas_station_outlined),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField('Quantity (Liters)', litersController, Icons.water_drop_outlined, keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField('Price / Liter (₹)', priceController, Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTextField('Current Odometer (km)', odoController, Icons.speed_rounded, keyboardType: TextInputType.number),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusAmber,
                    foregroundColor: AppColors.textDark,
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    final liters = double.tryParse(litersController.text) ?? 45.0;
                    final price = double.tryParse(priceController.text) ?? 104.5;
                    final newFuel = FuelRecord(
                      id: 'fuel_${DateTime.now().millisecondsSinceEpoch}',
                      fuelDate: 'Today',
                      odometerKm: double.tryParse(odoController.text) ?? 18420,
                      quantityLiters: liters,
                      pricePerLiter: price,
                      totalCost: liters * price,
                      fuelStation: stationController.text.trim(),
                    );
                    onSave(newFuel);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Record Fuel Refill',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showVehicleSelectorSheet({
    required BuildContext context,
    required List<Vehicle> vehicles,
    required Vehicle activeVehicle,
    required Function(Vehicle) onSelectVehicle,
    required VoidCallback onAddVehicle,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Vehicles',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...vehicles.map((v) {
                final isSelected = v.id == activeVehicle.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.surfaceElevated : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.whitePrimary : AppColors.surfaceCardBorder,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppColors.whitePrimary : AppColors.surfaceElevated,
                      ),
                      child: Icon(
                        Icons.directions_car_rounded,
                        color: isSelected ? AppColors.textDark : AppColors.whitePrimary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      v.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      '${v.registrationNumber} • ${v.currentOdometer.toInt()} km',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.whitePrimary, size: 22)
                        : null,
                    onTap: () {
                      onSelectVehicle(v);
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.whitePrimary,
                    side: const BorderSide(color: AppColors.surfaceElevatedBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    onAddVehicle();
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Another Vehicle', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showAddVehicleDialog({
    required BuildContext context,
    required Function(Vehicle) onAdd,
  }) {
    final nameController = TextEditingController(text: 'BMW M4 Competition');
    final regController = TextEditingController(text: 'MH02EK9999');
    final odoController = TextEditingController(text: '12400');
    String selectedFuel = 'Petrol';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Add Vehicle to Garage',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTextField('Car Name / Model', nameController, Icons.directions_car_outlined),
                  const SizedBox(height: 12),
                  _buildTextField('Registration Number (RC)', regController, Icons.badge_outlined),
                  const SizedBox(height: 12),
                  _buildTextField('Current Odometer (km)', odoController, Icons.speed_rounded, keyboardType: TextInputType.number),
                  const SizedBox(height: 14),
                  const Text('Fuel Type', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Petrol', 'Diesel', 'Electric', 'Hybrid'].map((fuel) {
                      final isSelected = selectedFuel == fuel;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(fuel),
                          selected: isSelected,
                          selectedColor: AppColors.whitePrimary,
                          backgroundColor: AppColors.surfaceElevated,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.textDark : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setModalState(() => selectedFuel = fuel),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.whitePrimary,
                        foregroundColor: AppColors.textDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        final odo = double.tryParse(odoController.text.trim()) ?? 10000.0;
                        final newVeh = Vehicle(
                          id: 'v_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameController.text.trim().isNotEmpty ? nameController.text.trim() : 'BMW M4 Competition',
                          make: 'BMW',
                          model: nameController.text.trim().isNotEmpty ? nameController.text.trim() : 'M4 Competition',
                          year: 2024,
                          registrationNumber: regController.text.trim().isNotEmpty ? regController.text.trim() : 'MH02EK9999',
                          currentOdometer: odo,
                          dailyKm: 25.0,
                          totalKm: odo,
                          fuelType: selectedFuel,
                          lastOilChangeDate: '10 Jan 2026',
                          lastOilChangeKm: odo > 3000 ? odo - 3000 : 0.0,
                          nextServiceDueDate: '10 Jul 2026',
                          nextServiceDueKm: odo + 7000,
                          tyrePressureFrontPsi: 33.0,
                          tyrePressureRearPsi: 36.0,
                          tyreCondition: 'Optimal',
                          batteryHealthPct: 95,
                          warrantyExpiryDate: '10 Jan 2028',
                          freeServiceTracking: 'Active',
                          rcNumber: regController.text.trim(),
                          insuranceExpiryDate: '15 Aug 2026',
                          insuranceDaysLeft: 140,
                          pucExpiryDate: '10 Dec 2026',
                          pucDaysLeft: 60,
                          drivingLicenceNumber: 'DL-042011002345',
                          drivingLicenceExpiry: '28 Feb 2030',
                          fastagBalance: 1500.0,
                        );
                        onAdd(newVeh);
                        Navigator.pop(context);
                      },
                      child: const Text('Add Vehicle', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        prefixIcon: Icon(icon, color: AppColors.whitePrimary, size: 20),
        filled: true,
        fillColor: AppColors.surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.surfaceElevatedBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.surfaceElevatedBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.whitePrimary, width: 1.5),
        ),
      ),
    );
  }
}
