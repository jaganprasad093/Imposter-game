import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:imposter_party/app.dart';
import 'package:imposter_party/core/constants/app_constants.dart';
import 'package:imposter_party/core/services/audio_service.dart';
import 'package:imposter_party/core/services/haptic_service.dart';
import 'package:imposter_party/core/services/providers.dart';
import 'package:imposter_party/domain/entities/game_session.dart';
import 'package:imposter_party/domain/entities/player.dart';
import 'package:imposter_party/features/reveal/widgets/flip_secret_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildApp({ProviderContainer? container}) {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    return ProviderScope(
      overrides: [
        audioServiceProvider.overrideWithValue(NoopAudioService()),
        hapticServiceProvider.overrideWithValue(NoopHapticService()),
      ],
      child: const ImposterPartyApp(),
    );
  }

  Future<void> pumpFrames(
    WidgetTester tester, {
    Duration duration = const Duration(milliseconds: 400),
  }) async {
    await tester.pump();
    await tester.pump(duration);
  }

  Future<void> pumpPastSplash(WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(AppConstants.splashDuration);
    await pumpFrames(tester, duration: const Duration(milliseconds: 800));
  }

  testWidgets(
    'Full game flow: Splash -> Home -> Setup -> Reveal -> Gameplay -> Voting -> Results -> Replay',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildApp());
      await tester.pump(const Duration(milliseconds: 200));

      // Splash screen visible
      expect(find.text('IMPOSTER'), findsOneWidget);

      // Wait for splash auto-navigation to Home
      await tester.pump(AppConstants.splashDuration);
      await pumpFrames(tester);

      expect(find.text('PLAY GAME'), findsOneWidget);
      expect(find.text('HOW TO PLAY'), findsOneWidget);

      // Open How to Play sheet and close it
      await tester.tap(find.text('HOW TO PLAY'));
      await pumpFrames(tester);
      expect(find.text('How to Play'), findsOneWidget);
      await tester.tap(find.text('GOT IT'));
      await pumpFrames(tester);

      // Navigate to Setup
      await tester.tap(find.text('PLAY GAME'));
      await pumpFrames(tester);
      expect(find.text('GAME SETUP'), findsOneWidget);

      // Set 3 players using slider or verify default 4 players -> start mission
      await tester.tap(find.text('START MISSION'));
      await pumpFrames(tester);

      // Secret Reveal Screen: 4 players
      expect(find.text('SECRET BRIEFING'), findsOneWidget);
      final Element rootContext = tester.element(find.byType(Scaffold).first);
      final ProviderContainer container = ProviderScope.containerOf(
        rootContext,
      );
      final GameSession session = container
          .read(gameRepositoryProvider)
          .currentSession!;
      expect(session.players.length, 4);

      for (int i = 0; i < session.players.length; i++) {
        final Player current = session.players[i];
        if (i > 0) {
          await tester.tap(find.text('I AM ${current.name.toUpperCase()}'));
          await pumpFrames(tester);
        }

        // Hold to reveal card
        final Finder cardFinder = find.byType(FlipSecretCard);
        expect(cardFinder, findsOneWidget);
        final TestGesture gesture = await tester.startGesture(
          tester.getCenter(cardFinder),
        );
        await tester.pump(const Duration(milliseconds: 280));
        await tester.pump(const Duration(milliseconds: 450));
        if (current.isImposter) {
          expect(find.text('YOU ARE THE IMPOSTER'), findsOneWidget);
        } else {
          expect(find.text(session.secretWord), findsOneWidget);
        }
        await gesture.up();
        await pumpFrames(tester, duration: const Duration(milliseconds: 450));

        final String nextBtn = i == session.players.length - 1
            ? 'START CLUE ROUND'
            : 'HIDE & PASS DEVICE';
        await tester.tap(find.text(nextBtn));
        await pumpFrames(tester);
      }

      // Gameplay screen
      expect(find.text('ROUND 1'), findsOneWidget);
      expect(find.text('START VOTING'), findsOneWidget);
      await tester.tap(find.text('START VOTING'));
      await pumpFrames(tester);

      // Voting screen: all 4 players vote for the actual imposter (imposter votes for first crewmate)
      expect(find.text('ELIMINATION VOTE'), findsOneWidget);
      final Player imposter = session.players.firstWhere(
        (Player p) => p.isImposter,
      );
      final Player firstCrew = session.players.firstWhere(
        (Player p) => !p.isImposter,
      );

      for (int i = 0; i < session.players.length; i++) {
        final Player voter = session.players[i];
        await tester.tap(find.text('CAST MY VOTE'));
        await pumpFrames(tester);

        final Player target = voter.id == imposter.id ? firstCrew : imposter;
        await tester.tap(find.text(target.name));
        await pumpFrames(tester);

        await tester.tap(find.text('LOCK IN VOTE'));
        await pumpFrames(tester);
      }

      // Tally screen -> Reveal Eliminated Player
      expect(find.text('BALLOT RESULTS'), findsOneWidget);
      await tester.tap(find.text('REVEAL ELIMINATED PLAYER'));
      await pumpFrames(tester);

      expect(find.text('IMPOSTER FINAL GUESS'), findsOneWidget);
      await tester.tap(find.text('IMPOSTER FINAL GUESS'));
      await pumpFrames(tester);

      // Results screen: Imposter final guess challenge
      expect(find.text('SUBMIT FINAL GUESS'), findsOneWidget);
      await tester.enterText(find.byType(TextField), session.secretWord);
      await tester.tap(find.text('SUBMIT FINAL GUESS'));
      await pumpFrames(tester);

      // Imposter guessed correctly -> Imposters win!
      expect(find.text('IMPOSTERS WIN!'), findsOneWidget);
      expect(find.text('PLAY AGAIN'), findsOneWidget);

      // Replay
      await tester.ensureVisible(find.text('PLAY AGAIN'));
      await tester.tap(find.text('PLAY AGAIN'));
      await pumpFrames(tester);
      expect(find.text('SECRET BRIEFING'), findsOneWidget);
    },
  );

  testWidgets('Settings screen toggles preferences cleanly', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpPastSplash(tester);

    await tester.tap(find.text('SETTINGS'));
    await pumpFrames(tester);

    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Haptic Feedback'), findsOneWidget);
    expect(find.text('Ambient Music'), findsOneWidget);
    expect(find.text('Midnight Violet'), findsOneWidget);

    await tester.tap(find.text('Midnight Violet'));
    await pumpFrames(tester);
    await tester.tap(find.text('High'));
    await pumpFrames(tester);
  });

  testWidgets(
    'Setup back button returns to Home after returning from Reveal via go',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpPastSplash(tester);

      await tester.tap(find.text('PLAY GAME'));
      await pumpFrames(tester);
      expect(find.text('GAME SETUP'), findsOneWidget);

      await tester.tap(find.text('START MISSION'));
      await pumpFrames(tester);
      expect(find.text('SECRET BRIEFING'), findsOneWidget);

      await tester.tap(find.byTooltip('Back to Setup'));
      await pumpFrames(tester);
      expect(find.text('GAME SETUP'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.arrowLeft));
      await pumpFrames(tester, duration: const Duration(milliseconds: 800));
      expect(find.text('PLAY GAME'), findsOneWidget);
    },
  );
}
