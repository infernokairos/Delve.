import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:delve/main.dart';
import 'package:delve/providers/vocab_providers.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App shows Login page first, handles workflow, then opens Home & Deck Habit',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: DelveApp(),
      ),
    );
    await tester.pumpAndSettle();

    // First screen is Login workflow
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Continue locally without account'), findsOneWidget);

    // Validation check on Sign in
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    // Toggle to Reset password and back
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset password'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to Sign in'));
    await tester.pumpAndSettle();

    // Enter app via local session
    await tester.tap(find.text('Continue locally without account'));
    await tester.pumpAndSettle();

    // App opens with no placeholder demo data
    expect(find.text('pellucid'), findsNothing);
    expect(find.text('Deck #1'), findsOneWidget);
    expect(find.text('Archive Check'), findsOneWidget);
    expect(find.text('Deck Habit'), findsOneWidget);
    expect(find.text('0d streak • 0 achieved'), findsOneWidget);

    // Open read-only Deck Completion calendar dialog
    await tester.ensureVisible(find.text('Deck Habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deck Habit'));
    await tester.pumpAndSettle();
    expect(find.text('Deck Completion'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Decks tab
    await tester.tap(find.byTooltip('Decks'));
    await tester.pumpAndSettle();
    expect(find.text('Deck #1'), findsOneWidget);
  });

  testWidgets('Desktop login workflow opens Today -> Decks -> New Slip and View Deck',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: DelveApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue locally without account'));
    await tester.pumpAndSettle();

    // Go to New Slip tab and verify part-of-speech selectors
    await tester.tap(find.text('New Slip').first);
    await tester.pumpAndSettle();
    expect(find.text('Word'), findsOneWidget);
    expect(find.text('Noun'), findsOneWidget);
    expect(find.text('Verb'), findsOneWidget);
    expect(find.text('Adjective'), findsOneWidget);

    // Add a real slip
    await tester.enterText(find.widgetWithText(TextField, 'Word'), 'lucid');
    await tester.enterText(
      find.widgetWithText(TextField, 'Meaning'),
      'Clear and easy to understand.',
    );
    await tester.tap(find.text('Save Slip'));
    await tester.pumpAndSettle();

    // Back to Today -> tap View Deck to inspect the slip
    await tester.tap(find.text('Today').first);
    await tester.pumpAndSettle();
    expect(find.text('View Deck'), findsOneWidget);
    await tester.tap(find.text('View Deck'));
    await tester.pumpAndSettle();
    expect(find.text('lucid'), findsOneWidget);
  });

  test('Completing a deck marks today achieved & lets Today view it, missing a day resets stage to Day 2',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(delveProvider.notifier);

    // Add 6 slips to create and seal Deck #1
    for (int i = 1; i <= 6; i++) {
      await notifier.addSlip(word: 'word$i', meaning: 'meaning $i');
    }

    // Force Deck #1 due today and complete its first review (Day 2 -> Day 3)
    await notifier.sealOpenPacketNow('pkt_1', dueNow: true);
    final slips = container.read(delveProvider).slipsInPacket('pkt_1');
    await notifier.completePacketReview(
      'pkt_1',
      gotItIds: slips.map((s) => s.id).toSet(),
      missedIds: const {},
    );

    final now = DateTime.now();
    final afterReview = container
        .read(delveProvider)
        .packets
        .firstWhere((p) => p.id == 'pkt_1');
    expect(afterReview.stage, 1);

    // Today screen can still retrieve and view today's reviewed deck!
    expect(
      container.read(delveProvider).todayReviewedDeck(now)?.id,
      'pkt_1',
    );

    final todayKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    expect(container.read(delveProvider).achievedDates.contains(todayKey), isTrue);

    // Simulate missing the Day 3 scheduled review date -> resets stage totally back to 0 (Day 2)
    await notifier.applyMissedDayResets(
      now.add(const Duration(days: 5)),
    );
    final afterMiss = container
        .read(delveProvider)
        .packets
        .firstWhere((p) => p.id == 'pkt_1');
    expect(afterMiss.stage, 0);
  });
}
