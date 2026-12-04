import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/writing/data/reading_preferences_repository.dart';
import 'package:danivix/features/writing/data/reading_progress_repository.dart';
import 'package:danivix/features/writing/domain/reading_preferences.dart';
import 'package:danivix/features/writing/domain/text_story.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/story_screens.dart';
import 'package:danivix/features/writing/presentation/widgets/chapter_reading_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const firstParagraph =
    'The envelope was warm, although the rain had followed Mara all the way home.';

TextStory readerStory({String? content, String? chapterTitle}) => TextStory(
  id: 'reader-story',
  title: 'The Letter from Tomorrow and the Very Long Story Title',
  synopsis: 'A warning arrives early.',
  coverUrl: '',
  status: 'published',
  genreName: 'Mystery',
  ownerName: 'Ari',
  ownerProfileId: 'profile',
  ownerUserId: 'author',
  chapters: [
    TextChapter(
      id: 'chapter-one',
      title:
          chapterTitle ??
          'The Letter That Crossed Every Border Before It Reached Home',
      content:
          content ?? '$firstParagraph\n\nShe read it twice before looking up.',
      position: 0,
    ),
    const TextChapter(
      id: 'chapter-two',
      title: 'Tomorrow',
      content: 'The date had not arrived.',
      position: 1,
    ),
  ],
);

Future<void> pumpReader(
  WidgetTester tester, {
  double width = 390,
  double textScale = 1,
  TextStory? story,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        publicStoryProvider(
          'reader-story',
        ).overrideWith((ref) async => story ?? readerStory()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const StoryReaderScreen(storyId: 'reader-story'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('reading themes and type preferences apply immediately', (
    tester,
  ) async {
    await pumpReader(tester);

    await tester.tap(find.byTooltip('Reading preferences'));
    await tester.pumpAndSettle();
    expect(find.text('Reading preferences'), findsOneWidget);

    await tester.tap(find.text('Sepia'));
    await tester.pump();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      AppReadingPalette.sepia.background,
    );

    final sliders = tester.widgetList<Slider>(find.byType(Slider)).toList();
    sliders[0].onChanged!(24);
    sliders[1].onChanged!(2);
    await tester.pump();
    await tester.tap(find.text('Sans serif'));
    await tester.pump();
    await tester.tap(find.byTooltip('Close reading preferences'));
    await tester.pumpAndSettle();

    final paragraph = tester.widget<Text>(find.text(firstParagraph));
    final span = paragraph.textSpan! as TextSpan;
    final bodySpan = span.children![1] as TextSpan;
    expect(bodySpan.style?.fontSize, 24);
    expect(bodySpan.style?.height, 2);
    expect(bodySpan.style?.fontFamily, 'Outfit');

    final restored = await ReadingPreferencesRepository().load(null);
    expect(restored?.appearance, ReadingAppearance.sepia);
    expect(restored?.fontSize, 24);
    expect(restored?.lineHeight, 2);
    expect(restored?.font, ReadingFont.sansSerif);
  });

  testWidgets('saved preferences and last chapter restore without reloads', (
    tester,
  ) async {
    await ReadingPreferencesRepository().save(
      null,
      const ReadingPreferences(
        appearance: ReadingAppearance.dark,
        fontSize: 20,
      ),
    );
    await ReadingProgressRepository().saveLastChapter(
      null,
      'reader-story',
      'chapter-two',
    );

    await pumpReader(tester);

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      AppReadingPalette.dark.background,
    );
    expect(find.text('Chapter 2 of 2 · Tomorrow'), findsOneWidget);
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
  });

  testWidgets(
    'reader supports first, last, keyboard and hidden-control states',
    (tester) async {
      await pumpReader(tester);

      expect(find.text('Previous chapter'), findsNothing);
      expect(find.text('Next chapter'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('End of story'), findsOneWidget);
      expect(find.text('Next chapter'), findsNothing);
      expect(find.text('Previous chapter'), findsOneWidget);

      await tester.tap(find.byTooltip('Hide reading controls'));
      await tester.pump();
      expect(find.byTooltip('Reading preferences'), findsNothing);
      expect(find.byTooltip('Show reading controls'), findsOneWidget);
      await tester.tap(find.byTooltip('Show reading controls'));
      await tester.pump();
      expect(find.byTooltip('Back from reader'), findsOneWidget);
    },
  );

  for (final width in [320.0, 375.0, 390.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('reader remains constrained and readable at width $width', (
      tester,
    ) async {
      await pumpReader(tester, width: width, textScale: width == 320 ? 2 : 1);

      final column = tester.getRect(
        find.byKey(const ValueKey('reading-column-chapter-one')),
      );
      expect(
        column.width,
        lessThanOrEqualTo(AppStoryLayout.readingColumnMaxWidth),
      );
      expect(find.textContaining('The Letter That Crossed'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('scroll position is persisted and restored approximately', (
    tester,
  ) async {
    final repository = ReadingProgressRepository();
    final story = readerStory(
      content: List.filled(80, firstParagraph).join('\n\n'),
      chapterTitle: 'A Long Chapter',
    );
    final chapter = story.chapters.first;

    Widget page() => ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ChapterReadingPage(
            story: story,
            chapter: chapter,
            chapterIndex: 0,
            preferences: const ReadingPreferences(
              appearance: ReadingAppearance.light,
            ),
            palette: AppReadingPalette.light,
            progressRepository: repository,
            accountId: null,
            onPrevious: null,
            onNext: () {},
            onFinish: () {},
            onPersistenceError: () {},
          ),
        ),
      ),
    );

    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    final scroll = find.byKey(const ValueKey('reading-scroll-chapter-one'));
    await tester.drag(scroll, const Offset(0, -1000));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    final saved = await repository.position(null, story.id, chapter.id);
    expect(saved, isNotNull);
    expect(saved!, greaterThan(0));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    final restored = tester.widget<SingleChildScrollView>(scroll).controller!;
    expect(restored.offset, greaterThan(0));
  });

  testWidgets('empty chapter has an honest readable state', (tester) async {
    await pumpReader(tester, story: readerStory(content: ''));

    expect(find.text('This chapter has no readable text yet.'), findsOneWidget);
    expect(find.text('End of story'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
