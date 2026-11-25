import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';

abstract class AuthRepository {
  User? get currentUser;
  String? get currentUserId;
  String? get currentUserEmail;
  Future<bool> isSignedIn();
  Future<Owner?> fetchProfile();
  Future<Owner> updateProfile(Owner owner);
  Future<String> getUserRole();
  Future<void> setUserRole(String role);
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient? _customClient;

  SupabaseAuthRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  @override
  User? get currentUser => _client.auth.currentUser;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  String? get currentUserEmail => _client.auth.currentUser?.email;

  @override
  Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final wasSignedOut = prefs.getBool('drift_explicitly_signed_out') ?? false;
    if (wasSignedOut) return false;

    if (_client.auth.currentSession != null) return true;
    return prefs.getBool('drift_is_signed_in') ?? false;
  }

  @override
  Future<Owner?> fetchProfile() async {
    final uid = currentUserId;
    final email = currentUserEmail;
    final prefs = await SharedPreferences.getInstance();

    if (uid != null) {
      try {
        final data = await _client
            .from('profiles')
            .select()
            .eq('id', uid)
            .maybeSingle();

        if (data != null) {
          final owner = Owner.fromSupabase(data);
          if (email != null) {
            await prefs.setString('drift_owner_${email.toLowerCase()}', jsonEncode(owner.toMap()));
          }
          return owner;
        }
      } catch (e) {
        debugPrint('SupabaseAuthRepository fetchProfile error: $e');
      }
    }

    // Fallback to cache
    if (email != null) {
      final cached = prefs.getString('drift_owner_${email.toLowerCase()}');
      if (cached != null) {
        try {
          return Owner.fromMap(jsonDecode(cached) as Map<String, dynamic>);
        } catch (_) {}
      }
    }
    return null;
  }

  @override
  Future<Owner> updateProfile(Owner owner) async {
    final uid = currentUserId ?? owner.id;
    final email = (currentUserEmail ?? owner.email).toLowerCase().trim();

    if (uid != null) {
      try {
        final map = owner.toSupabaseMap();
        map['id'] = uid;
        map['email'] = email;
        await _client.from('profiles').upsert(map);
      } catch (e) {
        debugPrint('SupabaseAuthRepository updateProfile cloud error: $e');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('drift_owner_$email', jsonEncode(owner.toMap()));
    return owner;
  }

  @override
  Future<String> getUserRole() async {
    final uid = currentUserId;
    if (uid == null) return 'customer';

    try {
      final res = await _client
          .from('user_roles')
          .select('role')
          .eq('user_id', uid)
          .eq('is_active', true)
          .maybeSingle();

      if (res != null && res['role'] != null) {
        return res['role'].toString();
      }

      // Default role provision
      await _client.from('user_roles').insert({
        'user_id': uid,
        'role': 'customer',
        'is_active': true,
      });
    } catch (e) {
      debugPrint('SupabaseAuthRepository getUserRole notice: $e');
    }
    return 'customer';
  }

  @override
  Future<void> setUserRole(String role) async {
    final uid = currentUserId;
    if (uid == null) return;

    try {
      await _client.from('user_roles').upsert({
        'user_id': uid,
        'role': role,
        'is_active': true,
      }, onConflict: 'user_id,role');
    } catch (e) {
      debugPrint('SupabaseAuthRepository setUserRole notice: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (_) {}

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('drift_is_signed_in', false);
    await prefs.setBool('drift_explicitly_signed_out', true);
    await prefs.remove('drift_user_email');
    await prefs.remove('drift_user_name');
    await prefs.remove('drift_active_vehicle_id');
  }
}
