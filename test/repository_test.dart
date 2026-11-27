import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/core/repositories/vehicle_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Vehicle & Owner Zero Dummy Data Serialization Tests', () {
    test('Vehicle.fromSupabase maps real columns and leaves unset renewals empty', () {
      final now = DateTime.now();
      final row = {
        'id': 'd290f1ee-6c54-4b01-90e6-d701748f0851',
        'user_id': 'a100f1ee-6c54-4b01-90e6-d701748f0851',
        'name': 'Honda City ZX',
        'manufacturer': 'Honda',
        'model_name': 'City ZX',
        'registration_number': 'MH01AB1234',
        'manufacturing_year': 2024,
        'fuel_type': 'Petrol',
        'transmission': 'Automatic',
        'puc_expiry_date': null,
        'insurance_expiry_date': null,
        'archived_at': now.toIso8601String(),
      };

      final vehicle = Vehicle.fromSupabase(row);

      expect(vehicle.id, 'd290f1ee-6c54-4b01-90e6-d701748f0851');
      expect(vehicle.name, 'Honda City ZX');
      expect(vehicle.registrationNumber, 'MH01AB1234');
      expect(vehicle.fuelType, 'Petrol');
      expect(vehicle.pucExpiryDate, isEmpty);
      expect(vehicle.insuranceExpiryDate, isEmpty);
      expect(vehicle.pucDaysLeft, isNull);
      expect(vehicle.insuranceDaysLeft, isNull);
      expect(vehicle.isArchived, isTrue);
    });

    test('Owner.fromMap and Owner.fromSupabase have zero dummy fallback text', () {
      final emptyOwnerMap = Owner.fromMap({});
      expect(emptyOwnerMap.fullName, isEmpty);
      expect(emptyOwnerMap.email, isEmpty);
      expect(emptyOwnerMap.phone, isEmpty);
      expect(emptyOwnerMap.address, isEmpty);
      expect(emptyOwnerMap.dlExpiryDate, isEmpty);

      final emptyOwnerSupa = Owner.fromSupabase({});
      expect(emptyOwnerSupa.fullName, isEmpty);
      expect(emptyOwnerSupa.phone, isEmpty);
      expect(emptyOwnerSupa.address, isEmpty);
      expect(emptyOwnerSupa.dlExpiryDate, isEmpty);
    });

    test('Vehicle.toSupabaseMap persists manual PUC and Insurance dates cleanly', () {
      final vehicle = Vehicle(
        id: 'd290f1ee-6c54-4b01-90e6-d701748f0851',
        name: 'Honda City',
        make: 'Honda',
        model: 'City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
        pucExpiryDate: '2027-01-15',
        insuranceExpiryDate: '2027-06-30',
      );

      final map = vehicle.toSupabaseMap('user_uuid_123');

      expect(map['user_id'], 'user_uuid_123');
      expect(map['name'], 'Honda City');
      expect(map['puc_expiry_date'], '2027-01-15');
      expect(map['insurance_expiry_date'], '2027-06-30');
    });
  });

  group('ServiceRecord & Reminder Supabase Mapping Tests', () {
    test('ServiceRecord serialization round-trip stores repair session cost', () {
      final row = {
        'id': 'srv_uuid_123',
        'vehicle_id': 'veh_uuid_456',
        'title': 'Brake Pad Replacement',
        'service_centre_name': '',
        'service_date': '2026-11-15',
        'odometer_km': 0,
        'cost_amount': 3250.0,
        'service_category': 'Repair',
        'notes': 'Front brake pads changed',
      };

      final srv = ServiceRecord.fromSupabase(row);
      expect(srv.id, 'srv_uuid_123');
      expect(srv.vehicleId, 'veh_uuid_456');
      expect(srv.title, 'Brake Pad Replacement');
      expect(srv.costAmount, 3250.0);
      expect(srv.serviceDate, '2026-11-15');

      final map = srv.toSupabaseMap('veh_uuid_456');
      expect(map['vehicle_id'], 'veh_uuid_456');
      expect(map['title'], 'Brake Pad Replacement');
      expect(map['cost_amount'], 3250.0);
    });

    test('Reminder serialization round-trip stores customizable checkup', () {
      final row = {
        'id': 'rem_uuid_123',
        'vehicle_id': 'veh_uuid_456',
        'title': 'Clutch Plate Checkup',
        'description': 'Check pedal play and vibration',
        'due_date': '2026-12-10',
        'category': 'Repair',
        'is_completed': false,
      };

      final reminder = Reminder.fromSupabase(row);
      expect(reminder.id, 'rem_uuid_123');
      expect(reminder.vehicleId, 'veh_uuid_456');
      expect(reminder.title, 'Clutch Plate Checkup');
      expect(reminder.dueDate, '2026-12-10');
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
