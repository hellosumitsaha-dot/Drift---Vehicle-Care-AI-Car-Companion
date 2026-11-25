import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/service_catalog_model.dart';

abstract class ServiceCatalogRepository {
  Future<List<ServiceCatalogItem>> fetchCatalog();
}

class SupabaseServiceCatalogRepository implements ServiceCatalogRepository {
  final SupabaseClient? _customClient;

  SupabaseServiceCatalogRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<ServiceCatalogItem>> fetchCatalog() async {
    try {
      final List<dynamic> rows = await _client
          .from('service_catalog')
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);

      return rows.map((r) => ServiceCatalogItem.fromSupabase(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseServiceCatalogRepository fetchCatalog error: $e');
      return [];
    }
  }
}
