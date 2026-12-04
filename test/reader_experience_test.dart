import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:danivix/features/writing/data/reading_history_repository.dart';
import 'package:danivix/features/home/presentation/providers/home_providers.dart';
import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/auth/auth_gate.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/widgets/app_components.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/community/presentation/reader_hubs.dart';
import 'package:danivix/features/community/presentation/story_social_screens.dart';
import 'package:danivix/features/home/presentation/screens/home_screen.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:danivix/features/writing/domain/text_story.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/story_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const story = TextStory(
  id: 'story',
  title: 'The Letter from Tomorrow',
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
      title: 'The Letter',
      content: 'The envelope was warm.',
      position: 0,
    ),
    TextChapter(
      id: 'chapter-two',
      title: 'Tomorrow',
      content: 'The date had not arrived.',
      position: 1,
    ),
  ],
);

class ReaderRepository extends CommunityRepository {
  ReaderRepository() : super(ApiClient());

  @override
  Future<ReaderPresenceSnapshot> readerPresence(
    String storyId,
    String chapterId,
  ) async => const ReaderPresenceSnapshot(activeCount: 1, readers: []);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('chapter invitation links open the selected chapter', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicStoryProvider('story').overrideWith((ref) async => story),
          communityRepositoryProvider.overrideWithValue(ReaderRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const StoryReaderScreen(
            storyId: 'story',
            initialChapterId: 'chapter-two',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chapter 2 of 2 · Tomorrow'), findsOneWidget);
    expect(await ReadingHistoryRepository().opened(null), contains('story'));
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
    await tester.tap(find.byTooltip('Invite a friend'));
    await tester.pumpAndSettle();
    expect(find.byType(PrimaryToast), findsOneWidget);
  });
  test('mobile navigation is reader-only', () {
    expect(AppShell.destinations.map((item) => item.label), [
      'Home',
      'Stories',
      'Communities',
      'Profile',
    ]);
  });

  testWidgets('home uses story data in a layered glass layout', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWritersProvider.overrideWith((ref) async => []),
          openedStoriesProvider.overrideWith((ref) async => <String>{}),
          publicStoriesProvider.overrideWith((ref) async => const [story]),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Find your next world'), findsNothing);
    expect(find.text('The Letter from Tomorrow'), findsWidgets);
    expect(find.text('Start reading'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsWidgets);
    expect(find.byTooltip('Sign in'), findsOneWidget);
  });

  testWidgets('guest social actions request authentication', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () =>
                    requireAuthentication(context, ref, action: 'like stories'),
                child: const Text('Like'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Like'));
    await tester.pumpAndSettle();
    expect(find.byType(PrimaryToast), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(
      tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(PrimaryToast),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color,
      AppThemeColors.dark.informationContainer,
    );
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('story reader presents chapters as swipeable book pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicStoryProvider('story').overrideWith((ref) async => story),
          communityRepositoryProvider.overrideWithValue(ReaderRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const StoryReaderScreen(storyId: 'story'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('The Letter'), findsOneWidget);
    expect(
      find.text(
        'Swipe or scroll sideways to turn chapters. Arrow keys also work.',
      ),
      findsOneWidget,
    );
    expect(find.text('Meet readers'), findsOneWidget);
    expect(find.byTooltip('Reading preferences'), findsOneWidget);
    expect(find.byTooltip('Hide reading controls'), findsOneWidget);
    expect(find.byKey(const ValueKey('chapter-scroll-progress')), findsWidgets);
    expect(find.byType(AppSelectField<int>), findsOneWidget);

    final pageView = tester.widget<PageView>(find.byType(PageView));
    pageView.controller!.jumpToPage(1);
    await tester.pumpAndSettle();
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Chapter 2 of 2 · Tomorrow'), findsOneWidget);
    expect(find.text('End of story'), findsOneWidget);
    expect(find.text('Next chapter'), findsNothing);
  });

  testWidgets('stories and communities are first-class reader destinations', (
    tester,
  ) async {
    final conversation = DirectConversation(
      id: 'conversation',
      otherMember: const CommunityAuthor(
        id: 'reader',
        username: 'mika',
        displayName: 'Mika',
      ),
      updatedAt: DateTime.utc(2026),
      lastMessage: DirectMessage(
        id: 'message',
        sender: const CommunityAuthor(
          id: 'reader',
          username: 'mika',
          displayName: 'Mika',
        ),
        content: 'Let us discuss chapter two.',
        createdAt: DateTime.utc(2026),
      ),
    );
    const communityMember = CreatorProfile(
      id: 'reader-profile',
      userId: 'reader',
      displayName: 'Mika',
      username: 'mika',
      biography: 'Mystery reader',
      followerCount: 4,
      followingCount: 2,
      publishedStoryCount: 1,
      isFollowing: false,
      isVerified: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWritersProvider.overrideWith((ref) async => []),
          openedStoriesProvider.overrideWith((ref) async => <String>{}),
          publicStoriesProvider.overrideWith((ref) async => const [story]),
          conversationsProvider.overrideWith((ref) async => [conversation]),
          creatorsProvider(
            '',
          ).overrideWith((ref) async => const [communityMember]),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const StoriesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discover stories'), findsOneWidget);
    expect(find.text('The Letter from Tomorrow'), findsWidgets);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWritersProvider.overrideWith((ref) async => []),
          openedStoriesProvider.overrideWith((ref) async => <String>{}),
          publicStoriesProvider.overrideWith((ref) async => const [story]),
          conversationsProvider.overrideWith((ref) async => [conversation]),
          creatorsProvider(
            '',
          ).overrideWith((ref) async => const [communityMember]),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const CommunitiesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('For You'), findsOneWidget);
    expect(find.text('Members'), findsOneWidget);
    expect(find.text('FEATURED STORY'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Members to Follow'), findsOneWidget);
    expect(find.text('Mika'), findsOneWidget);
  });

  testWidgets('conversation uses a focused chat layout', (tester) async {
    final member = const CommunityAuthor(
      id: 'reader',
      username: 'mika',
      displayName: 'Mika',
    );
    final conversation = DirectConversation(
      id: 'conversation',
      otherMember: member,
      updatedAt: DateTime.utc(2026),
    );
    final message = DirectMessage(
      id: 'message',
      sender: member,
      content: 'The ending surprised me.',
      createdAt: DateTime.utc(2026),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationsProvider.overrideWith((ref) async => [conversation]),
          messagesProvider(
            'conversation',
          ).overrideWith((ref) async => [message]),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ConversationScreen(conversationId: 'conversation'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mika'), findsWidgets);
    expect(find.text('The ending surprised me.'), findsOneWidget);
    expect(find.byTooltip('Voice call'), findsOneWidget);
    expect(find.byTooltip('Video call'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Write a message…'), findsOneWidget);
  });
}
