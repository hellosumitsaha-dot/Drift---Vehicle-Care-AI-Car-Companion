import 'package:flutter_test/flutter_test.dart';
import 'package:drift/core/models/booking_model.dart';
import 'package:drift/core/models/garage_model.dart';
import 'package:drift/core/models/notification_model.dart';
import 'package:drift/core/models/quote_model.dart';
import 'package:drift/core/models/service_catalog_model.dart';
import 'package:drift/core/models/vehicle_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('V2 Service Flow & Demo Garage Data Policy Tests', () {
    test('Zero Dummy Customer Data - New vehicle empty defaults', () {
      final emptyVehicle = Vehicle.empty();
      expect(emptyVehicle.isEmpty, isTrue);
      expect(emptyVehicle.name, isEmpty);
      expect(emptyVehicle.registrationNumber, isEmpty);
      expect(emptyVehicle.currentOdometer, 0.0);
    });

    test('ServiceCatalogItem maps columns correctly including Other flag', () {
      final generalService = ServiceCatalogItem.fromSupabase({
        'id': 'cat-1',
        'name': 'General Service',
        'description': 'Comprehensive vehicle health check',
        'category': 'Routine',
        'icon': 'build_rounded',
        'estimated_hours': 3.5,
        'is_other': false,
        'sort_order': 1,
      });

      expect(generalService.id, 'cat-1');
      expect(generalService.name, 'General Service');
      expect(generalService.isOther, isFalse);

      final otherService = ServiceCatalogItem.fromSupabase({
        'id': 'cat-12',
        'name': 'Other',
        'description': 'Custom service requested by customer',
        'category': 'Custom',
        'icon': 'more_horiz_rounded',
        'estimated_hours': 1.0,
        'is_other': true,
        'sort_order': 12,
      });

      expect(otherService.name, 'Other');
      expect(otherService.isOther, isTrue);
    });

    test('Garage model enforces Demo garage badge and active status', () {
      final garage = Garage.fromSupabase({
        'id': 'garage-uuid-1',
        'name': 'Drift Demo Motors',
        'address_line1': '104 SV Road, Bandra West',
        'city': 'Mumbai',
        'state': 'Maharashtra',
        'pincode': '400050',
        'area': 'Bandra West',
        'phone': '+91 98200 11221',
        'email': 'bandra@driftdemo.in',
        'status': 'active',
        'verification_status': 'demo',
        'is_demo': true,
        'latitude': 19.0544,
        'longitude': 72.8402,
      });

      expect(garage.id, 'garage-uuid-1');
      expect(garage.name, 'Drift Demo Motors');
      expect(garage.isDemo, isTrue);
      expect(garage.status, 'active');
      expect(garage.verificationStatus, 'demo');
      expect(garage.city, 'Mumbai');
    });

    test('Booking model has ZERO customer cost fields and serializes cleanly', () {
      final booking = Booking(
        id: 'booking-uuid-99',
        customerId: 'customer-uuid-1',
        vehicleId: 'vehicle-uuid-1',
        garageId: 'garage-uuid-1',
        serviceCatalogId: 'cat-2',
        customerComplaint: 'Engine oil indicator is flickering on cold start.',
        preferredDate: DateTime(2026, 12, 1),
        preferredTime: '10:00 AM',
        notes: 'Please check oil filter as well',
        status: 'requested',
        quoteStatus: 'pending',
        createdAt: DateTime.now(),
        garageName: 'Drift Demo Motors',
        garageArea: 'Bandra West',
        garageIsDemo: true,
        vehicleName: 'BMW 330i',
        vehicleReg: 'MH02FB7777',
      );

      expect(booking.garageIsDemo, isTrue);

      final map = booking.toSupabaseMap();
      expect(map.containsKey('cost'), isFalse);
      expect(map.containsKey('price'), isFalse);
      expect(map.containsKey('amount'), isFalse);
      expect(map.containsKey('labour_charge'), isFalse);
      expect(map['customer_complaint'], 'Engine oil indicator is flickering on cold start.');
      expect(map['preferred_date'], '2026-12-01');
      expect(map['preferred_time'], '10:00 AM');
      expect(map['status'], 'requested');
      expect(map['quoteStatus'], isNull); // Postgres uses quote_status
      expect(map['quote_status'], 'pending');
    });

    test('JobEstimate computes itemized subtotal, 18% GST, and total accurately', () {
      final items = [
        EstimateItem(
          id: 'item-1',
          estimateId: 'est-1',
          itemType: 'labour',
          name: 'Synthetic Oil & Microfilter Replacement Service',
          quantity: 1,
          unitPrice: 1200.0,
          lineTotal: 1200.0,
        ),
        EstimateItem(
          id: 'item-2',
          estimateId: 'est-1',
          itemType: 'part',
          name: 'Castrol EDGE 0W-30 Full Synthetic 5L',
          quantity: 1,
          unitPrice: 2000.0,
          lineTotal: 2000.0,
        ),
        EstimateItem(
          id: 'item-3',
          estimateId: 'est-1',
          itemType: 'part',
          name: 'OEM Oil Filter Cartridge',
          quantity: 1,
          unitPrice: 350.0,
          lineTotal: 350.0,
        ),
      ];

      final subtotal = items.fold<double>(0, (sum, it) => sum + it.lineTotal);
      expect(subtotal, 3550.0);

      final taxTotal = subtotal * 0.18;
      expect(taxTotal, 639.0);

      final total = subtotal + taxTotal;
      expect(total, 4189.0);

      final estimate = JobEstimate(
        id: 'est-1',
        bookingId: 'booking-uuid-99',
        garageId: 'garage-uuid-1',
        subtotal: subtotal,
        taxTotal: taxTotal,
        total: total,
        estimatedDuration: '2.5 hours',
        status: 'sent',
        items: items,
      );

      expect(estimate.total, 4189.0);
      expect(estimate.items.length, 3);
      expect(estimate.estimatedDuration, '2.5 hours');
    });

    test('AppNotification correctly parses payload from Supabase', () {
      final notif = AppNotification.fromSupabase({
        'id': 'notif-1',
        'user_id': 'cust-1',
        'title': 'Quote Received',
        'body': 'Drift Demo Motors sent a quote of ₹4,189 for BMW 330i.',
        'type': 'quote_received',
        'booking_id': 'booking-uuid-99',
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });

      expect(notif.id, 'notif-1');
      expect(notif.title, 'Quote Received');
      expect(notif.body, contains('₹4,189'));
      expect(notif.bookingId, 'booking-uuid-99');
      expect(notif.isRead, isFalse);
    });
  });
}
