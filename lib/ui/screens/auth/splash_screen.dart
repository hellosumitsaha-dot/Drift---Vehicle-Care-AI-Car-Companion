import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/models/vehicle_model.dart';
import '../../../core/services/auth_service.dart';
import '../main_screen.dart';
import 'sign_in_screen.dart';

/// Unified launch handoff screen:
/// On Android 12+, Android keeps its own static #000000 + logo SplashScreenView
/// on screen with zero Flutter duplicate logo until auth & home data finish loading,
/// then smoothly fades that single native splash away directly onto the rendered home screen.
/// On older Android versions or widget tests, falls back cleanly to a static Flutter logo + fade.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const MethodChannel _splashChannel = MethodChannel('drift/splash');

  Timer? _holdTimer;
  Timer? _fallbackTimer;
  bool _holdElapsed = false;
  bool _navigated = false;
  bool _hasNativeSplash = false;
  _SplashTarget? _resolvedTarget;

  @override
  void initState() {
    super.initState();
    _startSplashFlow();
  }

  void _startSplashFlow() {
    _checkNativeSplash();

    _holdTimer = Timer(const Duration(milliseconds: 350), () {
      _holdElapsed = true;
      _maybeNavigate();
    });

    _fallbackTimer = Timer(const Duration(milliseconds: 2400), () {
      _resolvedTarget ??= const _SplashTarget.signIn();
      _holdElapsed = true;
      _maybeNavigate();
    });

    _resolveSplashDestination().then((target) {
      _fallbackTimer?.cancel();
      _resolvedTarget ??= target;
      _maybeNavigate();
    });
  }

  Future<void> _checkNativeSplash() async {
    try {
      final supported = await _splashChannel.invokeMethod<bool>(
        'hasNativeSplash',
      );
      if (mounted && supported == true) {
        setState(() => _hasNativeSplash = true);
      }
    } catch (_) {
      _hasNativeSplash = false;
    }
  }

  void _maybeNavigate() {
    final target = _resolvedTarget;
    if (!mounted || _navigated || !_holdElapsed || target == null) return;
    _navigated = true;

    if (_hasNativeSplash) {
      _navigateBehindNativeSplash(target);
    } else {
      _navigateWithFlutterFade(target);
    }
  }

  Future<({List<Reminder> reminders, List<ServiceRecord> expenses})>
  _preloadVehicleDataset(Vehicle vehicle) async {
    if (vehicle.isEmpty || vehicle.id.isEmpty) {
      return (reminders: <Reminder>[], expenses: <ServiceRecord>[]);
    }
    try {
      final results = await Future.wait([
        AuthService.instance.reminderRepo.fetchReminders(vehicle.id),
        AuthService.instance.serviceRepo.fetchServices(vehicle.id),
      ]).timeout(const Duration(seconds: 2));
      return (
        reminders: results[0] as List<Reminder>,
        expenses: results[1] as List<ServiceRecord>,
      );
    } catch (_) {
      return (reminders: <Reminder>[], expenses: <ServiceRecord>[]);
    }
  }

  Future<_SplashTarget> _resolveSplashDestination() async {
    try {
      await AuthService.ensureInitialized();
      // Restore active prior session on this device cleanly; never pop interactive
      // Google account sheets on top of the splash screen when signed out.
      final isSignedIn = await AuthService.instance.isSignedIn();
      if (isSignedIn) {
        final email = await AuthService.instance.getCurrentEmail();
        if (email != null && email.isNotEmpty) {
          final userData = await AuthService.instance.getSavedUserData(email);
          if (userData.vehicle != null && userData.owner != null) {
            final preloaded = await _preloadVehicleDataset(userData.vehicle!);
            return _SplashTarget.main(
              vehicle: userData.vehicle,
              owner: userData.owner,
              allVehicles: userData.allVehicles,
              reminders: preloaded.reminders,
              expenses: preloaded.expenses,
            );
          }
          // Account setup was not completed; return to Login instead of trapping
          // the user in OnboardingDetailsScreen with no back stack.
          await AuthService.instance.signOut();
        }
      }
    } catch (e) {
      debugPrint('SplashScreen auth routing notice: $e');
    }

    return const _SplashTarget.signIn();
  }

  Widget _buildDestination(_SplashTarget target) {
    switch (target.kind) {
      case _SplashRouteKind.main:
        return MainScreen(
          initialVehicle: target.vehicle,
          initialOwner: target.owner,
          allVehicles: target.allVehicles,
          initialReminders: target.reminders,
          initialExpenses: target.expenses,
        );
      case _SplashRouteKind.signIn:
        return const SignInScreen();
    }
  }

  void _navigateBehindNativeSplash(_SplashTarget target) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        pageBuilder: (context, anim, secAnim) => _buildDestination(target),
      ),
    );

    // Wait for the destination screen to paint its first GPU frame behind the
    // native Android 12+ SplashScreenView, then dissolve the native splash smoothly.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _splashChannel.invokeMethod<bool>('dismiss').catchError((_) => false);
    });
  }

  void _navigateWithFlutterFade(_SplashTarget target) {
    final destination = _buildDestination(target);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (context, anim, secAnim) => destination,
        transitionsBuilder: (context, anim, secAnim, child) {
          final blackCurtainOpacity = CurvedAnimation(
            parent: anim,
            curve: const Interval(0.0, 0.38, curve: Curves.easeInOutCubic),
          );
          final destinationOpacity = CurvedAnimation(
            parent: anim,
            curve: const Interval(0.18, 1.0, curve: Curves.easeInOutCubic),
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              FadeTransition(
                opacity: blackCurtainOpacity,
                child: const ColoredBox(color: Colors.black),
              ),
              FadeTransition(opacity: destinationOpacity, child: child),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _fallbackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Under Android 12+, the OS SplashScreenView sits cleanly on top displaying
    // the single static logo on #000000 until Home paints underneath.
    return Scaffold(
      backgroundColor: Colors.black,
      body: ColoredBox(
        color: Colors.black,
        child: _hasNativeSplash
            ? const SizedBox.expand()
            : Center(
                child: Image.asset(
                  'assets/logo/drift_logo.png',
                  width: 207,
                  height: 207,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.square(dimension: 207);
                  },
                ),
              ),
      ),
    );
  }
}

enum _SplashRouteKind { main, signIn }

class _SplashTarget {
  final _SplashRouteKind kind;
  final Vehicle? vehicle;
  final Owner? owner;
  final List<Vehicle>? allVehicles;
  final List<Reminder>? reminders;
  final List<ServiceRecord>? expenses;

  const _SplashTarget.main({
    this.vehicle,
    this.owner,
    this.allVehicles,
    this.reminders,
    this.expenses,
  }) : kind = _SplashRouteKind.main;

  const _SplashTarget.signIn()
      : kind = _SplashRouteKind.signIn,
        vehicle = null,
        owner = null,
        allVehicles = null,
        reminders = null,
        expenses = null;
}
