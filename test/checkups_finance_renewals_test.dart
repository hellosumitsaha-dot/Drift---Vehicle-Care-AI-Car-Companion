import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/core/models/vehicle_model.dart';
import 'package:drift/core/utils/date_helpers.dart';
import 'package:drift/core/utils/finance_report_helper.dart';
import 'package:drift/ui/screens/home/home_screen.dart';
import 'package:drift/ui/screens/maintenance/maintenance_screen.dart';
import 'package:drift/ui/screens/profile/profile_screen.dart';
import 'package:drift/ui/widgets/quick_modals.dart';

void main() {
  group('DateHelpers & FinanceReportHelper Unit Tests', () {
    test('daysLeftUntil and formatTimeLeft compute accurate countdowns', () {
      final now = DateTime(2026, 11, 27);
      expect(DateHelpers.daysLeftUntil('', now: now), isNull);
      expect(DateHelpers.formatTimeLeft('', now: now), 'Not set');
      expect(DateHelpers.formatTimeLeft('2026-11-27', now: now), 'Due today');
      expect(DateHelpers.formatTimeLeft('2026-11-28', now: now), '1 day left');
      expect(DateHelpers.formatTimeLeft('2026-12-12', now: now), '15 days left');
      expect(DateHelpers.formatTimeLeft('2026-11-25', now: now), 'Expired 2d ago');
      expect(DateHelpers.formatTimeLeft('2027-02-27', now: now), '3m 2d left');
    });

    test('FinanceReportHelper aggregates monthly totals and 6-month buckets', () {
      final records = [
        ServiceRecord(
          id: '1',
          vehicleId: 'v1',
          title: 'Brake Check',
          serviceDate: '2026-11-10',
          costAmount: 2500,
        ),
        ServiceRecord(
          id: '2',
          vehicleId: 'v1',
          title: 'Wiper Blades',
          serviceDate: '2026-11-22',
          costAmount: 800,
        ),
        ServiceRecord(
          id: '3',
          vehicleId: 'v1',
          title: 'Alignment',
          serviceDate: '2026-10-15',
          costAmount: 1200,
        ),
      ];

      final nov = DateTime(2026, 11, 1);
      final oct = DateTime(2026, 10, 1);

      expect(FinanceReportHelper.totalForMonth(records, nov), 3300);
      expect(FinanceReportHelper.recordsForMonth(records, nov).length, 2);
      expect(FinanceReportHelper.totalForMonth(records, oct), 1200);
      expect(FinanceReportHelper.totalAllTime(records), 4500);

      final buckets = FinanceReportHelper.lastSixMonths(records, anchorMonth: nov);
      expect(buckets.length, 6);
      expect(buckets.last.total, 3300);
      expect(buckets[4].total, 1200);
    });
  });

  group('Simplified Checkups, Cost Capture & Manual Renewals UI Tests', () {
    testWidgets('HomeScreen displays checkup, monthly spend, and manual renewals without odometer',
        (WidgetTester tester) async {
      final vehicle = Vehicle(
        id: 'v1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
        pucExpiryDate: DateHelpers.toIsoDate(
          DateTime.now().add(const Duration(days: 20)),
        ),
      );
      final owner = Owner(fullName: 'Aarav Patel', email: 'aarav@example.com');
      final reminder = Reminder(
        id: 'r1',
        vehicleId: 'v1',
        title: 'Engine Mount Inspection',
        dueDate: DateHelpers.toIsoDate(
          DateTime.now().add(const Duration(days: 5)),
        ),
      );
      final expense = ServiceRecord(
        id: 's1',
        vehicleId: 'v1',
        title: 'AC Filter Change',
        serviceDate: DateHelpers.toIsoDate(DateTime.now()),
        costAmount: 1450,
      );

      Reminder? completedTarget;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeScreen(
              vehicle: vehicle,
              owner: owner,
              vehicles: [vehicle],
              reminders: [reminder],
              expenses: [expense],
              onNavigateTab: (_) {},
              onOpenVehicleSelector: () {},
              onAddVehicle: () {},
              onAddReminder: () {},
              onCompleteReminder: (r) => completedTarget = r,
              onLogExpense: () {},
              onEditPuc: () {},
              onEditInsurance: () {},
              onEditDl: () {},
            ),
          ),
        ),
      );

      expect(find.text('Hi, Aarav'), findsOneWidget);
      expect(find.byType(PageView), findsOneWidget);
      expect(find.text('Engine Mount Inspection'), findsOneWidget);
      expect(find.text('₹ 1,450'), findsOneWidget);
      expect(find.text('20 days left'), findsOneWidget);
      expect(find.text('Not set'), findsNWidgets(2)); // Insurance & DL unset

      // No odometer / fuel / telemetry clutter
      expect(find.textContaining('Odometer'), findsNothing);
      expect(find.textContaining('km'), findsNothing);

      // Tapping Complete fires completion handler for cost entry
      await tester.tap(find.text('Complete'));
      await tester.pump();
      expect(completedTarget?.id, 'r1');
    });

    testWidgets('HomeBannerCarousel is contained and image-only',
        (WidgetTester tester) async {
      final vehicle = Vehicle(
        id: 'v1',
        name: 'Honda City',
        registrationNumber: 'MH01AB1234',
        fuelType: 'Petrol',
      );
      final owner = Owner(fullName: 'Aarav Patel', email: 'aarav@example.com');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeScreen(
              vehicle: vehicle,
              owner: owner,
              vehicles: [vehicle],
              reminders: const [],
              expenses: const [],
              onNavigateTab: (_) {},
              onOpenVehicleSelector: () {},
              onAddVehicle: () {},
              onAddReminder: () {},
              onCompleteReminder: (_) {},
              onLogExpense: () {},
              onEditPuc: () {},
              onEditInsurance: () {},
              onEditDl: () {},
            ),
          ),
        ),
      );

      final bannerFinder = find.byType(PageView);
      final screenWidth = tester.getSize(find.byType(Scaffold)).width;
      expect(tester.getSize(bannerFinder).width, closeTo(screenWidth - 42, 4));
      expect(
        find.descendant(of: bannerFinder, matching: find.byType(Text)),
        findsNothing,
      );

      await tester.drag(bannerFinder, const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: bannerFinder, matching: find.byType(Image)),
        findsOneWidget,
      );
    });

    testWidgets('MaintenanceScreen switches cleanly between Checkups and Monthly Report',
        (WidgetTester tester) async {
      final vehicle = Vehicle(
        id: 'v1',
        name: 'Tata Nexon',
        registrationNumber: 'KA01XY9999',
        fuelType: 'Electric',
      );
      final reminder = Reminder(
        id: 'r1',
        vehicleId: 'v1',
        title: 'Coolant Top-Up',
        dueDate: DateHelpers.toIsoDate(
          DateTime.now().add(const Duration(days: 3)),
        ),
      );
      final expense = ServiceRecord(
        id: 's1',
        vehicleId: 'v1',
        title: 'Wheel Alignment',
        serviceDate: DateHelpers.toIsoDate(DateTime.now()),
        costAmount: 950,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MaintenanceScreen(
              vehicle: vehicle,
              reminders: [reminder],
              expenses: [expense],
              onOpenVehicleSelector: () {},
              onAddVehicle: () {},
              onAddReminder: () {},
              onEditReminder: (_) {},
              onDeleteReminder: (_) {},
              onCompleteReminder: (_) {},
              onLogExpense: () {},
              onDeleteExpense: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Coolant Top-Up'), findsOneWidget);
      expect(find.text('Mark Completed & Enter Cost'), findsOneWidget);

      // Switch to Monthly Report
      await tester.tap(find.text('Monthly Report'));
      await tester.pumpAndSettle();

      expect(find.text('TOTAL SPENT'), findsOneWidget);
      expect(find.text('₹ 950'), findsWidgets);
      expect(find.text('Wheel Alignment'), findsOneWidget);
    });

    testWidgets('QuickModals.showLogCostSheet captures cost for completed repair checkup',
        (WidgetTester tester) async {
      String? savedTitle;
      double? savedCost;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  QuickModals.showLogCostSheet(
                    context: ctx,
                    completedReminderTitle: 'Brake Pad Check',
                    onSubmit: (title, cost, isoDate, notes) {
                      savedTitle = title;
                      savedCost = cost;
                    },
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Complete Checkup Session'), findsOneWidget);
      expect(find.text('Session Cost (₹)'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '2850');
      await tester.tap(find.text('Mark Completed & Save Cost'));
      await tester.pumpAndSettle();

      expect(savedTitle, 'Brake Pad Check');
      expect(savedCost, 2850.0);
    });

    testWidgets('QuickModals.showRenewalEditorSheet calculates future date from days/months left',
        (WidgetTester tester) async {
      String? savedIso;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  QuickModals.showRenewalEditorSheet(
                    context: ctx,
                    label: 'PUC',
                    currentIsoDate: '',
                    onSaveIsoDate: (iso) => savedIso = iso,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('PUC Renewal'), findsOneWidget);
      await tester.tap(find.text('3m'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final expected = DateHelpers.toIsoDate(
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)
            .add(const Duration(days: 90)),
      );
      expect(savedIso, expected);
    });

    testWidgets('ProfileScreen displays per-vehicle PUC/Insurance and account DL without odometer',
        (WidgetTester tester) async {
      final vehicleA = Vehicle(
        id: 'vA',
        name: 'Honda City',
        registrationNumber: 'MH01AA1111',
        fuelType: 'Petrol',
        pucExpiryDate: DateHelpers.toIsoDate(
          DateTime.now().add(const Duration(days: 10)),
        ),
      );
      final owner = Owner(fullName: 'Riya Sen', email: 'riya@example.com');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfileScreen(
              vehicle: vehicleA,
              owner: owner,
              onOpenVehicleSelector: () {},
              onAddVehicle: () {},
              onEditVehicle: () {},
              onArchiveVehicle: () {},
              onEditPuc: () {},
              onEditInsurance: () {},
              onEditDl: () {},
            ),
          ),
        ),
      );

      expect(find.text('PUC Renewal'), findsOneWidget);
      expect(find.text('Insurance Renewal'), findsOneWidget);
      expect(find.text('Driving Licence (DL)'), findsOneWidget);
      expect(find.text('10 days left'), findsOneWidget);
      expect(find.text('Not set'), findsNWidgets(2));
      expect(find.textContaining('Odometer'), findsNothing);
    });
  });
}
