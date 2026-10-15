import 'package:danivix/features/interactive/domain/entities/interactive_story.dart';
import 'package:danivix/features/interactive/domain/repositories/interactive_repository.dart';
import 'package:danivix/features/interactive/presentation/providers/interactive_providers.dart';
import 'package:danivix/features/interactive/presentation/screens/character_customization_screen.dart';
import 'package:danivix/features/interactive/presentation/screens/character_selection_screen.dart';
import 'package:danivix/features/interactive/presentation/screens/decision_screen.dart';
import 'package:danivix/features/interactive/presentation/screens/enter_movie_screen.dart';
import 'package:danivix/features/interactive/presentation/screens/interactive_player_screen.dart';
import 'package:danivix/features/interactive/presentation/screens/story_ending_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const character = InteractiveCharacter(
  id: 'character-id',
  name: 'Traveler',
  description: 'An explorer.',
  role: 'Explorer',
  customizationConfig: {
    'display_name': {'type': 'string', 'max_length': 20},
    'outfit': {
      'options': ['Violet Cloak'],
    },
  },
);
const choice = StoryChoice(id: 'choice-id', text: 'Enter the gate');
const decision = StoryDecision(
  id: 'decision-id',
  prompt: 'Will you enter?',
  choices: [choice],
  timeLimitSeconds: 20,
);
const scene = StoryScene(
  id: 'scene-id',
  title: 'Before the Gate',
  description: 'Violet light fills the arch.',
  previewMode: true,
  isEnding: false,
  decision: decision,
);
const ending = StoryScene(
  id: 'ending-id',
  title: 'Arrival',
  description: '',
  previewMode: true,
  isEnding: true,
  endingTitle: 'A Different Dawn',
  endingDescription: 'You found a new world.',
);
const fixtureStory = InteractiveStory(
  id: 'story-id',
  movieId: 'movie-id',
  title: 'The Last Gate',
  description: 'An original development story.',
  version: 1,
  characters: [character],
  estimatedDurationMinutes: 8,
);

class FakeInteractiveRepository implements InteractiveRepository {
  bool rejectCustomization = false;
  InteractiveSession active = const InteractiveSession(
    id: 'session-id',
    storyId: 'story-id',
    status: 'active',
    selectedCharacter: character,
    currentScene: scene,
    choices: [],
  );

  @override
  Future<InteractiveSession> choose(
    String sessionId,
    String decisionId,
    String choiceId,
  ) async => active;
  @override
  Future<InteractiveSession> createSession(String storyId) async => active;
  @override
  Future<InteractiveSession> restart(String sessionId) async => active;
  @override
  Future<InteractiveSession?> resumeSession(String storyId) async => active;
  @override
  Future<void> saveCustomization(
    String sessionId,
    Map<String, dynamic> attributes,
  ) async {
    if (rejectCustomization &&
        (attributes['display_name'] as String? ?? '').isEmpty) {
      throw Exception('invalid');
    }
  }

  @override
  Future<InteractiveSession> selectCharacter(
    String sessionId,
    String characterId,
  ) async => active;
  @override
  Future<InteractiveSession> session(String sessionId) async => active;
  @override
  Future<InteractiveSession> start(String sessionId) async => active;
  @override
  Future<InteractiveStory> story(String storyId) async => fixtureStory;
  @override
  Future<InteractiveStory> storyForMovie(String movieId) async => fixtureStory;
}

Widget testApp(Widget child, FakeInteractiveRepository repository) =>
    ProviderScope(
      overrides: [
        interactiveRepositoryProvider.overrideWithValue(repository),
        interactiveStoryProvider.overrideWith((ref, movieId) => fixtureStory),
        interactiveStoryProviderById.overrideWith(
          (ref, storyId) => fixtureStory,
        ),
        interactiveSessionProvider.overrideWith(
          (ref, sessionId) => repository.active,
        ),
      ],
      child: MaterialApp(home: child),
    );

void main() {
  testWidgets('Enter Movie explains choices and duration', (tester) async {
    await tester.pumpWidget(
      testApp(
        const EnterMovieScreen(movieId: 'movie-id'),
        FakeInteractiveRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('The Last Gate'), findsOneWidget);
    expect(find.textContaining('About 8 minutes'), findsOneWidget);
    expect(find.text('Start Your Journey'), findsOneWidget);
    expect(find.text('Resume saved journey'), findsOneWidget);
  });

  testWidgets('character selection renders supported roles', (tester) async {
    await tester.pumpWidget(
      testApp(
        const CharacterSelectionScreen(
          storyId: 'story-id',
          sessionId: 'session-id',
        ),
        FakeInteractiveRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Traveler'), findsOneWidget);
    expect(find.textContaining('Explorer'), findsOneWidget);
  });

  testWidgets('customization rejects incomplete supported presets', (
    tester,
  ) async {
    final repository = FakeInteractiveRepository()..rejectCustomization = true;
    await tester.pumpWidget(
      testApp(
        const CharacterCustomizationScreen(sessionId: 'session-id'),
        repository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Next'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Complete each supported customization.'), findsOneWidget);
  });

  testWidgets('interactive player labels development preview mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const InteractivePlayerScreen(sessionId: 'session-id'),
        FakeInteractiveRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Development text-preview scene'),
      300,
    );
    expect(find.text('Before the Gate'), findsOneWidget);
    expect(find.text('Development text-preview scene'), findsOneWidget);
    expect(find.text('Enter the gate'), findsOneWidget);
  });

  testWidgets('decision screen displays countdown and available choices', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const DecisionScreen(sessionId: 'session-id'),
        FakeInteractiveRepository(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(find.text('Will you enter?'), 300);
    expect(find.text('Will you enter?'), findsOneWidget);
    expect(find.text('Enter the gate'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('ending displays summary and recorded path', (tester) async {
    final repository = FakeInteractiveRepository();
    repository.active = const InteractiveSession(
      id: 'session-id',
      storyId: 'story-id',
      status: 'completed',
      selectedCharacter: character,
      currentScene: ending,
      choices: [
        RecordedChoice(prompt: 'Will you enter?', choiceText: 'Enter the gate'),
      ],
    );
    await tester.pumpWidget(
      testApp(const StoryEndingScreen(sessionId: 'session-id'), repository),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('A Different Dawn'), 300);
    expect(find.text('A Different Dawn'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Enter the gate'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Watch Again'), findsOneWidget);
  });
}
