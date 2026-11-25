import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServiceBooking {
  final String id;
  final String vehicleId;
  final String garageId;
  final String serviceCategory;
  final DateTime bookingDate;
  final String timeSlot;
  final String status;
  final String? notes;
  final double? estimatedCost;

  ServiceBooking({
    required this.id,
    required this.vehicleId,
    required this.garageId,
    required this.serviceCategory,
    required this.bookingDate,
    required this.timeSlot,
    this.status = 'Pending',
    this.notes,
    this.estimatedCost,
  });

  factory ServiceBooking.fromMap(Map<String, dynamic> map) {
    return ServiceBooking(
      id: map['id']?.toString() ?? '',
      vehicleId: map['vehicle_id']?.toString() ?? '',
      garageId: map['garage_id']?.toString() ?? '',
      serviceCategory: map['service_category']?.toString() ?? 'General Service',
      bookingDate: DateTime.tryParse(map['booking_date']?.toString() ?? '') ?? DateTime.now(),
      timeSlot: map['time_slot']?.toString() ?? '10:00 AM',
      status: map['status']?.toString() ?? 'Pending',
      notes: map['notes']?.toString(),
      estimatedCost: (map['estimated_cost'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'garage_id': garageId,
      'service_category': serviceCategory,
      'booking_date': bookingDate.toIso8601String().split('T').first,
      'time_slot': timeSlot,
      'status': status,
      'notes': notes,
      'estimated_cost': estimatedCost,
    };
  }
}

abstract class BookingRepository {
  Future<List<ServiceBooking>> fetchBookings({String? vehicleId});
  Future<ServiceBooking> createBooking(ServiceBooking booking);
  Future<void> cancelBooking(String bookingId);
}

class SupabaseBookingRepository implements BookingRepository {
  final SupabaseClient? _customClient;

  SupabaseBookingRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<ServiceBooking>> fetchBookings({String? vehicleId}) async {
    try {
      var req = _client.from('service_bookings').select();
      if (vehicleId != null) {
        req = req.eq('vehicle_id', vehicleId);
      }
      final List<dynamic> rows = await req.order('booking_date', ascending: true);
      return rows.map((r) => ServiceBooking.fromMap(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseBookingRepository fetchBookings notice: $e');
      return [];
    }
  }

  @override
  Future<ServiceBooking> createBooking(ServiceBooking booking) async {
    try {
      final map = booking.toMap();
      map.remove('id');
      final row = await _client.from('service_bookings').insert(map).select().single();
      return ServiceBooking.fromMap(row);
    } catch (e) {
      debugPrint('SupabaseBookingRepository createBooking notice: $e');
      return booking;
    }
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    try {
      await _client
          .from('service_bookings')
          .update({'status': 'Cancelled'})
          .eq('id', bookingId);
    } catch (e) {
      debugPrint('SupabaseBookingRepository cancelBooking notice: $e');
    }
  }
}
