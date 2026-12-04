import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/controls/app_search_field.dart';
import 'package:danivix/core/widgets/navigation/app_bottom_navigation.dart';
import 'package:danivix/features/community/presentation/reader_hubs.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:danivix/features/writing/domain/text_story.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/widgets/story_cover.dart';
import 'package:danivix/features/writing/presentation/widgets/story_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final stories = [
    story('mystery', 'The Quiet Archive', 'Ari', 'Mystery'),
    story('fantasy', 'The Glass Kingdom', 'Zoe', 'Fantasy'),
    story('drama', 'After the Last Train', 'Mika', 'Drama'),
  ];

  testWidgets('library filters loaded stories by title, author, and genre', (
    tester,
  ) async {
    await tester.pumpWidget(libraryApp(stories));
    await tester.pumpAndSettle();

    expect(find.text('Discover stories'), findsOneWidget);
    expect(find.text('Every story opens a new world.'), findsOneWidget);
    expect(find.byType(AppSearchField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Zoe');
    await tester.pump();
    expect(find.byKey(const ValueKey('story-tile-fantasy')), findsOneWidget);
    expect(find.byKey(const ValueKey('story-tile-mystery')), findsNothing);
    expect(find.text('1 story found'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.byKey(const ValueKey('story-tile-mystery')), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Drama');
    await tester.pump();
    expect(find.byKey(const ValueKey('story-tile-drama')), findsOneWidget);
    expect(find.byKey(const ValueKey('story-tile-fantasy')), findsNothing);
  });

  testWidgets('genre chips use only feed values and expose selection', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(libraryApp(stories));
    await tester.pumpAndSettle();

    expect(find.text('Fantasy'), findsOneWidget);
    expect(find.text('Mystery'), findsOneWidget);
    expect(find.text('Science fiction'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('story-genre-Mystery')));
    await tester.pump();
    expect(find.byKey(const ValueKey('story-tile-mystery')), findsOneWidget);
    expect(find.byKey(const ValueKey('story-tile-fantasy')), findsNothing);
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('story-genre-Mystery')),
    );
    expect(chip.selected, isTrue);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('story-genre-Mystery')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    semantics.dispose();
  });

  testWidgets('empty filters explain recovery and clear predictably', (
    tester,
  ) async {
    await tester.pumpWidget(libraryApp(stories));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'not in this catalog');
    await tester.pump();
    expect(find.text('No stories match'), findsOneWidget);
    expect(find.text('Try another title, author, or genre.'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(find.text('All published stories'), findsOneWidget);
    expect(find.byKey(const ValueKey('story-tile-mystery')), findsOneWidget);
  });

  testWidgets('library preserves skeleton, empty, and retry states', (
    tester,
  ) async {
    final pending = Completer<List<TextStory>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicStoriesProvider.overrideWith((ref) => pending.future),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const StoriesScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(StoryGridSkeleton), findsOneWidget);
    pending.complete(const []);
    await tester.pumpAndSettle();
    expect(find.text('No published stories yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicStoriesProvider.overrideWith((ref) async {
            attempts++;
            if (attempts == 1) throw Exception('private backend detail');
            return stories;
          }),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const StoriesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Published stories could not be loaded.'), findsOneWidget);
    expect(find.textContaining('private backend detail'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('story-tile-mystery')), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('story covers handle missing and failed images', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Row(
          children: [
            SizedBox(
              width: 120,
              height: 160,
              child: StoryCover(url: '', label: 'Missing cover'),
            ),
            SizedBox(
              width: 120,
              height: 160,
              child: StoryCover(
                url: 'https://invalid.example/cover.jpg',
                label: 'Failed cover',
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('story-cover-missing')), findsOneWidget);
    expect(find.byKey(const ValueKey('story-cover-failed')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final entry in <double, int>{
    320: 2,
    375: 2,
    390: 2,
    768: 3,
    1024: 4,
    1440: 6,
  }.entries) {
    testWidgets('grid uses ${entry.value} columns at width ${entry.key}', (
      tester,
    ) async {
      await setViewport(tester, Size(entry.key, 1200));
      final items = List.generate(
        12,
        (index) => story('$index', 'Story $index', 'Author', 'Mystery'),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(child: StoryGrid(stories: items)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final firstTop = tester
          .getRect(find.byKey(const ValueKey('story-tile-0')))
          .top;
      for (var index = 1; index < entry.value; index++) {
        expect(
          tester.getRect(find.byKey(ValueKey('story-tile-$index'))).top,
          closeTo(firstTop, .01),
        );
      }
      expect(
        tester.getRect(find.byKey(ValueKey('story-tile-${entry.value}'))).top,
        greaterThan(firstTop),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('long story metadata scales in ${theme.brightness.name} mode', (
      tester,
    ) async {
      await setViewport(tester, const Size(320, 900));
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StoryGrid(
                stories: [
                  story(
                    'long',
                    'A Very Long Story Title That Must Remain Accessible',
                    'A Writer With A Long Display Name',
                    'Speculative fiction',
                  ),
                  story('second', 'Second Story', 'Zoe', 'Drama'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.bySemanticsLabel(
          RegExp('A Very Long Story Title That Must Remain Accessible'),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('library content remains above floating navigation', (
    tester,
  ) async {
    await setViewport(tester, const Size(390, 800));
    final items = List.generate(
      10,
      (index) => story('$index', 'Story $index', 'Author', 'Mystery'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [publicStoriesProvider.overrideWith((ref) async => items)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: const StoriesScreen(),
            bottomNavigationBar: DanivixNavigationBar(
              selectedIndex: 1,
              onDestinationSelected: (_) {},
              destinations: AppShell.destinations,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('story-tile-9')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final lastCard = tester.getRect(find.byKey(const ValueKey('story-tile-9')));
    final navigation = tester.getRect(
      find.byKey(const ValueKey('bottom-navigation-capsule')),
    );
    expect(lastCard.bottom, lessThanOrEqualTo(navigation.top));
  });
}

Widget libraryApp(List<TextStory> stories) => ProviderScope(
  overrides: [publicStoriesProvider.overrideWith((ref) async => stories)],
  child: MaterialApp(theme: AppTheme.light, home: const StoriesScreen()),
);

TextStory story(String id, String title, String author, String genre) =>
    TextStory(
      id: id,
      title: title,
      synopsis: 'A published story.',
      coverUrl: '',
      status: 'published',
      genreName: genre,
      ownerName: author,
      ownerProfileId: 'profile-$id',
      ownerUserId: 'user-$id',
      chapters: const [
        TextChapter(
          id: 'chapter',
          title: 'Opening',
          content: 'Text',
          position: 0,
        ),
      ],
    );

Future<void> setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
