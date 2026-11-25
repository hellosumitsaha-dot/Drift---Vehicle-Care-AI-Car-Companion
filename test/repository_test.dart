import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/core/repositories/vehicle_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Vehicle Model & Supabase Serialization Tests', () {
    test('Vehicle.fromSupabase maps all columns correctly', () {
      final now = DateTime.now();
      final row = {
        'id': 'd290f1ee-6c54-4b01-90e6-d701748f0851',
        'user_id': 'a100f1ee-6c54-4b01-90e6-d701748f0851',
        'name': 'BMW M340i xDrive LCI',
        'manufacturer': 'BMW',
        'model_name': 'M340i xDrive',
        'registration_number': 'MH02FB7777',
        'manufacturing_year': 2024,
        'current_odometer_km': 18450,
        'fuel_type': 'Petrol',
        'transmission': 'Automatic',
        'vin': 'WBA33AY08R1234567',
        'engine_number': 'B58B30O1',
        'variant': 'M Sport',
        'color': 'Dravit Grey Metallic',
        'archived_at': now.toIso8601String(),
        'image_url': 'https://images.unsplash.com/photo-car',
      };

      final vehicle = Vehicle.fromSupabase(row);

      expect(vehicle.id, 'd290f1ee-6c54-4b01-90e6-d701748f0851');
      expect(vehicle.userId, 'a100f1ee-6c54-4b01-90e6-d701748f0851');
      expect(vehicle.name, 'BMW M340i xDrive LCI');
      expect(vehicle.make, 'BMW');
      expect(vehicle.model, 'M340i xDrive');
      expect(vehicle.registrationNumber, 'MH02FB7777');
      expect(vehicle.year, 2024);
      expect(vehicle.currentOdometer, 18450.0);
      expect(vehicle.fuelType, 'Petrol');
      expect(vehicle.transmission, 'Automatic');
      expect(vehicle.vin, 'WBA33AY08R1234567');
      expect(vehicle.engineNumber, 'B58B30O1');
      expect(vehicle.variant, 'M Sport');
      expect(vehicle.color, 'Dravit Grey Metallic');
      expect(vehicle.isArchived, isTrue);
      expect(vehicle.imageUrl, 'https://images.unsplash.com/photo-car');
    });

    test('Vehicle.toSupabaseMap produces correct Postgres payload', () {
      final vehicle = Vehicle(
        id: 'd290f1ee-6c54-4b01-90e6-d701748f0851',
        name: 'BMW M340i',
        make: 'BMW',
        model: 'M340i',
        year: 2024,
        registrationNumber: 'MH02FB7777',
        currentOdometer: 19000.0,
        dailyKm: 25.0,
        totalKm: 19000.0,
        vin: 'WBA33AY08R1234567',
        engineNumber: 'B58B30O1',
        variant: 'M Sport',
        color: 'Black Sapphire',
        lastOilChangeDate: '10 Jan 2026',
        lastOilChangeKm: 15000.0,
        nextServiceDueDate: '10 Jul 2026',
        nextServiceDueKm: 25000.0,
        tyrePressureFrontPsi: 33.0,
        tyrePressureRearPsi: 36.0,
        tyreCondition: 'Good',
        batteryHealthPct: 95,
        warrantyExpiryDate: '10 Jan 2028',
        freeServiceTracking: 'Active',
        rcNumber: 'MH02FB7777',
        insuranceExpiryDate: '14 Aug 2026',
        insuranceDaysLeft: 140,
        pucExpiryDate: '12 Dec 2026',
        pucDaysLeft: 60,
        drivingLicenceNumber: 'DL1234',
        drivingLicenceExpiry: '2030',
        fastagBalance: 1200.0,
      );

      final map = vehicle.toSupabaseMap('user_uuid_123');

      expect(map['user_id'], 'user_uuid_123');
      expect(map['name'], 'BMW M340i');
      expect(map['manufacturer'], 'BMW');
      expect(map['model_name'], 'M340i');
      expect(map['registration_number'], 'MH02FB7777');
      expect(map['current_odometer_km'], 19000);
      expect(map['vin'], 'WBA33AY08R1234567');
      expect(map['engine_number'], 'B58B30O1');
      expect(map['variant'], 'M Sport');
      expect(map['color'], 'Black Sapphire');
    });
  });

  group('ServiceRecord & FuelRecord Supabase Mapping Tests', () {
    test('ServiceRecord serialization round-trip', () {
      final row = {
        'id': 'srv_uuid_123',
        'vehicle_id': 'veh_uuid_456',
        'title': 'Brake Pad Replacement',
        'service_centre_name': 'Navnit Motors',
        'service_date': '2026-02-15',
        'odometer_km': 18000,
        'cost_amount': 7500.50,
        'service_category': 'Brakes',
        'notes': 'Front Brembo pads installed.',
      };

      final srv = ServiceRecord.fromSupabase(row);
      expect(srv.id, 'srv_uuid_123');
      expect(srv.vehicleId, 'veh_uuid_456');
      expect(srv.title, 'Brake Pad Replacement');
      expect(srv.costAmount, 7500.50);
      expect(srv.mileageKm, 18000.0);
      expect(srv.category, 'Brakes');

      final map = srv.toSupabaseMap('veh_uuid_456');
      expect(map['vehicle_id'], 'veh_uuid_456');
      expect(map['title'], 'Brake Pad Replacement');
      expect(map['cost_amount'], 7500.50);
      expect(map['service_category'], 'Brakes');
    });

    test('FuelRecord serialization round-trip', () {
      final row = {
        'id': 'fuel_uuid_123',
        'vehicle_id': 'veh_uuid_456',
        'fill_date': '2026-02-20',
        'fuel_station_name': 'Shell V-Power Bandra',
        'quantity_litres': 45.2,
        'price_per_litre': 105.5,
        'total_amount': 4768.6,
        'odometer_km': 18500,
        'notes': 'Full tank',
      };

      final fuel = FuelRecord.fromSupabase(row);
      expect(fuel.id, 'fuel_uuid_123');
      expect(fuel.vehicleId, 'veh_uuid_456');
      expect(fuel.fuelStation, 'Shell V-Power Bandra');
      expect(fuel.quantityLiters, 45.2);
      expect(fuel.totalCost, 4768.6);

      final map = fuel.toSupabaseMap('veh_uuid_456');
      expect(map['vehicle_id'], 'veh_uuid_456');
      expect(map['fuel_station_name'], 'Shell V-Power Bandra');
      expect(map['total_amount'], 4768.6);
    });

    test('Reminder serialization round-trip', () {
      final row = {
        'id': 'rem_uuid_123',
        'vehicle_id': 'veh_uuid_456',
        'title': 'PUC Certificate Renewal',
        'description': 'Visit emission testing center',
        'due_date': '2026-12-10',
        'due_time': '10:00 AM',
        'category': 'Legal',
        'is_completed': false,
      };

      final reminder = Reminder.fromSupabase(row);
      expect(reminder.id, 'rem_uuid_123');
      expect(reminder.vehicleId, 'veh_uuid_456');
      expect(reminder.title, 'PUC Certificate Renewal');
      expect(reminder.isCompleted, isFalse);

      final map = reminder.toSupabaseMap();
      expect(map['vehicle_id'], 'veh_uuid_456');
      expect(map['is_completed'], false);
    });
  });

  group('Multi-Vehicle Active Selection State Tests', () {
    test('setActiveVehicleId and getActiveVehicleId persist correctly', () async {
      final repo = SupabaseVehicleRepository();
      expect(await repo.getActiveVehicleId(), isNull);

      await repo.setActiveVehicleId('v_custom_999');
      expect(await repo.getActiveVehicleId(), 'v_custom_999');
    });
  });
}

