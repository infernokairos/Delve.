import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:delve/main.dart';
import 'package:delve/providers/auth_provider.dart';
import 'package:delve/providers/vocab_providers.dart';
import 'package:delve/services/dictionary_service.dart';
import 'package:delve/widgets/delve_logo.dart';
import 'package:delve/widgets/google_g_logo.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('First screen is minimal Google-only login',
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

    expect(find.byType(DelveLogo), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.byType(GoogleGLogo), findsOneWidget);
    expect(find.text('Email'), findsNothing);
    expect(find.text('Password'), findsNothing);
    expect(find.text('Create account'), findsNothing);
  });

  testWidgets('Signed-in mobile opens clean Home & Deck Habit without placeholder data',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (_) => AuthNotifier(
              const AuthState(
                isSignedIn: true,
                uid: 'u_test',
                email: 'test@example.com',
                displayName: 'Test User',
                firebaseConfigured: true,
              ),
            ),
          ),
        ],
        child: const DelveApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('pellucid'), findsNothing);
    expect(find.text('Deck #1'), findsOneWidget);
    expect(find.text('Archive Check'), findsOneWidget);
    expect(find.text('Deck Habit'), findsOneWidget);
    expect(find.text('0d streak • 0 achieved'), findsOneWidget);

    await tester.ensureVisible(find.text('Deck Habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deck Habit'));
    await tester.pumpAndSettle();
    expect(find.text('Deck Completion'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Decks'));
    await tester.pumpAndSettle();
    expect(find.text('Deck #1'), findsOneWidget);
  });

  testWidgets('Desktop signed-in shell navigates Today -> Decks -> New Slip and View Deck',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (_) => AuthNotifier(
              const AuthState(
                isSignedIn: true,
                uid: 'u_test',
                email: 'test@example.com',
                displayName: 'Test User',
                firebaseConfigured: true,
              ),
            ),
          ),
        ],
        child: const DelveApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Go to New Slip tab and verify part-of-speech selectors
    await tester.tap(find.text('New Slip').first);
    await tester.pumpAndSettle();
    expect(find.text('Word'), findsOneWidget);
    expect(find.text('Noun'), findsOneWidget);
    expect(find.text('Verb'), findsOneWidget);
    expect(find.text('Adjective'), findsOneWidget);

    // Add a real slip with notes
    await tester.enterText(find.widgetWithText(TextField, 'Word'), 'lucid');
    await tester.enterText(
      find.widgetWithText(TextField, 'Meaning'),
      'Clear and easy to understand.',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes (optional, e.g. Telugu word)'),
      'స్పష్టమైన',
    );
    await tester.tap(find.text('Save Slip'));
    await tester.pumpAndSettle();

    // Back to Today -> tap View Deck to inspect the slip and note
    await tester.tap(find.text('Today').first);
    await tester.pumpAndSettle();
    expect(find.text('View Deck'), findsOneWidget);
    await tester.tap(find.text('View Deck'));
    await tester.pumpAndSettle();
    expect(find.text('lucid'), findsOneWidget);
    expect(find.text('స్పష్టమైన'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Verify Word suggestions setting exists and can be turned off
    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Word suggestions'), findsOneWidget);
    await tester.tap(find.text('Word suggestions'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.text('Word suggestions')),
    );
    expect(container.read(studyPrefsProvider).autoSuggestions, isFalse);
  });

  test('DictionaryService auto-detects speech, meanings, and examples',
      () async {
    expect(DictionaryService.guessPartOfSpeech('break the ice'), 'phrase');
    expect(DictionaryService.guessPartOfSpeech('quickly'), 'adverb');

    final mockClient = MockClient((request) async {
      final path = request.url.path;
      final q = request.url.queryParameters['sp'];
      if (request.url.host.contains('datamuse')) {
        if (q == 'infiltrate') {
          return http.Response(
            jsonEncode([
              {
                'word': 'infiltrate',
                // Datamuse lists tags alphabetically ('n' before 'v'),
                // while defs are ordered by sense frequency ('v' first!).
                'tags': ['n', 'v'],
                'defs': [
                  'v\t(ambitransitive) To surreptitiously penetrate, enter or gain access to.',
                  'v\t(transitive) To cause to penetrate in this way.',
                  'n\t(pathology) Any undesirable substance that made its way into tissue.',
                ],
              }
            ]),
            200,
          );
        }
        return http.Response(
          jsonEncode([
            {
              'word': 'sophisticated',
              'tags': ['adj'],
              'defs': ['adj\tHaving refined taste or worldly experience.'],
            }
          ]),
          200,
        );
      }
      if (path.endsWith('/infiltrate')) {
        return http.Response(
          jsonEncode([
            {
              'word': 'infiltrate',
              'meanings': [
                {
                  'partOfSpeech': 'noun',
                  'definitions': [
                    {'definition': 'An undesirable substance in tissue.'}
                  ],
                },
                {
                  'partOfSpeech': 'verb',
                  'definitions': [
                    {
                      'definition': 'To enter secretly.',
                      'example': 'Spies tried to infiltrate the agency.',
                    },
                    {'definition': 'To pass through by filtration.'},
                  ],
                },
              ],
            }
          ]),
          200,
        );
      }
      return http.Response(
        jsonEncode([
          {
            'word': 'sophisticated',
            'meanings': [
              {
                'partOfSpeech': 'adjective',
                'definitions': [
                  {
                    'definition': 'Complex and refined in design or taste.',
                    'example': 'She chose a sophisticated black coat.',
                  }
                ],
              }
            ],
          }
        ]),
        200,
      );
    });

    final sophisticated = await DictionaryService.lookupWord(
      'sophisticated',
      client: mockClient,
    );
    expect(sophisticated.detectedPartOfSpeech, 'adjective');
    expect(sophisticated.suggestions.isNotEmpty, isTrue);
    expect(
      sophisticated.exampleSuggestions,
      contains('She chose a sophisticated black coat.'),
    );

    final infiltrate = await DictionaryService.lookupWord(
      'infiltrate',
      client: mockClient,
    );
    expect(infiltrate.detectedPartOfSpeech, 'verb');
    expect(infiltrate.suggestions.first.partOfSpeech, 'verb');
  });

  test('Completing a deck marks today achieved & lets Today view it, missing a day resets stage to Day 2',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(delveProvider.notifier);

    for (int i = 1; i <= 6; i++) {
      await notifier.addSlip(word: 'word$i', meaning: 'meaning $i');
    }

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
    expect(
      container.read(delveProvider).todayReviewedDeck(now)?.id,
      'pkt_1',
    );

    final todayKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    expect(container.read(delveProvider).achievedDates.contains(todayKey), isTrue);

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
