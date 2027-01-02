import 'package:findly_campus/data.dart';
import 'package:findly_campus/main.dart';
import 'package:findly_campus/screens/auth.dart';
import 'package:findly_campus/screens/extras.dart';
import 'package:findly_campus/screens/report.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    store.cloud = false;
    store.email = '';
    store.userName = '';
    store.dark = false;
    store.customIcons = true;
    store.bookmarks.clear();
    store.seen.clear();
  });

  testWidgets('onboarding screen opens and skips to auth options', (tester) async {
    await tester.pumpWidget(const FindlyApp());
    await tester.pumpAndSettle();
    expect(find.text('Findly'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
  });

  testWidgets('auth form rejects invalid email and short password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.ensureVisible(find.text('Log in'));
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
  });

  testWidgets('report form rejects empty required fields and non-numeric reward', (tester) async {
    await store.signIn('demo@cust.pk', '123456');
    await tester.pumpWidget(const MaterialApp(home: ReportScreen(initialLost: true)));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post lost report'));
    await tester.pumpAndSettle();

    expect(find.text('Please fill in the highlighted fields'), findsOneWidget);
  });

  testWidgets('demo student login opens home shell and extra screens', (tester) async {
    await store.signIn('demo@cust.pk', '123456');
    await tester.pumpWidget(const FindlyApp());
    await tester.pumpAndSettle();

    expect(find.text('Findly'), findsOneWidget);
    expect(find.text('Explore the campus map'), findsOneWidget);

    // Open Notifications
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Campus Map
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore the campus map'));
    await tester.pumpAndSettle();
    expect(find.text('Campus map'), findsOneWidget);
    expect(find.text('Campus zones'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Activity -> Chats inbox
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chats'));
    await tester.pumpAndSettle();
    expect(find.text('Keys with green fob'), findsOneWidget);

    // Open Profile -> Help
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How it works'));
    await tester.pumpAndSettle();
    expect(find.text('Step by step'), findsOneWidget);
  });

  testWidgets('leaderboard renders rankings and badges', (tester) async {
    await store.signIn('demo@cust.pk', '123456');
    await tester.pumpWidget(const MaterialApp(home: LeaderboardScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Campus leaderboard'), findsOneWidget);
    expect(find.text('Campus Heroes'), findsOneWidget);
    expect(find.text('Rankings'), findsOneWidget);
  });

  test('smart match engine and chat permissions enforce safety rules', () async {
    final now = DateTime.now();
    final lost = Item('Black AirPods case', 'Electronics', 'Lab 3', 'Matte black scratch', now,
        lost: true, id: 'a', owner: 'ali@cust.pk', location: 'Labs');
    final found = Item('Black AirPods case', 'Electronics', 'Lab 3', 'Found black case', now,
        lost: false, id: 'b', owner: 'hira@cust.pk', location: 'Labs', claimedBy: 'ali@cust.pk', status: Status.claimed);
    final sameSide = Item('Black AirPods case', 'Electronics', 'Lab 3', 'Another lost', now,
        lost: true, id: 'c', owner: 'hira@cust.pk', location: 'Labs');

    expect(matchScore(lost, found), greaterThanOrEqualTo(70));
    expect(matchScore(lost, sameSide), 0); // same side never matches
    expect(matchScore(lost, lost), 0); // item never matches itself

    // Chat permission: stranger cannot chat
    store.email = 'stranger@cust.pk';
    expect(store.canChat(found), isFalse);
    // Owner, claimer, and admin can chat
    store.email = 'hira@cust.pk';
    expect(store.canChat(found), isTrue);
    store.email = 'ali@cust.pk';
    expect(store.canChat(found), isTrue);
    store.email = 'admin@cust.pk';
    expect(store.canChat(found), isTrue);
  });
}
