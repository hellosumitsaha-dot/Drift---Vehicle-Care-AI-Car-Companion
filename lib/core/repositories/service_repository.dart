import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';

abstract class ServiceRepository {
  Future<List<ServiceRecord>> fetchServices(String vehicleId);
  Future<ServiceRecord> addService(String vehicleId, ServiceRecord record);
  Future<void> deleteService(String id);
}

class SupabaseServiceRepository implements ServiceRepository {
  final SupabaseClient? _customClient;

  SupabaseServiceRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<ServiceRecord>> fetchServices(String vehicleId) async {
    try {
      final List<dynamic> rows = await _client
          .from('service_records')
          .select()
          .eq('vehicle_id', vehicleId)
          .order('service_date', ascending: false);

      return rows.map((r) => ServiceRecord.fromSupabase(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseServiceRepository fetchServices error: $e');
      return [];
    }
  }

  @override
  Future<ServiceRecord> addService(String vehicleId, ServiceRecord record) async {
    try {
      final map = record.toSupabaseMap(vehicleId);
      map.remove('id'); // Let Postgres generate UUID

      final row = await _client
          .from('service_records')
          .insert(map)
          .select()
          .single();

      return ServiceRecord.fromSupabase(row);
    } catch (e) {
      debugPrint('SupabaseServiceRepository addService error: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteService(String id) async {
    try {
      await _client.from('service_records').delete().eq('id', id);
    } catch (e) {
      debugPrint('SupabaseServiceRepository deleteService error: $e');
      rethrow;
    }
  }
}
