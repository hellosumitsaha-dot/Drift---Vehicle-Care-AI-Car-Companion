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
