import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/ui/screens/auth/sign_in_screen.dart';
import 'package:drift/ui/screens/auth/splash_screen.dart';
import 'package:drift/ui/screens/main_screen.dart';
import 'package:drift/ui/screens/profile/user_profile_screen.dart';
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
      await tester.pumpAndSettle();

      expect(find.byType(UserProfileScreen), findsOneWidget);
      expect(find.text('Sumit Saha'), findsWidgets);
      expect(find.text('sumit@example.com'), findsWidgets);
      expect(find.text('My Vehicles (1)'), findsOneWidget);
      expect(find.text('Sign Out of Drift'), findsOneWidget);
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

      await tester.pump(const Duration(milliseconds: 2450));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FadeTransition), findsWidgets);

      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });
}
