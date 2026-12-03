import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:danivix/features/authentication/presentation/providers/auth_providers.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/data/contact_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/domain/contact_friend.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/community/presentation/widgets/chapter_invite_sheet.dart';
import 'package:danivix/features/community/presentation/screens/chapter_invite_screen.dart';
import 'package:danivix/features/community/presentation/widgets/story_action_bar.dart';
import 'package:danivix/features/community/presentation/widgets/story_comments_sheet.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/story_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_controller_test.dart' as auth;
import 'reader_experience_test.dart' as fixtures;

class ActionRepository extends CommunityRepository {
  ActionRepository() : super(ApiClient());
  StoryReaction reaction = const StoryReaction(count: 2, liked: false);
  int likes = 0;
  @override
  Future<ReaderPresenceSnapshot> readerPresence(
    String storyId,
    String chapterId,
  ) async => const ReaderPresenceSnapshot(activeCount: 1, readers: []);
  int commentReads = 0;
  bool failLike = false;
  String? posted;
  @override
  Future<StoryReaction> storyReaction(String id) async => reaction;
  @override
  Future<StoryReaction> likeStory(String id) async {
    likes++;
    if (failLike) throw StateError('offline');
    return reaction = const StoryReaction(count: 3, liked: true);
  }

  @override
  Future<StoryReaction> unlikeStory(String id) async =>
      reaction = const StoryReaction(count: 2, liked: false);
  @override
  Future<List<StoryComment>> storyComments(String id) async {
    commentReads++;
    return [];
  }

  @override
  Future<void> addStoryComment(String id, String content) async {
    posted = content;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Finder action(int index) => find.byKey(ValueKey('story-action-story-$index'));

  testWidgets(
    'guest actions show a primary toast and its shortcut opens sign in',
    (tester) async {
      final repo = ActionRepository();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(
              body: Center(child: StoryActionBar(story: fixtures.story)),
            ),
          ),
          GoRoute(
            path: '/login',
            builder: (_, _) => const Scaffold(body: Text('Login page')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [communityRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(action(0));
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(repo.likes, 0);
      final surface = find.descendant(
        of: find.byType(PrimaryToast),
        matching: find.byType(Material),
      );
      expect(
        tester.widget<Material>(surface.first).color,
        AppThemeColors.light.informationContainer,
      );
      await tester.tap(action(1));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to comment on stories.'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      await tester.tap(action(3));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to invite friends.'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Login page'), findsOneWidget);
    },
  );

  testWidgets(
    'only comment opens comments; likes update counts and failures recover',
    (tester) async {
      final repo = ActionRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth.FakeAuthRepository()),
          communityRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).restore();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: Center(child: StoryActionBar(story: fixtures.story)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.commentReads, 0);
      expect(find.text('2 likes'), findsOneWidget);
      repo.failLike = true;
      await tester.tap(action(0));
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      repo.failLike = false;
      await tester.tap(action(0));
      await tester.pumpAndSettle();
      expect(find.text('3 likes'), findsOneWidget);
      await tester.tap(action(1));
      await tester.pumpAndSettle();
      expect(find.byType(StoryCommentsSheet), findsOneWidget);
      expect(repo.commentReads, 1);
      await tester.enterText(find.byType(TextField), 'An excellent chapter.');
      await tester.tap(find.byTooltip('Post comment'));
      await tester.pumpAndSettle();
      expect(repo.posted, 'An excellent chapter.');
    },
  );

  testWidgets(
    'public sharing includes the correct story without opening comments',
    (tester) async {
      ShareParams? shared;
      final repo = ActionRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            communityRepositoryProvider.overrideWithValue(repo),
            storyShareHandlerProvider.overrideWithValue((params) async {
              shared = params;
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: Center(child: StoryActionBar(story: fixtures.story)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(action(2));
      await tester.pumpAndSettle();
      expect(shared?.text, contains('/stories/story/read'));
      expect(shared?.sharePositionOrigin?.isEmpty, isFalse);
      expect(repo.commentReads, 0);
      expect(find.byType(BottomSheet), findsNothing);
    },
  );

  testWidgets(
    'reader invites the current chapter and has no top community control',
    (tester) async {
      final repo = ActionRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth.FakeAuthRepository()),
          communityRepositoryProvider.overrideWithValue(repo),
          publicStoryProvider(
            'story',
          ).overrideWith((ref) async => fixtures.story),
          contactPhoneProvider.overrideWith(
            (ref) async =>
                const ContactPhoneStatus(verified: false, discoverable: false),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).restore();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const StoryReaderScreen(storyId: 'story'),
          ),
          GoRoute(
            path: '/stories/:storyId/chapters/:chapterId/invite',
            builder: (_, state) => ChapterInviteScreen(
              storyId: state.pathParameters['storyId']!,
              chapterId: state.pathParameters['chapterId']!,
              chapterTitle: state.uri.queryParameters['title']!,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Story community'), findsNothing);
      tester.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(1);
      await tester.pumpAndSettle();
      await tester.tap(action(3));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChapterInviteSheet>(find.byType(ChapterInviteSheet))
            .chapterId,
        'chapter-two',
      );
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(StoryCommentsSheet), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
