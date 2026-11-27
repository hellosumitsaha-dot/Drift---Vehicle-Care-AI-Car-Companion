import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../main_screen.dart';
import 'onboarding_details_screen.dart';

/// Sign-In Screen:
/// - Top ~54% rounded card with automotive photo, bold headline "DRIFTING CAN BE COOL." & subtext "but car health is first"
/// - Bottom container strictly features ONLY the "Continue with Google" option as requested
/// - Directly syncs profile & vehicle data from Supabase / Google account before entering the app
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isGoogleLoading = false;

  Future<void> _handleGoogleSignIn() async {
    if (_isGoogleLoading) return;
    HapticFeedback.mediumImpact();
    setState(() => _isGoogleLoading = true);

    try {
      final authResult = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;

      if (authResult == null) {
        // User dismissed / canceled the native Google sign-in dialog
        setState(() => _isGoogleLoading = false);
        return;
      }

      await _routeUserAfterAuth(authResult.email, authResult.displayName);
    } catch (e) {
      if (!mounted) return;
      debugPrint('Google Sign-In note: $e');
      setState(() => _isGoogleLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google Sign-In: $e'),
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }



  Future<void> _routeUserAfterAuth(String email, [String? displayName]) async {
    final userData = await AuthService.instance.getSavedUserData(email);
    if (!mounted) return;
    setState(() => _isGoogleLoading = false);

    if (userData.vehicle != null && userData.owner != null) {
      // Returning user: go straight to the app without collecting data again!
      Navigator.of(context).pushAndRemoveUntil(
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
        (route) => false,
      );
    } else {
      // First-time user: collect basic details
      Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, anim, secAnim) => OnboardingDetailsScreen(
            initialEmail: email,
            initialName: displayName,
          ),
          transitionsBuilder: (context, anim, secAnim, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: screenHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. TOP HERO CARD (~54% of screen height)
                SizedBox(
                  height: screenHeight * 0.54,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(34),
                      bottomRight: Radius.circular(34),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Background Car Image from slider_main
                        Image.asset(
                          'slider_main/3.jpeg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: const Color(0xFF1E2229));
                          },
                        ),

                        // Studio Dark Vignette Gradient Overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.55),
                                Colors.black.withValues(alpha: 0.20),
                                Colors.black.withValues(alpha: 0.82),
                              ],
                              stops: const [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),

                        // Headline & Subtitle Text
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Spacer(),
                                const Text(
                                  'DRIFTING\nCAN BE\nCOOL.',
                                  style: TextStyle(
                                    fontFamily: 'sans-serif',
                                    fontSize: 42,
                                    fontWeight: FontWeight.w900,
                                    height: 0.95,
                                    letterSpacing: -1.2,
                                    color: AppColors.whitePrimary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'but car health is first',
                                  style: TextStyle(
                                    fontFamily: 'sans-serif',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.85),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. BOTTOM SIGN-IN SECTION (ONLY "Continue with Google")
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 28,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),

                        // Cloud Sync Description
                        const Text(
                          'Keep track of upcoming repair checkups, repair costs, and document renewals across your vehicles.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                            height: 1.45,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Prominent "Continue with Google" Button
                        InkWell(
                          onTap: _handleGoogleSignIn,
                          borderRadius: BorderRadius.circular(27),
                          child: Container(
                            height: 54,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.whitePrimary,
                              borderRadius: BorderRadius.circular(27),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: _isGoogleLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColors.textDark,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GoogleGLogo(size: 20),
                                      SizedBox(width: 12),
                                      Text(
                                        'Continue with Google',
                                        style: TextStyle(
                                          color: AppColors.textDark,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Security & Privacy footnote
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 13,
                              color: AppColors.textMuted.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'End-to-End Encrypted Cloud Sync',
                              style: TextStyle(
                                color: AppColors.textMuted.withValues(alpha: 0.7),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Official Multi-Color Google 'G' Logo rendered with custom canvas drawing
class GoogleGLogo extends StatelessWidget {
  final double size;

  const GoogleGLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleGLogoPainter(),
      ),
    );
  }
}

class _GoogleGLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = w / 2;
    const strokeWidthRatio = 0.22;
    final strokeW = w * strokeWidthRatio;

    final rect = Rect.fromCircle(center: center, radius: radius - strokeW / 2);

    final paintBlue = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final paintGreen = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final paintYellow = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final paintRed = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    // Blue segment: from -45 deg to 45 deg
    canvas.drawArc(rect, -math.pi / 4, math.pi / 2, false, paintBlue);

    // Green segment: from 45 deg to 135 deg
    canvas.drawArc(rect, math.pi / 4, math.pi / 2, false, paintGreen);

    // Yellow segment: from 135 deg to 225 deg
    canvas.drawArc(rect, 3 * math.pi / 4, math.pi / 2, false, paintYellow);

    // Red segment: from 225 deg to 315 deg
    canvas.drawArc(rect, 5 * math.pi / 4, math.pi / 2, false, paintRed);

    // Blue horizontal bar in the center of G
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - 1,
        center.dy - strokeW / 2,
        radius,
        strokeW,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
