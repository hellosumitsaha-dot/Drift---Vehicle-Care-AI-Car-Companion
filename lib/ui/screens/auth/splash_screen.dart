import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/models/vehicle_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../main_screen.dart';
import 'onboarding_details_screen.dart';
import 'sign_in_screen.dart';

/// First screen when launching the app:
/// Displays ONLY the text "Drift" with a letter-by-letter reveal animation
/// featuring progressive blur removal, opacity fade, and smooth observable flow.
/// After the reveal finishes, smoothly fades out and cross-fades to the target screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _exitFadeController;
  late final Animation<double> _exitOpacity;
  final String _word = 'Drift';
  late final List<Animation<double>> _letterAnimations;
  late final Future<_SplashTarget> _destinationFuture;

  @override
  void initState() {
    super.initState();
    // Pre-resolve session/auth during the splash animation so there is no
    // awkward stall after the reveal finishes.
    _destinationFuture = _resolveSplashDestination();

    // 2400ms duration for an observable, cinematic letter-by-letter reveal
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    );

    // Smooth exit dissolve of the "Drift" wordmark as the next screen fades in
    _exitFadeController = AnimationController(
      duration: const Duration(milliseconds: 420),
      vsync: this,
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitFadeController, curve: Curves.easeOutCubic),
    );

    // Staggered intervals so each letter distinctly resolves
    _letterAnimations = List.generate(_word.length, (index) {
      final start = (0.06 + index * 0.15).clamp(0.0, 0.70);
      final end = (start + 0.36).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _handleSplashDestination();
      }
    });

    _controller.forward();
  }

  Future<_SplashTarget> _resolveSplashDestination() async {
    try {
      // 1. Check if user already has an active prior session on this device
      final isSignedIn = await AuthService.instance.isSignedIn();
      if (isSignedIn) {
        final email = await AuthService.instance.getCurrentEmail();
        if (email != null && email.isNotEmpty) {
          final userData = await AuthService.instance.getSavedUserData(email);
          if (userData.vehicle != null && userData.owner != null) {
            return _SplashTarget.main(
              vehicle: userData.vehicle,
              owner: userData.owner,
              allVehicles: userData.allVehicles,
            );
          }
        }
      }

      // 2. Silent sign-in: try lightweight authentication BEFORE showing SignInScreen
      final silentResult = await AuthService.instance.trySilentSignIn();
      if (silentResult != null) {
        final userData =
            await AuthService.instance.getSavedUserData(silentResult.email);
        if (userData.vehicle != null && userData.owner != null) {
          return _SplashTarget.main(
            vehicle: userData.vehicle,
            owner: userData.owner,
            allVehicles: userData.allVehicles,
          );
        }
        return _SplashTarget.onboarding(
          email: silentResult.email,
          displayName: silentResult.displayName,
        );
      }
    } catch (e) {
      debugPrint('SplashScreen auth routing notice: $e');
    }

    return const _SplashTarget.signIn();
  }

  Future<void> _handleSplashDestination() async {
    // Brief hold to admire the crisp resolved "Drift" text while ensuring auth lookup completed
    final results = await Future.wait<dynamic>([
      Future<void>.delayed(const Duration(milliseconds: 300)),
      _destinationFuture,
    ]);
    if (!mounted) return;

    final target = results[1] as _SplashTarget;

    // Begin fading out the "Drift" wordmark, then cross-fade into the destination screen
    _exitFadeController.forward();
    await Future<void>.delayed(const Duration(milliseconds: 140));
    if (!mounted) return;

    final Widget destination;
    switch (target.kind) {
      case _SplashRouteKind.main:
        destination = MainScreen(
          initialVehicle: target.vehicle,
          initialOwner: target.owner,
          allVehicles: target.allVehicles,
        );
      case _SplashRouteKind.onboarding:
        destination = OnboardingDetailsScreen(
          initialEmail: target.email!,
          initialName: target.displayName,
        );
      case _SplashRouteKind.signIn:
        destination = const SignInScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (context, anim, secAnim) => destination,
        transitionsBuilder: (context, anim, secAnim, child) {
          final curved = CurvedAnimation(
            parent: anim,
            curve: Curves.easeInOutCubic,
          );
          return FadeTransition(opacity: curved, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _exitFadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.studioBackgroundGradient,
        ),
        child: Center(
          // ONLY "Drift" text with letter-by-letter reveal animation and fade-out dissolve
          child: FadeTransition(
            opacity: _exitOpacity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_word.length, (index) {
                final anim = _letterAnimations[index];
                final letter = _word[index];

                return AnimatedBuilder(
                  animation: anim,
                  builder: (context, child) {
                    final val = anim.value;
                    final opacity = val.clamp(0.0, 1.0);
                    final blur = (1.0 - val) * 20.0;
                    final slideX = (1.0 - val) * 22.0;
                    final scale = 0.88 + (val * 0.12);

                    return Opacity(
                      opacity: opacity,
                      child: Transform.translate(
                        offset: Offset(slideX, 0),
                        child: Transform.scale(
                          scale: scale,
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: blur,
                              sigmaY: blur,
                              tileMode: TileMode.decal,
                            ),
                            child: Text(
                              letter,
                              style: const TextStyle(
                                fontFamily: 'sans-serif',
                                fontSize: 64,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4.5,
                                color: AppColors.whitePrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

enum _SplashRouteKind { main, onboarding, signIn }

class _SplashTarget {
  final _SplashRouteKind kind;
  final Vehicle? vehicle;
  final Owner? owner;
  final List<Vehicle>? allVehicles;
  final String? email;
  final String? displayName;

  const _SplashTarget.main({
    this.vehicle,
    this.owner,
    this.allVehicles,
  })  : kind = _SplashRouteKind.main,
        email = null,
        displayName = null;

  const _SplashTarget.onboarding({
    required this.email,
    this.displayName,
  }) : kind = _SplashRouteKind.onboarding,
        vehicle = null,
        owner = null,
        allVehicles = null;

  const _SplashTarget.signIn()
      : kind = _SplashRouteKind.signIn,
        vehicle = null,
        owner = null,
        allVehicles = null,
        email = null,
        displayName = null;
}
