import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/story_screens.dart';
import 'package:danivix/features/writing/presentation/widgets/story_grid.dart';
import 'package:danivix/features/writing/presentation/widgets/story_reader_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_redesign_test.dart' as home_fixture;
import 'reader_experience_test.dart' as reader_fixture;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('two cards fit width $width with text scale $scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(AppStoryLayout.pageInset),
                    child: StoryGrid(
                      stories: [
                        home_fixture.story('one', 'Ari'),
                        home_fixture.story('two', 'Zoe'),
                        home_fixture.story('three', 'Ari'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Rect tile(String id) =>
            tester.getRect(find.byKey(ValueKey('story-tile-$id')));
        final one = tile('one');
        final two = tile('two');
        final three = tile('three');
        expect(one.top, two.top);
        expect(two.left - one.right, closeTo(AppStoryLayout.gridSpacing, .01));
        expect(one.left, AppStoryLayout.pageInset);
        expect(two.right, closeTo(width - AppStoryLayout.pageInset, .01));
        expect(
          three.top,
          closeTo(one.bottom + AppStoryLayout.gridSpacing, .01),
        );
        expect(
          tester.widget<GridView>(find.byType(GridView)).physics,
          isA<NeverScrollableScrollPhysics>(),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('each compact card opens its own story', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: StoryGrid(
              stories: [
                home_fixture.story('one', 'Ari'),
                home_fixture.story('two', 'Zoe'),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/stories/:id/read',
          builder: (_, state) =>
              Scaffold(body: Text('Reading ${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('story-tile-two')));
    await tester.pumpAndSettle();
    expect(find.text('Reading two'), findsOneWidget);
  });

  testWidgets('reader cover and paper share side margins with a small gap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicStoryProvider(
            'story',
          ).overrideWith((ref) async => reader_fixture.story),
          communityRepositoryProvider.overrideWithValue(
            reader_fixture.ReaderRepository(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const StoryReaderScreen(storyId: 'story'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final header = tester.getRect(
      find.byKey(const ValueKey('reader-story-header')),
    );
    final paper = tester.getRect(
      find.byKey(const ValueKey('reader-paper-card')),
    );
    expect(header.left, AppStoryLayout.readerInset);
    expect(header.right, 390 - AppStoryLayout.readerInset);
    expect(paper.left, header.left);
    expect(paper.right, header.right);
    expect(paper.top - header.bottom, AppSpacing.xs);
    expect(tester.takeException(), isNull);
    final pageView = tester.widget<PageView>(find.byType(PageView));
    pageView.controller!.jumpToPage(1);
    await tester.pumpAndSettle();
    expect(find.text('Chapter 2 of 2 · Tomorrow'), findsOneWidget);
  });

  testWidgets('reader header scales without clipping its text', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SizedBox(
              width: 288,
              child: StoryReaderHeader(story: reader_fixture.story),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
