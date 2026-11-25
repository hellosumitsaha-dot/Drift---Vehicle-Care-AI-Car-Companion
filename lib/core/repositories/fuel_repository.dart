import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';

abstract class FuelRepository {
  Future<List<FuelRecord>> fetchFuelRecords(String vehicleId);
  Future<FuelRecord> addFuelRecord(String vehicleId, FuelRecord record);
  Future<void> deleteFuelRecord(String id);
}

class SupabaseFuelRepository implements FuelRepository {
  final SupabaseClient? _customClient;

  SupabaseFuelRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<FuelRecord>> fetchFuelRecords(String vehicleId) async {
    try {
      final List<dynamic> rows = await _client
          .from('fuel_records')
          .select()
          .eq('vehicle_id', vehicleId)
          .order('fill_date', ascending: false);

      return rows.map((r) => FuelRecord.fromSupabase(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseFuelRepository fetchFuelRecords error: $e');
      return [];
    }
  }

  @override
  Future<FuelRecord> addFuelRecord(String vehicleId, FuelRecord record) async {
    try {
      final map = record.toSupabaseMap(vehicleId);
      map.remove('id'); // Let Postgres generate UUID

      final row = await _client
          .from('fuel_records')
          .insert(map)
          .select()
          .single();

      return FuelRecord.fromSupabase(row);
    } catch (e) {
      debugPrint('SupabaseFuelRepository addFuelRecord error: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteFuelRecord(String id) async {
    try {
      await _client.from('fuel_records').delete().eq('id', id);
    } catch (e) {
      debugPrint('SupabaseFuelRepository deleteFuelRecord error: $e');
      rethrow;
    }
  }
}
