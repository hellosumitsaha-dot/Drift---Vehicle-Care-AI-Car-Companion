import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../main_screen.dart';
import 'onboarding_details_screen.dart';
import 'sign_in_screen.dart';

/// First screen when launching the app:
/// Displays ONLY the text "Drift" with a letter-by-letter reveal animation
/// featuring progressive blur removal, opacity fade, and smooth observable flow.
/// Then routes returning users directly to the main app, or new users to sign in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final String _word = 'Drift';
  late final List<Animation<double>> _letterAnimations;

  @override
  void initState() {
    super.initState();
    // 2400ms duration for an observable, cinematic letter-by-letter reveal
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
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

  Future<void> _handleSplashDestination() async {
    // Hold briefly to admire the crisp resolved "Drift" text
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    try {
      // 1. Check if user already has an active prior session on this device
      final isSignedIn = await AuthService.instance.isSignedIn();
      if (isSignedIn) {
        final email = await AuthService.instance.getCurrentEmail();
        if (email != null && email.isNotEmpty) {
          final userData = await AuthService.instance.getSavedUserData(email);
          if (!mounted) return;

          if (userData.vehicle != null && userData.owner != null) {
            // Prior session exists: go STRAIGHT to MainScreen (no picker, no onboarding screen)
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 500),
                pageBuilder: (context, anim, secAnim) => MainScreen(
                  initialVehicle: userData.vehicle,
                  initialOwner: userData.owner,
                  allVehicles: userData.allVehicles,
                ),
                transitionsBuilder: (context, anim, secAnim, child) {
                  return FadeTransition(opacity: anim, child: child);
                },
              ),
            );
            return;
          }
        }
      }

      // 2. Silent sign-in: try lightweight authentication BEFORE showing SignInScreen
      final silentResult = await AuthService.instance.trySilentSignIn();
      if (silentResult != null) {
        final userData = await AuthService.instance.getSavedUserData(silentResult.email);
        if (!mounted) return;

        if (userData.vehicle != null && userData.owner != null) {
          // vehicle + owner exist: go STRAIGHT to MainScreen (no picker, no onboarding screen)
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (context, anim, secAnim) => MainScreen(
                initialVehicle: userData.vehicle,
                initialOwner: userData.owner,
                allVehicles: userData.allVehicles,
              ),
              transitionsBuilder: (context, anim, secAnim, child) {
                return FadeTransition(opacity: anim, child: child);
              },
            ),
          );
          return;
        } else {
          // Setup incomplete (new customer): route to onboarding
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (context, anim, secAnim) => OnboardingDetailsScreen(
                initialEmail: silentResult.email,
                initialName: silentResult.displayName,
              ),
              transitionsBuilder: (context, anim, secAnim, child) {
                return FadeTransition(opacity: anim, child: child);
              },
            ),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint('SplashScreen auth routing notice: $e');
    }

    // Default: new/unauthenticated user or signed out -> Sign In Screen
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, anim, secAnim) => const SignInScreen(),
        transitionsBuilder: (context, anim, secAnim, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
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
          // ONLY "Drift" text with letter-by-letter reveal animation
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
    );
  }
}
