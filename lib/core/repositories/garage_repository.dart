import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/garage_model.dart';

abstract class GarageRepository {
  Future<List<Garage>> fetchGarages({String? area, String? search});
  Future<Garage?> getGarageById(String id);
}

class SupabaseGarageRepository implements GarageRepository {
  final SupabaseClient? _customClient;

  SupabaseGarageRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<Garage>> fetchGarages({String? area, String? search}) async {
    try {
      var query = _client.from('garages').select('''
        *,
        garage_services (
          service_catalog (
            name
          )
        )
      ''').eq('status', 'active');

      if (area != null && area.isNotEmpty && area != 'All') {
        query = query.eq('area', area);
      }
      if (search != null && search.isNotEmpty) {
        query = query.ilike('name', '%$search%');
      }

      final List<dynamic> rows = await query.order('name', ascending: true);
      final List<Garage> list = [];

      for (final r in rows) {
        final row = r as Map<String, dynamic>;
        final List<String> serviceNames = [];
        final gs = row['garage_services'] as List<dynamic>?;
        if (gs != null) {
          for (final item in gs) {
            final cat = item['service_catalog'] as Map<String, dynamic>?;
            if (cat != null && cat['name'] != null) {
              serviceNames.add(cat['name'].toString());
            }
          }
        }
        list.add(Garage.fromSupabase(row, serviceNames));
      }

      return list;
    } catch (e) {
      debugPrint('SupabaseGarageRepository fetchGarages error: $e');
      return [];
    }
  }

  @override
  Future<Garage?> getGarageById(String id) async {
    try {
      final row = await _client.from('garages').select('''
        *,
        garage_services (
          service_catalog (
            name
          )
        )
      ''').eq('id', id).maybeSingle();

      if (row != null) {
        final List<String> serviceNames = [];
        final gs = row['garage_services'] as List<dynamic>?;
        if (gs != null) {
          for (final item in gs) {
            final cat = item['service_catalog'] as Map<String, dynamic>?;
            if (cat != null && cat['name'] != null) {
              serviceNames.add(cat['name'].toString());
            }
          }
        }
        return Garage.fromSupabase(row, serviceNames);
      }
    } catch (e) {
      debugPrint('SupabaseGarageRepository getGarageById error: $e');
    }
    return null;
  }
}
