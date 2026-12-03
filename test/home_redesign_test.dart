import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/features/authentication/presentation/providers/auth_providers.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/home/presentation/screens/home_screen.dart';
import 'package:danivix/features/home/presentation/widgets/featured_story_card.dart';
import 'package:danivix/features/home/presentation/widgets/writer_updates_strip.dart';
import 'package:danivix/features/writing/data/reading_history_repository.dart';
import 'package:danivix/features/writing/domain/text_story.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_controller_test.dart' as auth_fixture;

TextStory story(String id, String author) => TextStory(
  id: id,
  title: 'Story $id',
  synopsis: 'A story.',
  coverUrl: '',
  status: 'published',
  genreName: 'Mystery',
  ownerName: author,
  ownerProfileId: author,
  ownerUserId: 'user-$author',
  chapters: const [
    TextChapter(
      id: 'chapter',
      title: 'Beginning',
      content: 'Hello',
      position: 1,
    ),
  ],
);
CreatorProfile writer(String name, {bool following = false}) => CreatorProfile(
  id: name,
  userId: 'user-$name',
  displayName: name,
  username: name,
  biography: '',
  followerCount: 0,
  followingCount: 0,
  publishedStoryCount: 1,
  isFollowing: following,
  isVerified: false,
);

class WritersRepository extends CommunityRepository {
  WritersRepository() : super(ApiClient());
  bool followed = false;
  bool fail = false;
  int followCalls = 0;
  @override
  Future<StoryReaction> storyReaction(String id) async =>
      const StoryReaction(count: 0, liked: false);
  @override
  Future<List<CreatorProfile>> creators({String search = ''}) async => [
    writer('Ari', following: followed),
    writer('Zoe', following: true),
  ];
  @override
  Future<void> follow(String id) async {
    followCalls++;
    if (fail) throw StateError('offline');
    followed = true;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'opened stories persist independently per account without lost writes',
    () async {
      final repository = ReadingHistoryRepository();
      await Future.wait([
        repository.markOpened('reader-a', 'one'),
        repository.markOpened('reader-a', 'two'),
        repository.markOpened('reader-b', 'three'),
      ]);
      expect(await ReadingHistoryRepository().opened('reader-a'), {
        'one',
        'two',
      });
      expect(await repository.opened('reader-b'), {'three'});
      expect(await repository.opened(null), isEmpty);
    },
  );

  testWidgets(
    'followed writers lead the row and unread stories open from their profile',
    (tester) async {
      final repository = WritersRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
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
          overrides: [
            publicStoriesProvider.overrideWith(
              (ref) async => [story('one', 'Ari'), story('two', 'Zoe')],
            ),
            openedStoriesProvider.overrideWith((ref) async => {'two'}),
            communityRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Find your next world'), findsNothing);
      expect(
        tester
            .getTopLeft(
              find.descendant(
                of: find.byType(WriterUpdatesStrip),
                matching: find.text('Zoe'),
              ),
            )
            .dx,
        lessThan(
          tester
              .getTopLeft(
                find.descendant(
                  of: find.byType(WriterUpdatesStrip),
                  matching: find.text('Ari'),
                ),
              )
              .dx,
        ),
      );
      expect(find.text('Unread'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('featured-story'))).height,
        AppHome.heroHeight,
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(WriterUpdatesStrip),
          matching: find.text('Ari'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Follow writer'));
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(repository.followCalls, 0);
      // A sign-in toast leaves the writer sheet open.
      await tester.tap(find.byTooltip('Dismiss notification'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Story one').last);
      await tester.pumpAndSettle();
      expect(find.text('Reading one'), findsOneWidget);
    },
  );

  testWidgets(
    'follow failures recover and success uses the real repository action',
    (tester) async {
      final repository = WritersRepository()..fail = true;
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            auth_fixture.FakeAuthRepository(),
          ),
          publicStoriesProvider.overrideWith(
            (ref) async => [story('one', 'Ari')],
          ),
          communityRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).restore();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(WriterUpdatesStrip),
          matching: find.text('Ari'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Follow writer'));
      await tester.pumpAndSettle();
      expect(
        find.text('Your follow could not be updated. Please try again.'),
        findsOneWidget,
      );
      repository.fail = false;
      await tester.tap(find.text('Follow writer'));
      await tester.pumpAndSettle();
      expect(repository.followed, isTrue);
      expect(find.text('Following'), findsOneWidget);
    },
  );

  testWidgets('compact artwork supports narrow screens and larger text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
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
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: FeaturedStoryCard(story: story('one', 'Ari')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Start reading'), findsOneWidget);
  });
}
