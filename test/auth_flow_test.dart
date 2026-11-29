import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/core/services/auth_service.dart';
import 'package:drift/core/theme/app_theme.dart';
import 'package:drift/ui/screens/auth/onboarding_details_screen.dart';
import 'package:drift/ui/screens/auth/sign_in_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthService Sign-Out Lockout & Silent Sign-In State Tests', () {
    test('signOut sets keyExplicitlySignedOut and isSignedIn returns false', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('drift_is_signed_in', true);
      await prefs.setString('drift_user_email', 'test@gmail.com');
      await prefs.setBool(AuthService.keyExplicitlySignedOut, false);

      expect(await AuthService.instance.isSignedIn(), isTrue);

      await AuthService.instance.signOut();

      expect(prefs.getBool(AuthService.keyExplicitlySignedOut), isTrue);
      expect(await AuthService.instance.isSignedIn(), isFalse);
      expect(await AuthService.instance.getCurrentEmail(), isNull);
    });

    test('trySilentSignIn immediately returns null if user explicitly signed out', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AuthService.keyExplicitlySignedOut, true);

      final silentResult = await AuthService.instance.trySilentSignIn();
      expect(silentResult, isNull);
    });

    test('saveUserData caches vehicle and owner and getSavedUserData retrieves them', () async {
      final vehicle = Vehicle(
        id: 'veh_1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
      );
      final owner = Owner(
        fullName: 'Test Owner',
        email: 'testowner@gmail.com',
      );

      await AuthService.instance.saveUserData(
        vehicle: vehicle,
        owner: owner,
      );

      final saved = await AuthService.instance.getSavedUserData('testowner@gmail.com');
      expect(saved.vehicle, isNotNull);
      expect(saved.owner, isNotNull);
      expect(saved.vehicle!.name, 'Honda City');
      expect(saved.owner!.fullName, 'Test Owner');
      expect(saved.owner!.email, 'testowner@gmail.com');
      expect(saved.owner!.phone, isEmpty);
      expect(saved.owner!.address, isEmpty);
    });

    test('clearAllLocalAccountCache removes all prior account and vehicle data for fresh re-login', () async {
      final vehicle = Vehicle(
        id: 'veh_1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
      );
      final owner = Owner(
        fullName: 'Test Owner',
        email: 'deleteduser@gmail.com',
      );

      await AuthService.instance.saveUserData(
        vehicle: vehicle,
        owner: owner,
      );
      expect(await AuthService.instance.isSignedIn(), isTrue);

      await AuthService.instance.clearAllLocalAccountCache();

      expect(await AuthService.instance.isSignedIn(), isFalse);
      expect(await AuthService.instance.getCurrentEmail(), isNull);
      final fresh =
          await AuthService.instance.getSavedUserData('deleteduser@gmail.com');
      expect(fresh.vehicle, isNull);
      expect(fresh.owner, isNull);
      expect(fresh.allVehicles, isEmpty);
    });
  });

  group('OnboardingDetailsScreen Fields Verification', () {
    testWidgets('renders pre-filled read-only email and excludes odometer/phone/address', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingDetailsScreen(
            initialEmail: 'user@drift.io',
            initialName: 'Test Driver',
          ),
        ),
      );

      expect(find.text('Google Account (Email)'), findsOneWidget);
      expect(find.text('user@drift.io'), findsOneWidget);
      expect(find.text('Owner Full Name'), findsOneWidget);
      expect(find.text('Car Name & Model'), findsOneWidget);
      expect(find.text('Registration Number (Optional)'), findsOneWidget);
      expect(find.text('Fuel Type'), findsOneWidget);

      // Verify odometer, phone, and address are removed
      expect(find.text('Current Odometer (km)'), findsNothing);
      expect(find.text('Contact Number'), findsNothing);
      expect(find.text('Registered Address'), findsNothing);
      expect(find.text('Phone'), findsNothing);
      expect(find.text('Address'), findsNothing);
    });

    testWidgets(
      'empty required fields show inline errors without popup snackbar',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const OnboardingDetailsScreen(
              initialEmail: 'user@drift.io',
              initialName: '',
            ),
          ),
        );

        await tester.tap(find.text('Continue'));
        await tester.pump();

        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Please enter your full name.'), findsOneWidget);
        expect(
          find.text('Please enter your car name & model.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'back button from root OnboardingDetailsScreen returns cleanly to SignInScreen',
      (WidgetTester tester) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('drift_is_signed_in', true);
        await prefs.setString('drift_user_email', 'user@drift.io');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const OnboardingDetailsScreen(
              initialEmail: 'user@drift.io',
              initialName: 'Test Driver',
            ),
          ),
        );

        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(SignInScreen), findsOneWidget);
        expect(await AuthService.instance.isSignedIn(), isFalse);
      },
    );
  });
}
