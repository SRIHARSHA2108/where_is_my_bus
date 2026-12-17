// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:where_is_my_bus/main.dart';
import 'package:where_is_my_bus/app.dart' as bus_app;

void main() {
  test('greeting follows local time periods', () {
    expect(bus_app.greetingKeyForHour(8), 'Good Morning,');
    expect(bus_app.greetingKeyForHour(14), 'Good Afternoon,');
    expect(bus_app.greetingKeyForHour(19), 'Good Evening,');
  });

  testWidgets('opens with branded splash and continues to welcome', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const WhereIsMyBusApp());

    expect(find.text('WHERE IS MY BUS'), findsOneWidget);
    expect(find.text('Your journey, right on time.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WELCOME TO\nKSRTC'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('changes the complete interface to Kannada and Hindi', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const WhereIsMyBusApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('ಕನ್ನಡ'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ಕೆಎಸ್‌ಆರ್‌ಟಿಸಿಗೆ\nಸ್ವಾಗತ'), findsOneWidget);
    expect(find.text('ಖಾತೆ ರಚಿಸಿ'), findsOneWidget);

    await tester.tap(find.text('ಕನ್ನಡ'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('हिन्दी'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('केएसआरटीसी में\nआपका स्वागत है'), findsOneWidget);
    expect(find.text('खाता बनाएं'), findsOneWidget);
  });

  testWidgets('floating SOS asks for confirmation before calling 112', (
    WidgetTester tester,
  ) async {
    bus_app.LanguageStore.selected.value = 'en';
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => bus_app.LanguageScope(child: child!),
        home: const bus_app.DashboardScreen(),
      ),
    );

    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency SOS'), findsNothing);
  });

  testWidgets('signed-up user name replaces the placeholder account name', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    bus_app.LanguageStore.selected.value = 'en';
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => bus_app.LanguageScope(child: child!),
        home: const bus_app.SignUpScreen(),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ananya Rao');
    await tester.enterText(fields.at(1), 'ananya@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Ananya Rao 👋'), findsOneWidget);
    expect(find.text('Ananya Rao', skipOffstage: false), findsOneWidget);
    expect(
      find.text('ananya@example.com', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.textContaining('Rahul'), findsNothing);
  });

  testWidgets('username login is used as the dashboard display name', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    bus_app.LanguageStore.selected.value = 'en';
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => bus_app.LanguageScope(child: child!),
        home: const bus_app.SignInScreen(),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sriharshan');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text('Login').last);
    await tester.pumpAndSettle();

    expect(find.text('Sriharshan 👋'), findsOneWidget);
    expect(find.textContaining('Rahul'), findsNothing);
  });

  testWidgets('profile ticket action opens working ticket details', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Ananya Rao',
      'user_identity': 'ananya@example.com',
    });
    bus_app.LanguageStore.selected.value = 'en';
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => bus_app.LanguageScope(child: child!),
        home: const bus_app.DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pump();
    await tester.tap(find.text('My Tickets'));
    await tester.pumpAndSettle();

    expect(find.textContaining('B-24 ·'), findsOneWidget);
    await tester.tap(find.textContaining('B-24 ·'));
    await tester.pumpAndSettle();
    expect(find.text('Ticket Details'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment Methods'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google Pay'));
    await tester.pump();
    expect(find.text('Selected'), findsOneWidget);
  });
}
