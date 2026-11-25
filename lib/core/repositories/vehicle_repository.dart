import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';

abstract class VehicleRepository {
  Future<List<Vehicle>> fetchVehicles({bool includeArchived = false});
  Future<Vehicle?> getVehicle(String id);
  Future<Vehicle> createVehicle(Vehicle vehicle);
  Future<Vehicle> updateVehicle(Vehicle vehicle);
  Future<void> archiveVehicle(String id);
  Future<String?> getActiveVehicleId();
  Future<void> setActiveVehicleId(String id);
}

class SupabaseVehicleRepository implements VehicleRepository {
  final SupabaseClient? _customClient;
  static const String _keyActiveVehicleId = 'drift_active_vehicle_id';
  static const String _keyVehiclePrefix = 'drift_vehicle_';

  SupabaseVehicleRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  String? get _currentUserId => _client.auth.currentUser?.id;
  String? get _currentUserEmail => _client.auth.currentUser?.email;

  @override
  Future<List<Vehicle>> fetchVehicles({bool includeArchived = false}) async {
    final uid = _currentUserId;
    final List<Vehicle> vehicles = [];

    if (uid != null) {
      try {
        var query = _client.from('vehicles').select().eq('user_id', uid);
        if (!includeArchived) {
          query = query.isFilter('archived_at', null);
        }
        final List<dynamic> rows = await query.order('created_at', ascending: true);
        for (final row in rows) {
          vehicles.add(Vehicle.fromSupabase(row as Map<String, dynamic>));
        }

        // Cache the primary vehicle for offline support
        if (vehicles.isNotEmpty && _currentUserEmail != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            '$_keyVehiclePrefix${_currentUserEmail!.toLowerCase()}',
            jsonEncode(vehicles.first.toMap()),
          );
        }
        return vehicles;
      } catch (e) {
        debugPrint('SupabaseVehicleRepository fetchVehicles error: $e');
      }
    }

    // Fallback to local cache if offline or unauthenticated
    final prefs = await SharedPreferences.getInstance();
    final email = _currentUserEmail ?? prefs.getString('drift_user_email');
    if (email != null) {
      final cached = prefs.getString('$_keyVehiclePrefix${email.toLowerCase()}');
      if (cached != null) {
        try {
          vehicles.add(Vehicle.fromMap(jsonDecode(cached) as Map<String, dynamic>));
        } catch (_) {}
      }
    }

    return vehicles;
  }

  @override
  Future<Vehicle?> getVehicle(String id) async {
    final uid = _currentUserId;
    if (uid != null) {
      try {
        final row = await _client
            .from('vehicles')
            .select()
            .eq('id', id)
            .eq('user_id', uid)
            .maybeSingle();

        if (row != null) {
          return Vehicle.fromSupabase(row);
        }
      } catch (e) {
        debugPrint('SupabaseVehicleRepository getVehicle error: $e');
      }
    }

    final all = await fetchVehicles(includeArchived: true);
    for (final v in all) {
      if (v.id == id) return v;
    }
    return null;
  }

  @override
  Future<Vehicle> createVehicle(Vehicle vehicle) async {
    final uid = _currentUserId;
    if (uid == null) {
      throw StateError('Cannot create vehicle: No authenticated user.');
    }

    final map = vehicle.toSupabaseMap(uid);
    // Remove client-generated temporary id so Postgres generates gen_random_uuid()
    map.remove('id');

    try {
      final row = await _client.from('vehicles').insert(map).select().single();
      final created = Vehicle.fromSupabase(row);

      // Cache locally
      await setActiveVehicleId(created.id);
      final prefs = await SharedPreferences.getInstance();
      if (_currentUserEmail != null) {
        await prefs.setString(
          '$_keyVehiclePrefix${_currentUserEmail!.toLowerCase()}',
          jsonEncode(created.toMap()),
        );
      }
      return created;
    } catch (e) {
      debugPrint('SupabaseVehicleRepository createVehicle error: $e');
      rethrow;
    }
  }

  @override
  Future<Vehicle> updateVehicle(Vehicle vehicle) async {
    final uid = _currentUserId;
    if (uid == null) {
      throw StateError('Cannot update vehicle: No authenticated user.');
    }

    final map = vehicle.toSupabaseMap(uid);
    map.remove('id'); // Do not update primary key

    try {
      final row = await _client
          .from('vehicles')
          .update(map)
          .eq('id', vehicle.id)
          .eq('user_id', uid)
          .select()
          .single();

      final updated = Vehicle.fromSupabase(row);

      final prefs = await SharedPreferences.getInstance();
      if (_currentUserEmail != null) {
        await prefs.setString(
          '$_keyVehiclePrefix${_currentUserEmail!.toLowerCase()}',
          jsonEncode(updated.toMap()),
        );
      }
      return updated;
    } catch (e) {
      debugPrint('SupabaseVehicleRepository updateVehicle error: $e');
      rethrow;
    }
  }

  @override
  Future<void> archiveVehicle(String id) async {
    final uid = _currentUserId;
    if (uid == null) {
      throw StateError('Cannot archive vehicle: No authenticated user.');
    }

    try {
      await _client
          .from('vehicles')
          .update({'archived_at': DateTime.now().toIso8601String()})
          .eq('id', id)
          .eq('user_id', uid);

      // If this was the active vehicle, reset active vehicle id
      final activeId = await getActiveVehicleId();
      if (activeId == id) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_keyActiveVehicleId);
      }
    } catch (e) {
      debugPrint('SupabaseVehicleRepository archiveVehicle error: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getActiveVehicleId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveVehicleId);
  }

  @override
  Future<void> setActiveVehicleId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyActiveVehicleId, id);
  }
}
