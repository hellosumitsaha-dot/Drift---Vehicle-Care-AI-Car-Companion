import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking_model.dart';
import '../models/quote_model.dart';

abstract class BookingRepository {
  Future<Booking> createServiceRequest(Booking request);
  Future<List<Booking>> fetchCustomerBookings(String customerId);
  Future<List<Booking>> fetchGarageBookings(String garageId);
  Future<Booking?> getBookingDetails(String bookingId);
  Future<void> submitGarageQuote(JobEstimate estimate, List<EstimateItem> items);
  Future<void> approveQuote(String bookingId, String estimateId);
  Future<void> rejectQuote(String bookingId, String estimateId, String reason);
  Future<void> requestQuoteChanges(String bookingId, String estimateId, String feedback);
}

class SupabaseBookingRepository implements BookingRepository {
  final SupabaseClient? _customClient;

  SupabaseBookingRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<Booking> createServiceRequest(Booking request) async {
    try {
      final map = request.toSupabaseMap();
      map.remove('id');

      final row = await _client.from('bookings').insert(map).select('''
        *,
        garages (name, area),
        vehicles (name, registration_number),
        service_catalog (name)
      ''').single();

      final created = Booking.fromSupabase(row);

      // Create notification for garage owner or demo notification
      try {
        final garage = await _client.from('garages').select('owner_id, name').eq('id', request.garageId).maybeSingle();
        final ownerId = garage?['owner_id']?.toString() ?? request.customerId;
        await _client.from('notifications').insert({
          'user_id': ownerId,
          'title': 'New Service Request',
          'body': 'New request for ${created.vehicleName ?? 'Vehicle'} — ${created.serviceName ?? 'Service'}',
          'type': 'new_request',
          'booking_id': created.id,
        });
      } catch (e) {
        debugPrint('Create notification notice: $e');
      }

      return created;
    } catch (e) {
      debugPrint('SupabaseBookingRepository createServiceRequest error: $e');
      rethrow;
    }
  }

  @override
  Future<List<Booking>> fetchCustomerBookings(String customerId) async {
    try {
      final List<dynamic> rows = await _client
          .from('bookings')
          .select('''
            *,
            garages (name, area),
            vehicles (name, registration_number),
            service_catalog (name)
          ''')
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);

      final List<Booking> list = [];
      for (final r in rows) {
        final row = r as Map<String, dynamic>;
        final bookingId = row['id'].toString();

        // Fetch active estimate if available
        JobEstimate? estimate;
        try {
          final estRow = await _client
              .from('job_estimates')
              .select()
              .eq('booking_id', bookingId)
              .order('version', ascending: false)
              .maybeSingle();

          if (estRow != null) {
            final List<dynamic> itemRows = await _client
                .from('estimate_items')
                .select()
                .eq('estimate_id', estRow['id']);

            final items = itemRows.map((it) => EstimateItem.fromSupabase(it as Map<String, dynamic>)).toList();
            estimate = JobEstimate.fromSupabase(estRow, items);
          }
        } catch (_) {}

        list.add(Booking.fromSupabase(row, estimate: estimate));
      }

      return list;
    } catch (e) {
      debugPrint('SupabaseBookingRepository fetchCustomerBookings error: $e');
      return [];
    }
  }

  @override
  Future<List<Booking>> fetchGarageBookings(String garageId) async {
    try {
      final List<dynamic> rows = await _client
          .from('bookings')
          .select('''
            *,
            garages (name, area),
            vehicles (name, registration_number),
            service_catalog (name)
          ''')
          .eq('garage_id', garageId)
          .order('created_at', ascending: false);

      return rows.map((r) => Booking.fromSupabase(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseBookingRepository fetchGarageBookings error: $e');
      return [];
    }
  }

  @override
  Future<Booking?> getBookingDetails(String bookingId) async {
    try {
      final row = await _client
          .from('bookings')
          .select('''
            *,
            garages (name, area),
            vehicles (name, registration_number),
            service_catalog (name)
          ''')
          .eq('id', bookingId)
          .maybeSingle();

      if (row == null) return null;

      JobEstimate? estimate;
      final estRow = await _client
          .from('job_estimates')
          .select()
          .eq('booking_id', bookingId)
          .order('version', ascending: false)
          .maybeSingle();

      if (estRow != null) {
        final List<dynamic> itemRows = await _client
            .from('estimate_items')
            .select()
            .eq('estimate_id', estRow['id']);

        final items = itemRows.map((it) => EstimateItem.fromSupabase(it as Map<String, dynamic>)).toList();
        estimate = JobEstimate.fromSupabase(estRow, items);
      }

      return Booking.fromSupabase(row, estimate: estimate);
    } catch (e) {
      debugPrint('SupabaseBookingRepository getBookingDetails error: $e');
      return null;
    }
  }

  @override
  Future<void> submitGarageQuote(JobEstimate estimate, List<EstimateItem> items) async {
    try {
      final estMap = estimate.toSupabaseMap();
      estMap.remove('id');
      estMap['status'] = 'sent';
      estMap['sent_at'] = DateTime.now().toIso8601String();

      final createdEst = await _client.from('job_estimates').insert(estMap).select().single();
      final estId = createdEst['id'].toString();

      // Insert line items
      for (final it in items) {
        final itMap = it.toSupabaseMap(estId);
        itMap.remove('id');
        await _client.from('estimate_items').insert(itMap);
      }

      // Update booking status
      await _client.from('bookings').update({
        'status': 'quoted',
        'quote_status': 'sent',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', estimate.bookingId);

      // Notify customer
      final bRow = await _client.from('bookings').select('customer_id, vehicles(name), garages(name)').eq('id', estimate.bookingId).single();
      final custId = bRow['customer_id']?.toString();
      final garageName = (bRow['garages'] as Map<String, dynamic>?)?['name']?.toString() ?? 'Garage';
      final vehName = (bRow['vehicles'] as Map<String, dynamic>?)?['name']?.toString() ?? 'your vehicle';

      if (custId != null) {
        await _client.from('notifications').insert({
          'user_id': custId,
          'title': 'Quote Received',
          'body': '$garageName sent a quote of ₹${estimate.total.toStringAsFixed(0)} for $vehName.',
          'type': 'quote_received',
          'booking_id': estimate.bookingId,
        });
      }
    } catch (e) {
      debugPrint('SupabaseBookingRepository submitGarageQuote error: $e');
      rethrow;
    }
  }

  @override
  Future<void> approveQuote(String bookingId, String estimateId) async {
    try {
      final now = DateTime.now().toIso8601String();
      await _client.from('bookings').update({
        'status': 'confirmed',
        'quote_status': 'approved',
        'updated_at': now,
      }).eq('id', bookingId);

      await _client.from('job_estimates').update({
        'status': 'approved',
        'approved_at': now,
        'updated_at': now,
      }).eq('id', estimateId);

      // Notify garage
      final bRow = await _client.from('bookings').select('garage_id, vehicles(name)').eq('id', bookingId).single();
      final garageId = bRow['garage_id']?.toString();
      final vehName = (bRow['vehicles'] as Map<String, dynamic>?)?['name']?.toString() ?? 'Vehicle';
      if (garageId != null) {
        final gRow = await _client.from('garages').select('owner_id').eq('id', garageId).maybeSingle();
        final ownerId = gRow?['owner_id']?.toString();
        if (ownerId != null) {
          await _client.from('notifications').insert({
            'user_id': ownerId,
            'title': 'Quote Approved',
            'body': 'Customer approved quote for $vehName. Booking is confirmed.',
            'type': 'quote_approved',
            'booking_id': bookingId,
          });
        }
      }
    } catch (e) {
      debugPrint('SupabaseBookingRepository approveQuote error: $e');
      rethrow;
    }
  }

  @override
  Future<void> rejectQuote(String bookingId, String estimateId, String reason) async {
    try {
      final now = DateTime.now().toIso8601String();
      await _client.from('bookings').update({
        'quote_status': 'rejected',
        'rejection_reason': reason,
        'updated_at': now,
      }).eq('id', bookingId);

      await _client.from('job_estimates').update({
        'status': 'rejected',
        'updated_at': now,
      }).eq('id', estimateId);
    } catch (e) {
      debugPrint('SupabaseBookingRepository rejectQuote error: $e');
      rethrow;
    }
  }

  @override
  Future<void> requestQuoteChanges(String bookingId, String estimateId, String feedback) async {
    try {
      final now = DateTime.now().toIso8601String();
      await _client.from('bookings').update({
        'quote_status': 'revised',
        'notes': feedback,
        'updated_at': now,
      }).eq('id', bookingId);

      await _client.from('job_estimates').update({
        'status': 'revised',
        'notes': feedback,
        'updated_at': now,
      }).eq('id', estimateId);
    } catch (e) {
      debugPrint('SupabaseBookingRepository requestQuoteChanges error: $e');
      rethrow;
    }
  }
}
