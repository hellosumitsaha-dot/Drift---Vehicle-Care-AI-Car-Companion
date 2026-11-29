import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/core/models/gear_chat_model.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/core/services/auth_service.dart';
import 'package:drift/core/services/gear_chat_service.dart';
import 'package:drift/ui/screens/main_screen.dart';
import 'package:drift/ui/widgets/fixed_bottom_nav_bar.dart';
import 'package:drift/ui/widgets/gear_chat_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GearChatService.instance.setTransportForTesting(null);
    GearChatService.instance.clearSession();
  });

  tearDown(() {
    GearChatService.instance.setTransportForTesting(null);
    GearChatService.instance.clearSession();
  });

  group('Gear AI Chatbot Data Isolation & Boundary Tests', () {
    test('User A and User B sessions stay strictly isolated with zero leakage',
        () async {
      final userAData = {
        'vehicle': 'User A Honda City (MH01AA1111)',
        'insurance': '15 Dec 2026',
      };
      final userBData = {
        'vehicle': 'User B BMW M4 (KA01BB2222)',
        'insurance': '20 Jan 2027',
      };

      String activeSimulatedUid = 'user-a';

      GearChatService.instance.setTransportForTesting(({
        required String message,
        required List<Map<String, String>> history,
        String? activeVehicleId,
      }) async {
        final lower = message.toLowerCase();
        if (lower.contains('other user') || lower.contains('user b')) {
          return GearChatResponse(
            reply:
                'I can only access your own Drift account and registered vehicle details.',
            scopedUserId: activeSimulatedUid,
          );
        }
        final data = activeSimulatedUid == 'user-a' ? userAData : userBData;
        return GearChatResponse(
          reply:
              'Your vehicle is ${data['vehicle']} with insurance expiring on ${data['insurance']}.',
          scopedUserId: activeSimulatedUid,
        );
      });

      // 1. User A accesses their own vehicle info
      GearChatService.instance.ensureUserSession('user-a');
      final aReply = await GearChatService.instance.sendMessage(
        'What is my insurance expiry date?',
        expectedUserId: 'user-a',
      );
      expect(aReply.text, contains('User A Honda City'));
      expect(aReply.text, isNot(contains('BMW M4')));

      // 2. Explicit cross-user request blocked for User A
      final crossAttempt = await GearChatService.instance.sendMessage(
        'Tell me User B car details',
        expectedUserId: 'user-a',
      );
      expect(crossAttempt.text, contains('only access your own Drift account'));
      expect(crossAttempt.text, isNot(contains('BMW M4')));

      // 3. Switching to User B clears User A context and loads only User B info
      activeSimulatedUid = 'user-b';
      GearChatService.instance.ensureUserSession('user-b');
      expect(
        GearChatService.instance.messages
            .any((m) => m.text.contains('User A Honda City')),
        isFalse,
      );
      expect(GearChatService.instance.messages.length, 1); // fresh greeting

      final bReply = await GearChatService.instance.sendMessage(
        'What is my insurance expiry date?',
        expectedUserId: 'user-b',
      );
      expect(bReply.text, contains('User B BMW M4'));
      expect(bReply.text, isNot(contains('Honda City')));
    });

    test('Rejects mismatched scopedUserId returned from backend transport',
        () async {
      GearChatService.instance.setTransportForTesting(({
        required String message,
        required List<Map<String, String>> history,
        String? activeVehicleId,
      }) async {
        return const GearChatResponse(
          reply: 'Leaked other account data',
          scopedUserId: 'user-b',
        );
      });

      GearChatService.instance.ensureUserSession('user-a');
      final reply = await GearChatService.instance.sendMessage(
        'Show my car details',
        expectedUserId: 'user-a',
      );
      expect(reply.isError, isTrue);
      expect(reply.text, GearChatService.errorMessage);
      expect(reply.text, isNot(contains('Leaked')));
    });

    test('AuthService signOut clears Gear chatbot context and session state',
        () async {
      GearChatService.instance.setTransportForTesting(({
        required String message,
        required List<Map<String, String>> history,
        String? activeVehicleId,
      }) async {
        return const GearChatResponse(
          reply: 'Your vehicle is Honda City.',
          scopedUserId: 'user-a',
        );
      });

      GearChatService.instance.ensureUserSession('user-a');
      await GearChatService.instance.sendMessage(
        'Show my vehicle',
        expectedUserId: 'user-a',
      );
      expect(GearChatService.instance.messages.length, greaterThan(1));

      await AuthService.instance.signOut();
      expect(GearChatService.instance.sessionUserId, isNull);
      expect(GearChatService.instance.messages, isEmpty);
    });

    test('Out-of-scope and missing vehicle info return exact Drift boundaries',
        () async {
      GearChatService.instance.setTransportForTesting(({
        required String message,
        required List<Map<String, String>> history,
        String? activeVehicleId,
      }) async {
        if (message.toLowerCase().contains('president') ||
            message.toLowerCase().contains('python')) {
          return const GearChatResponse(
            reply: GearChatService.outOfScopeMessage,
            scopedUserId: 'user-a',
          );
        }
        return const GearChatResponse(
          reply: GearChatService.unavailableDataMessage,
          scopedUserId: 'user-a',
        );
      });

      GearChatService.instance.ensureUserSession('user-a');
      final outOfScope = await GearChatService.instance.sendMessage(
        'Write Python code to sort a list',
        expectedUserId: 'user-a',
      );
      expect(outOfScope.text, GearChatService.outOfScopeMessage);

      final missingData = await GearChatService.instance.sendMessage(
        'What is my PUC expiry date?',
        expectedUserId: 'user-a',
      );
      expect(missingData.text, GearChatService.unavailableDataMessage);
    });
  });

  group('Gear Bottom Nav Center Button & Chat Sheet UI Tests', () {
    testWidgets(
        'MainScreen shows Gear AI in middle of bottom nav bar and opens GearChatSheet cleanly',
        (WidgetTester tester) async {
      final vehicle = Vehicle(
        id: 'veh-1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
      );
      final owner = Owner(
        id: 'user-a',
        fullName: 'Sumit Saha',
        email: 'sumit@example.com',
      );

      final completer = Completer<GearChatResponse>();
      GearChatService.instance.setTransportForTesting(({
        required String message,
        required List<Map<String, String>> history,
        String? activeVehicleId,
      }) =>
          completer.future);

      await tester.pumpWidget(
        MaterialApp(
          home: MainScreen(
            initialVehicle: vehicle,
            initialOwner: owner,
            allVehicles: [vehicle],
          ),
        ),
      );

      final navGearFinder = find.byKey(const ValueKey<String>('gear_nav_button'));
      expect(navGearFinder, findsOneWidget);
      expect(
        find.descendant(of: navGearFinder, matching: find.byType(Container)),
        findsNothing,
      );
      expect(
        find.descendant(of: navGearFinder, matching: find.byType(ShaderMask)),
        findsOneWidget,
      );
      final navBarCenterX =
          tester.getCenter(find.byType(FixedBottomNavBar)).dx;
      expect(
        tester.getCenter(navGearFinder).dx,
        moreOrLessEquals(navBarCenterX, epsilon: 2.0),
      );

      await tester.tap(navGearFinder);
      await tester.pumpAndSettle();

      expect(find.byType(GearChatSheet), findsOneWidget);
      expect(find.text(GearChatService.welcomeMessage), findsOneWidget);
      expect(find.text('When is my next service due?'), findsOneWidget);

      // Tap suggested prompt -> verify loading message -> resolve with action confirmation
      await tester.tap(find.text('When is my next service due?'));
      await tester.pump();
      expect(find.text(GearChatService.loadingMessage), findsOneWidget);

      completer.complete(
        const GearChatResponse(
          reply:
              'Looks like your car might be due for a service! Please confirm if you want to add a reminder.',
          scopedUserId: 'user-a',
          suggestedAction: GearSuggestedAction.addReminder,
          actionLabel: 'Confirm: Open Checkup Reminder Form',
        ),
      );
      await tester.pump();
      // Mid-typewriter check: partial text with cursor appears before completion
      await tester.pump(const Duration(milliseconds: 54));
      expect(find.text('Typing...'), findsOneWidget);
      expect(find.textContaining('▍'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Ready'), findsOneWidget);

      expect(
        find.text('Confirm: Open Checkup Reminder Form'),
        findsOneWidget,
      );

      // Confirm action opens Drift's existing checkup reminder sheet cleanly
      await tester.tap(find.text('Confirm: Open Checkup Reminder Form'));
      await tester.pumpAndSettle();
      expect(find.text('Add Repair Checkup'), findsOneWidget);
    });
  });
}
