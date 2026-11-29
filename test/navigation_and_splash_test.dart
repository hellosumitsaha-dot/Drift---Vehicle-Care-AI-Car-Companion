import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/core/services/auth_service.dart';
import 'package:drift/ui/screens/auth/sign_in_screen.dart';
import 'package:drift/ui/screens/auth/splash_screen.dart';
import 'package:drift/ui/screens/main_screen.dart';
import 'package:drift/ui/screens/profile/user_profile_screen.dart';
import 'package:drift/ui/widgets/delete_account_button.dart';
import 'package:drift/ui/widgets/fixed_bottom_nav_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FixedBottomNavBar Tests', () {
    testWidgets('renders 4 minimalist tabs with labels and hairline top divider',
        (WidgetTester tester) async {
      int tappedIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const Expanded(child: SizedBox()),
                FixedBottomNavBar(
                  selectedIndex: 0,
                  onTabSelected: (idx) => tappedIndex = idx,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.byIcon(Icons.event_note_outlined), findsOneWidget);
      expect(find.byIcon(Icons.directions_car_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Checkups'), findsOneWidget);
      expect(find.text('Renewals'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Verify full-width bar stuck at bottom of screen
      final barFinder = find.byType(FixedBottomNavBar);
      final rect = tester.getRect(barFinder);
      final screenSize = tester.getSize(find.byType(Scaffold));
      expect(rect.left, 0);
      expect(rect.right, screenSize.width);
      expect(rect.bottom, screenSize.height);

      // Verify top border hairline divider exists
      final decoratedContainer = tester.widget<Container>(
        find.descendant(of: barFinder, matching: find.byType(Container)).first,
      );
      final decoration = decoratedContainer.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      expect((decoration.border! as Border).top.width, greaterThan(0));

      // Tap profile icon (index 3)
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(tappedIndex, 3);
    });
  });

  group('MainScreen & UserProfileScreen Tests', () {
    testWidgets(
        'switching to Profile tab shows owner details, vehicles, and sign out',
        (WidgetTester tester) async {
      final vehicle = Vehicle(
        id: 'veh-1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
      );
      final owner = Owner(
        fullName: 'Sumit Saha',
        email: 'sumit@example.com',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MainScreen(
            initialVehicle: vehicle,
            initialOwner: owner,
            allVehicles: [vehicle],
          ),
        ),
      );

      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byType(UserProfileScreen), findsOneWidget);
      await tester.pumpAndSettle();

      expect(find.byType(UserProfileScreen), findsOneWidget);
      expect(find.byType(DeleteAccountButton), findsOneWidget);
      expect(find.text('Sumit Saha'), findsWidgets);
      expect(find.text('sumit@example.com'), findsWidgets);
      expect(find.text('My Vehicles (1)'), findsOneWidget);
      expect(find.text('Sign Out of Drift'), findsOneWidget);
    });

    testWidgets(
        'top-right delete account action confirms, handles retryable errors, and signs out on success',
        (WidgetTester tester) async {
      final vehicle = Vehicle(
        id: 'veh-1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
      );
      final owner = Owner(
        fullName: 'Sumit Saha',
        email: 'sumit@example.com',
      );

      bool shouldFail = true;
      int deleteCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserProfileScreen(
              owner: owner,
              activeVehicle: vehicle,
              vehicles: [vehicle],
              onSwitchVehicle: (_) {},
              onAddVehicle: () {},
              onEditOwnerName: () {},
              onEditDl: () {},
              onDeleteAccount: () async {
                deleteCalls++;
                if (shouldFail) {
                  throw Exception('Network error while deleting');
                }
                await AuthService.instance.clearAllLocalAccountCache();
              },
            ),
          ),
        ),
      );

      // Verify delete button sits in the top-right corner of the profile header
      final deleteButton = find.byKey(const ValueKey<String>('delete_account_button'));
      expect(deleteButton, findsOneWidget);
      final buttonRect = tester.getRect(deleteButton);
      final screenRect = tester.getRect(find.byType(UserProfileScreen));
      expect(buttonRect.center.dx, greaterThan(screenRect.center.dx));
      expect(buttonRect.top, lessThan(100));

      // Open dialog and test retryable failure state
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      expect(find.text('Delete Account?'), findsOneWidget);

      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();
      expect(deleteCalls, 1);
      expect(find.text('Network error while deleting'), findsOneWidget);
      expect(find.byType(UserProfileScreen), findsOneWidget);

      // Retry cleanly and verify navigation to SignInScreen + cleared local cache
      shouldFail = false;
      await AuthService.instance.saveUserData(vehicle: vehicle, owner: owner);
      expect(await AuthService.instance.isSignedIn(), isTrue);

      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();
      expect(deleteCalls, 2);
      expect(await AuthService.instance.isSignedIn(), isFalse);
      expect(await AuthService.instance.getCurrentEmail(), isNull);
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });

  group('SplashScreen Fade Transition Tests', () {
    testWidgets('fade transitions cleanly after animation completes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);

      // Verify black background and centered 1:1 primary logo (no Flutter logo)
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, Colors.black);
      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      final logoImage = tester.widget<Image>(imageFinder);
      expect(
        logoImage.image,
        const AssetImage('assets/logo/drift_logo.png'),
      );
      final logoRect = tester.getRect(imageFinder);
      expect(logoRect.width, closeTo(logoRect.height, 0.01));
      final screenRect = tester.getRect(find.byType(SplashScreen));
      expect(logoRect.center.dx, moreOrLessEquals(screenRect.center.dx, epsilon: 1.0));
      expect(logoRect.center.dy, moreOrLessEquals(screenRect.center.dy, epsilon: 1.0));

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 240));
      expect(find.byType(FadeTransition), findsWidgets);

      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
    });

    testWidgets(
        'incomplete onboarding session returns cleanly to SignInScreen on launch',
        (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('drift_is_signed_in', true);
      await prefs.setBool(AuthService.keyExplicitlySignedOut, false);
      await prefs.setString('drift_user_email', 'incomplete@drift.io');

      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(await AuthService.instance.isSignedIn(), isFalse);
    });
  });
}
