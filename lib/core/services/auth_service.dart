import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/reminder_repository.dart';
import '../repositories/service_repository.dart';
import '../repositories/vehicle_repository.dart';

/// Singleton Service managing:
/// 1. Supabase Initialization & Google Auth
/// 2. Session Persistence and Sign-Out Lockout
/// 3. Cloud-synced Owner Profile & Multi-Vehicle Data (with read cache)
class AuthService {
  static final AuthService instance = AuthService._internal();
  AuthService._internal();

  static const String supabaseUrl = 'https://fnncdxqxspplrcjerocd.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZubmNkeHF4c3BwbHJjamVyb2NkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTUyNDc4ODEsImV4cCI6MjExMDgyMzg4MX0.o9W2TmGRl3LcoogORxqN1Tu7A4c7mMh-9-hSSZdVUf0';
  static const String googleServerClientId =
      '282618914720-un0nl1jajourvis34phf2618tf932uc9.apps.googleusercontent.com';

  static const String _keyIsSignedIn = 'drift_is_signed_in';
  static const String _keyUserEmail = 'drift_user_email';
  static const String _keyUserName = 'drift_user_name';
  static const String _keyVehiclePrefix = 'drift_vehicle_';
  static const String _keyVehiclesListPrefix = 'drift_vehicles_list_';
  static const String _keyOwnerPrefix = 'drift_owner_';
  static const String _keyActiveVehicleId = 'drift_active_vehicle_id';
  static const String keyExplicitlySignedOut = 'drift_explicitly_signed_out';

  // Core repository instances
  late final AuthRepository authRepo = SupabaseAuthRepository();
  late final VehicleRepository vehicleRepo = SupabaseVehicleRepository();
  late final ServiceRepository serviceRepo = SupabaseServiceRepository();
  late final ReminderRepository reminderRepo = SupabaseReminderRepository();

  User? get currentUser {
    try {
      return Supabase.instance.client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Initialize Supabase and Google Sign In on app startup
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      debugPrint('AuthService: Supabase successfully initialized.');
    } catch (e) {
      debugPrint('AuthService: Supabase init error: $e');
    }

    try {
      await GoogleSignIn.instance.initialize(
        serverClientId: googleServerClientId,
      );
      debugPrint('AuthService: GoogleSignIn successfully initialized.');
    } catch (e) {
      debugPrint('AuthService: GoogleSignIn init error: $e');
    }
  }

  /// Checks if a user is currently signed in (Supabase session or local active flag)
  Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final wasSignedOut = prefs.getBool(keyExplicitlySignedOut) ?? false;
    if (wasSignedOut) return false;

    try {
      final supaSession = Supabase.instance.client.auth.currentSession;
      if (supaSession != null) return true;
    } catch (_) {}

    return prefs.getBool(_keyIsSignedIn) ?? false;
  }

  /// Returns the signed-in user's email, if any
  Future<String?> getCurrentEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final wasSignedOut = prefs.getBool(keyExplicitlySignedOut) ?? false;
    if (wasSignedOut) return null;

    try {
      final supaEmail = Supabase.instance.client.auth.currentUser?.email;
      if (supaEmail != null && supaEmail.isNotEmpty) return supaEmail;
    } catch (_) {}

    return prefs.getString(_keyUserEmail);
  }

  /// Helper to exchange tokens with Supabase and persist active session locally
  Future<({String email, String displayName})> _processGoogleAccount(
      GoogleSignInAccount account) async {
    final email = account.email.trim();
    final displayName = account.displayName ??
        (email.contains('@') ? email.split('@').first : '');

    // 1. Obtain Google Auth credentials (tokens) and exchange with Supabase
    try {
      final idToken = account.authentication.idToken;
      String? accessToken;
      try {
        final authz = await account.authorizationClient
                .authorizationForScopes(const ['email', 'profile']) ??
            await account.authorizationClient
                .authorizeScopes(const ['email', 'profile']);
        accessToken = authz.accessToken;
      } catch (_) {}

      if (idToken != null) {
        await Supabase.instance.client.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: idToken,
          accessToken: accessToken,
        );
        debugPrint('AuthService: Supabase Google token exchange success.');
      }
    } catch (authError) {
      debugPrint('AuthService: Supabase token exchange notice: $authError');
    }

    // 2. Save session state locally & mark not explicitly signed out
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsSignedIn, true);
    await prefs.setBool(keyExplicitlySignedOut, false);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserName, displayName);

    return (email: email, displayName: displayName);
  }

  /// Attempts silent restore of existing Google authentication via lightweight authentication.
  /// If the user previously explicitly signed out, returns null.
  Future<({String email, String displayName})?> trySilentSignIn() async {
    final prefs = await SharedPreferences.getInstance();
    final wasSignedOut = prefs.getBool(keyExplicitlySignedOut) ?? false;
    if (wasSignedOut) {
      debugPrint(
          'AuthService: User explicitly signed out. Skipping silent restore.');
      return null;
    }

    try {
      final account =
          await GoogleSignIn.instance.attemptLightweightAuthentication();
      if (account != null) {
        debugPrint(
            'AuthService: Silent lightweight auth succeeded: ${account.email}');
        return await _processGoogleAccount(account);
      }
    } catch (e) {
      debugPrint(
          'AuthService: Silent lightweight auth exception/unavailable: $e');
    }
    return null;
  }

  /// Executes Google Sign-In workflow:
  /// FIRST tries attemptLightweightAuthentication().
  /// Only if lightweight auth fails/throws, falls back to full authenticate().
  Future<({String email, String displayName})?> signInWithGoogle() async {
    try {
      final account =
          await GoogleSignIn.instance.attemptLightweightAuthentication();
      if (account != null) {
        debugPrint(
            'AuthService: signInWithGoogle: lightweight authentication succeeded.');
        return await _processGoogleAccount(account);
      }
    } catch (e) {
      debugPrint(
          'AuthService: signInWithGoogle: lightweight auth failed/unavailable: $e');
    }

    try {
      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );

      return await _processGoogleAccount(account);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        debugPrint('AuthService: Google Sign In canceled by user.');
        return null;
      }
      debugPrint('AuthService: Google Sign In exception: $e');
      rethrow;
    } catch (e) {
      debugPrint('AuthService: Google Sign In error: $e');
      rethrow;
    }
  }

  /// Completely wipes all customer profiles and vehicles from both Supabase and local cache
  Future<void> wipeAllCustomerDatabase() async {
    try {
      final supaClient = Supabase.instance.client;
      try {
        await supaClient
            .from('vehicles')
            .delete()
            .neq('user_id', '00000000-0000-0000-0000-000000000000');
      } catch (e) {
        debugPrint('AuthService: wipe vehicles Supabase notice: $e');
      }
      try {
        await supaClient
            .from('profiles')
            .delete()
            .neq('id', '00000000-0000-0000-0000-000000000000');
      } catch (e) {
        debugPrint('AuthService: wipe profiles Supabase notice: $e');
      }
    } catch (e) {
      debugPrint('AuthService: wipeAllCustomerDatabase error: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    final allKeys = prefs.getKeys().toList();
    for (final key in allKeys) {
      if (key.startsWith(_keyVehiclePrefix) ||
          key.startsWith(_keyVehiclesListPrefix) ||
          key.startsWith(_keyOwnerPrefix) ||
          key == _keyUserEmail ||
          key == _keyUserName ||
          key == _keyIsSignedIn ||
          key == _keyActiveVehicleId) {
        await prefs.remove(key);
      }
    }
    debugPrint('AuthService: All customer data wiped cleanly.');
  }

  /// Executes email-based sign in
  Future<String> signInWithEmail(String rawEmail) async {
    final email = rawEmail.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsSignedIn, true);
    await prefs.setString(_keyUserEmail, email);
    return email;
  }

  /// Fetches saved vehicles and owner data for [email].
  /// Queries Supabase live as source of truth, with local read cache fallback when offline.
  Future<({Vehicle? vehicle, Owner? owner, List<Vehicle> allVehicles})>
      getSavedUserData(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();

    Vehicle? foundVehicle;
    Owner? foundOwner;
    final List<Vehicle> allVehicles = [];

    // 1. Live sync from Supabase first if reachable
    try {
      final supaClient = Supabase.instance.client;

      final profileRes = await supaClient
          .from('profiles')
          .select()
          .eq('email', cleanEmail)
          .maybeSingle();

      if (profileRes != null) {
        foundOwner = Owner.fromSupabase(profileRes);
        final userId = profileRes['id']?.toString();

        await prefs.setString(
          '$_keyOwnerPrefix$cleanEmail',
          jsonEncode(foundOwner.toMap()),
        );

        if (userId != null) {
          final List<dynamic> vehicleRows = await supaClient
              .from('vehicles')
              .select()
              .eq('user_id', userId)
              .isFilter('archived_at', null)
              .order('created_at', ascending: true);

          for (final row in vehicleRows) {
            allVehicles.add(Vehicle.fromSupabase(row as Map<String, dynamic>));
          }

          if (allVehicles.isNotEmpty) {
            final activeId = prefs.getString(_keyActiveVehicleId);
            foundVehicle = allVehicles.firstWhere(
              (v) => v.id == activeId,
              orElse: () => allVehicles.first,
            );
            await prefs.setString(
              '$_keyVehiclePrefix$cleanEmail',
              jsonEncode(foundVehicle.toMap()),
            );
            await prefs.setString(
              '$_keyVehiclesListPrefix$cleanEmail',
              jsonEncode(allVehicles.map((v) => v.toMap()).toList()),
            );
            await prefs.setString(_keyActiveVehicleId, foundVehicle.id);
          } else {
            await prefs.remove('$_keyVehiclePrefix$cleanEmail');
            await prefs.remove('$_keyVehiclesListPrefix$cleanEmail');
            await prefs.remove(_keyActiveVehicleId);
          }
          return (
            vehicle: foundVehicle,
            owner: foundOwner,
            allVehicles: allVehicles,
          );
        }
      }
    } catch (e) {
      debugPrint('AuthService: Supabase query notice: $e');
    }

    // 2. Offline / test fallback to local read cache
    final cachedOwnerJson = prefs.getString('$_keyOwnerPrefix$cleanEmail');
    if (cachedOwnerJson != null) {
      try {
        foundOwner =
            Owner.fromMap(jsonDecode(cachedOwnerJson) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('AuthService: Local owner cache parse error: $e');
      }
    }

    final cachedListJson = prefs.getString('$_keyVehiclesListPrefix$cleanEmail');
    if (cachedListJson != null) {
      try {
        final decoded = jsonDecode(cachedListJson) as List<dynamic>;
        for (final item in decoded) {
          allVehicles.add(Vehicle.fromMap(item as Map<String, dynamic>));
        }
      } catch (e) {
        debugPrint('AuthService: Local vehicle list cache parse error: $e');
      }
    } else {
      final cachedVehicleJson = prefs.getString('$_keyVehiclePrefix$cleanEmail');
      if (cachedVehicleJson != null) {
        try {
          allVehicles.add(
            Vehicle.fromMap(
                jsonDecode(cachedVehicleJson) as Map<String, dynamic>),
          );
        } catch (e) {
          debugPrint('AuthService: Local vehicle cache parse error: $e');
        }
      }
    }

    if (allVehicles.isNotEmpty) {
      final activeId = prefs.getString(_keyActiveVehicleId);
      foundVehicle = allVehicles.firstWhere(
        (v) => v.id == activeId,
        orElse: () => allVehicles.first,
      );
    }

    return (
      vehicle: foundVehicle,
      owner: foundOwner,
      allVehicles: allVehicles,
    );
  }

  /// Saves / Upserts user profile and initial/active vehicle to Supabase and Local Cache.
  /// Returns persisted entities with their real cloud UUIDs when connected.
  Future<({Vehicle vehicle, Owner owner})> saveUserData({
    required Vehicle vehicle,
    required Owner owner,
  }) async {
    final cleanEmail = owner.email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();

    var persistedOwner = owner;
    var persistedVehicle = vehicle;

    // 1. Persist to Supabase Database
    try {
      final supaClient = Supabase.instance.client;
      final supaUser = supaClient.auth.currentUser;
      final userId = supaUser?.id ?? _generateDeterministicUuid(cleanEmail);

      persistedOwner = owner.copyWith(id: userId, email: cleanEmail);

      await supaClient.from('profiles').upsert(persistedOwner.toSupabaseMap());

      final vehicleMap = vehicle.toSupabaseMap(userId);
      Map<String, dynamic>? existing;
      if (vehicle.registrationNumber.trim().isNotEmpty) {
        existing = await supaClient
            .from('vehicles')
            .select('id')
            .eq('user_id', userId)
            .eq('registration_number', vehicle.registrationNumber.trim())
            .maybeSingle();
      }

      if (existing != null) {
        final existingId = existing['id'].toString();
        vehicleMap.remove('id');
        final updatedRow = await supaClient
            .from('vehicles')
            .update(vehicleMap)
            .eq('id', existingId)
            .select()
            .single();
        persistedVehicle = Vehicle.fromSupabase(updatedRow);
      } else {
        vehicleMap.remove('id');
        final insertedRow = await supaClient
            .from('vehicles')
            .insert(vehicleMap)
            .select()
            .single();
        persistedVehicle = Vehicle.fromSupabase(insertedRow);
      }

      await prefs.setString(_keyActiveVehicleId, persistedVehicle.id);
      debugPrint('AuthService: Saved profile and vehicle to Supabase.');
    } catch (e) {
      debugPrint('AuthService: Supabase cloud save notice: $e');
    }

    // 2. Update local read cache
    await prefs.setString(
      '$_keyVehiclePrefix$cleanEmail',
      jsonEncode(persistedVehicle.toMap()),
    );
    await prefs.setString(
      '$_keyVehiclesListPrefix$cleanEmail',
      jsonEncode([persistedVehicle.toMap()]),
    );
    await prefs.setString(
      '$_keyOwnerPrefix$cleanEmail',
      jsonEncode(persistedOwner.toMap()),
    );
    await prefs.setBool(_keyIsSignedIn, true);
    await prefs.setString(_keyUserEmail, cleanEmail);
    await prefs.setString(_keyUserName, persistedOwner.fullName);

    return (vehicle: persistedVehicle, owner: persistedOwner);
  }

  /// Updates owner profile fields (such as Full Name or manual DL renewal date).
  Future<Owner> updateOwnerProfile(Owner owner) async {
    final cleanEmail = owner.email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    var updated = owner;

    try {
      final supaClient = Supabase.instance.client;
      final uid = supaClient.auth.currentUser?.id ?? owner.id;
      if (uid != null && uid.isNotEmpty) {
        final payload = owner.copyWith(id: uid).toSupabaseMap();
        final row = await supaClient
            .from('profiles')
            .upsert(payload)
            .select()
            .single();
        updated = Owner.fromSupabase(row);
      }
    } catch (e) {
      debugPrint('AuthService: updateOwnerProfile error: $e');
      rethrow;
    }

    if (cleanEmail.isNotEmpty) {
      await prefs.setString(
        '$_keyOwnerPrefix$cleanEmail',
        jsonEncode(updated.toMap()),
      );
      await prefs.setString(_keyUserName, updated.fullName);
    }

    return updated;
  }

  /// Signs out of Supabase and Google, and resets the device session
  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsSignedIn, false);
    await prefs.setBool(keyExplicitlySignedOut, true);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyActiveVehicleId);
    debugPrint('AuthService: User signed out successfully.');
  }

  /// Generates a valid RFC4122 v4 UUID string deterministically from an input string
  String _generateDeterministicUuid(String input) {
    final bytes = List<int>.filled(16, 0);
    var h = 0x811c9dc5;
    for (var i = 0; i < input.length; i++) {
      h = (h ^ input.codeUnitAt(i)) * 0x01000193 & 0xFFFFFFFF;
      bytes[i % 16] ^= (h & 0xFF);
      bytes[(i + 7) % 16] ^= ((h >> 8) & 0xFF);
    }
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }
}
