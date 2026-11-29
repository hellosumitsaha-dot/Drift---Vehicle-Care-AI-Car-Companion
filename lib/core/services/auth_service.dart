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
import 'gear_chat_service.dart';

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

  /// Whether [Supabase.instance] has been initialized in this runtime.
  static bool get isSupabaseInitialized {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  User? get currentUser {
    try {
      return Supabase.instance.client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  static Future<void>? _initFuture;

  /// Kick off background initialization without blocking the first frame.
  static void startInitialization() {
    _initFuture ??= initialize();
  }

  /// Awaits any in-flight startup initialization started via [startInitialization].
  static Future<void> ensureInitialized() async {
    final pending = _initFuture;
    if (pending != null) {
      await pending;
    }
  }

  /// Initialize Supabase and Google Sign In on app startup
  static Future<void> initialize() {
    return _initFuture ??= _performInitialize();
  }

  static Future<void> _performInitialize() async {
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
    if (isSupabaseInitialized) {
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception(
          'Google authentication token unavailable. Please try again.',
        );
      }
      String? accessToken;
      try {
        final authz = await account.authorizationClient
                .authorizationForScopes(const ['email', 'profile']) ??
            await account.authorizationClient
                .authorizeScopes(const ['email', 'profile']);
        accessToken = authz.accessToken;
      } catch (_) {}

      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      debugPrint('AuthService: Supabase Google token exchange success.');
    }

    // 2. Save session state locally & mark not explicitly signed out
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsSignedIn, true);
    await prefs.setBool(keyExplicitlySignedOut, false);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserName, displayName);

    final activeUid = currentUser?.id;
    if (activeUid != null && activeUid.isNotEmpty) {
      if (GearChatService.instance.sessionUserId != null &&
          GearChatService.instance.sessionUserId != activeUid) {
        GearChatService.instance.clearSession();
      }
    }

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

  /// Executes explicit button-initiated Google Sign-In workflow via [authenticate]
  /// (Android `GetSignInWithGoogleOption`), ensuring every Google account on the
  /// device appears in the chooser — even immediately after account deletion.
  Future<({String email, String displayName})?> signInWithGoogle() async {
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
    if (isSupabaseInitialized) {
      try {
        final supaClient = Supabase.instance.client;
        final activeUid = supaClient.auth.currentUser?.id;

        final profileRes = activeUid != null
            ? await supaClient
                .from('profiles')
                .select()
                .eq('id', activeUid)
                .maybeSingle()
            : await supaClient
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

    // 1. Persist to Supabase Database (required in production when Supabase is active)
    if (isSupabaseInitialized) {
      final supaClient = Supabase.instance.client;
      final supaUser = supaClient.auth.currentUser;
      if (supaUser == null) {
        throw StateError('Authentication session expired. Please sign in again.');
      }
      final userId = supaUser.id;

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
            .isFilter('archived_at', null)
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
    GearChatService.instance.clearSession();
    debugPrint('AuthService: User signed out successfully.');
  }

  /// Permanently deletes the authenticated user's Supabase Auth account and all
  /// associated cloud records via the `delete-account` Edge Function, then clears
  /// all Google/Supabase sessions and local device caches so next login starts fresh.
  Future<void> deleteAccount() async {
    final supaClient = Supabase.instance.client;
    var session = supaClient.auth.currentSession;
    if (session == null) {
      try {
        final refreshed = await supaClient.auth.refreshSession();
        session = refreshed.session;
      } catch (_) {}
    }
    if (session == null) {
      throw Exception(
        'Please sign in with an active internet connection to delete your account.',
      );
    }

    final response = await supaClient.functions.invoke(
      'delete-account',
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );

    if (response.status < 200 || response.status >= 300) {
      throw Exception('Account deletion failed (status ${response.status}).');
    }

    final data = response.data;
    if (data is Map && data['deleted'] != true) {
      throw Exception(
        data['error']?.toString() ?? 'Could not confirm account deletion.',
      );
    }

    try {
      await supaClient.auth.signOut();
    } catch (_) {}

    // Clear Credential Manager state cleanly without revoking Play Services
    // access so the deleted email remains selectable right away on re-login.
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    await clearAllLocalAccountCache();
    debugPrint('AuthService: Account and local cache permanently deleted.');
  }

  /// Clears all locally cached vehicle, owner, and session keys from device storage.
  Future<void> clearAllLocalAccountCache() async {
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
    await prefs.setBool(_keyIsSignedIn, false);
    await prefs.setBool(keyExplicitlySignedOut, true);
    GearChatService.instance.clearSession();
  }
}
