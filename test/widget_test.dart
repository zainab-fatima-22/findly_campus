import 'package:findly_campus/data.dart';
import 'package:findly_campus/main.dart';
import 'package:findly_campus/screens/extras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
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
}
