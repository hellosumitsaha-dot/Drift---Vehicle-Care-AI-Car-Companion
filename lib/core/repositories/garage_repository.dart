import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Garage {
  final String id;
  final String name;
  final String address;
  final String city;
  final double rating;
  final int totalReviews;
  final String? phoneNumber;
  final List<String> specializations;
  final bool isVerified;

  Garage({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.rating = 4.8,
    this.totalReviews = 0,
    this.phoneNumber,
    this.specializations = const [],
    this.isVerified = true,
  });

  factory Garage.fromMap(Map<String, dynamic> map) {
    return Garage(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Authorized Drift Garage',
      address: map['address']?.toString() ?? '',
      city: map['city']?.toString() ?? 'Mumbai',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      totalReviews: (map['total_reviews'] as num?)?.toInt() ?? 0,
      phoneNumber: map['phone_number']?.toString(),
      specializations: (map['specializations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isVerified: map['is_verified'] ?? true,
    );
  }
}

abstract class GarageRepository {
  Future<List<Garage>> searchGarages({String? query, String? city});
  Future<Garage?> getGarageById(String id);
}

class SupabaseGarageRepository implements GarageRepository {
  final SupabaseClient? _customClient;

  SupabaseGarageRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  Future<List<Garage>> searchGarages({String? query, String? city}) async {
    try {
      var req = _client.from('garages').select();
      if (city != null && city.isNotEmpty) {
        req = req.eq('city', city);
      }
      if (query != null && query.isNotEmpty) {
        req = req.ilike('name', '%$query%');
      }
      final List<dynamic> rows = await req;
      return rows.map((r) => Garage.fromMap(r as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SupabaseGarageRepository searchGarages (preview fallback): $e');
      // Graceful fallback for Phase 2 before garages table is provisioned in Phase 3
      return [
        Garage(
          id: 'gar_001',
          name: 'Infinity BMW Service Hub',
          address: 'Worli Sea Face, Mumbai',
          city: 'Mumbai',
          rating: 4.9,
          totalReviews: 128,
          specializations: ['German Performance', 'Bespoke Detailing', 'Brakes & Suspension'],
        ),
        Garage(
          id: 'gar_002',
          name: 'Navnit Motors Workshop',
          address: 'Andheri East, Mumbai',
          city: 'Mumbai',
          rating: 4.8,
          totalReviews: 94,
          specializations: ['Routine Maintenance', 'Engine Diagnostics', 'AC Service'],
        ),
      ];
    }
  }

  @override
  Future<Garage?> getGarageById(String id) async {
    try {
      final row = await _client.from('garages').select().eq('id', id).maybeSingle();
      if (row != null) return Garage.fromMap(row);
    } catch (e) {
      debugPrint('SupabaseGarageRepository getGarageById notice: $e');
    }
    final all = await searchGarages();
    for (final g in all) {
      if (g.id == id) return g;
    }
    return null;
  }
}
