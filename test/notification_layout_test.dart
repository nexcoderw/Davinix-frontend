import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/authentication/presentation/providers/auth_providers.dart';
import 'package:danivix/features/authentication/domain/entities/auth_user.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/community/presentation/community_widgets.dart';
import 'package:danivix/features/community/presentation/reader_hubs.dart';
import 'package:danivix/features/profile/presentation/screens/help_support_screen.dart';
import 'package:danivix/features/writing/data/reading_progress_repository.dart';
import 'package:danivix/features/writing/domain/reading_preferences.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/widgets/chapter_reading_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'auth_controller_test.dart' as auth;
import 'reader_experience_test.dart' as fixtures;

class SwitchingAuthRepository extends auth.FakeAuthRepository {
  AuthUser current = const AuthUser(
    id: 'reader-one',
    email: 'one@example.test',
    displayName: 'Reader one',
    role: 'viewer',
  );
  @override
  Future<AuthUser> profile() async => current;
}

class NotificationSessionRepository extends CommunityRepository {
  NotificationSessionRepository() : super(ApiClient());
  int loads = 0;
  @override
  Future<List<CommunityNotification>> notifications({int page = 1}) async {
    loads++;
    return [
      CommunityNotification(
        id: '$loads',
        title: 'Account update',
        message: 'Update $loads',
        destinationPath: '',
        isRead: false,
        createdAt: DateTime.utc(2026),
      ),
    ];
  }

  @override
  Future<int> unreadCount() async => loads;
}

CommunityNotification notice({String avatar = ''}) =>
    CommunityNotification.fromJson({
      'id': 'notice',
      'title': 'New follower',
      'message': 'Mika followed you.',
      'destination_path': '/creators/mika',
      'is_read': false,
      'created_at': '2026-11-29T00:00:00Z',
      'notification_type': 'new_follower',
      'actor': {
        'id': 'mika',
        'username': 'mika',
        'display_name': 'Mika',
        'avatar_url': avatar,
      },
    });

void main() {
  test('notification data refreshes when switching accounts', () async {
    final accounts = SwitchingAuthRepository();
    final repository = NotificationSessionRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(accounts),
        communityRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(authControllerProvider.notifier);
    await controller.restore();
    expect((await container.read(notificationsProvider.future)).single.id, '1');
    expect(await container.read(unreadNotificationsProvider.future), 1);
    accounts.current = const AuthUser(
      id: 'reader-two',
      email: 'two@example.test',
      displayName: 'Reader two',
      role: 'viewer',
    );
    await controller.restore();
    expect((await container.read(notificationsProvider.future)).single.id, '2');
    expect(await container.read(unreadNotificationsProvider.future), 2);
  });
  testWidgets(
    'notification renders the actor photo and falls back to an initial',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        const url = 'https://example.test/mika.png';
        final photo = await tester.runAsync(
          () => createTestImage(width: 8, height: 8, cache: false),
        );
        PaintingBinding.instance.imageCache.putIfAbsent(
          const NetworkImage(url),
          () => OneFrameImageStreamCompleter(
            Future.value(ImageInfo(image: photo!)),
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: NotificationTile(
                notification: notice(avatar: url),
                onTap: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final provider = tester.widget<Image>(find.byType(Image)).image;
        final network = provider is ResizeImage
            ? provider.imageProvider as NetworkImage
            : provider as NetworkImage;
        expect(network.url, url);
        expect(
          find.bySemanticsLabel(RegExp('Mika profile photo')),
          findsOneWidget,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: NotificationTile(notification: notice(), onTap: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(find.text('M'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('Help topics have visible gaps', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HelpSupportScreen()),
    );
    await tester.pumpAndSettle();
    final first = tester.getRect(
      find.byKey(const ValueKey('help-topic-Account and login')),
    );
    final second = tester.getRect(
      find.byKey(const ValueKey('help-topic-Reading chapters')),
    );
    expect(second.top - first.bottom, closeTo(AppSpacing.sm, .01));
  });

  testWidgets('community conversation cards have separate spacing', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth.FakeAuthRepository()),
        publicStoriesProvider.overrideWith((ref) async => []),
        creatorsProvider('').overrideWith((ref) async => []),
        conversationsProvider.overrideWith(
          (ref) async => [
            DirectConversation(
              id: 'one',
              otherMember: const CommunityAuthor(
                id: 'mika',
                username: 'mika',
                displayName: 'Mika',
              ),
              updatedAt: DateTime.utc(2026),
            ),
            DirectConversation(
              id: 'two',
              otherMember: const CommunityAuthor(
                id: 'ari',
                username: 'ari',
                displayName: 'Ari',
              ),
              updatedAt: DateTime.utc(2026),
            ),
          ],
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.notifier).restore();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: CommunitiesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('conversation-one')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final one = tester.getRect(find.byKey(const ValueKey('conversation-one')));
    final two = tester.getRect(find.byKey(const ValueKey('conversation-two')));
    expect(two.top - one.bottom, closeTo(AppSpacing.sm, .01));
  });

  testWidgets('reader actions align with prose at the reading boundary', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ChapterReadingPage(
              story: fixtures.story,
              chapter: fixtures.story.chapters.first,
              chapterIndex: 0,
              preferences: const ReadingPreferences(
                appearance: ReadingAppearance.light,
              ),
              palette: AppReadingPalette.light,
              progressRepository: ReadingProgressRepository(),
              accountId: null,
              onPrevious: null,
              onNext: () {},
              onFinish: () {},
              onPersistenceError: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('story-action-story-0')),
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('reading-scroll-chapter-one')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    final chapterLabel = tester.getRect(find.text('Chapter 1 of 2'));
    final like = tester.getRect(
      find.byKey(const ValueKey('story-action-story-0')),
    );
    expect(like.left, chapterLabel.left);
    expect(like.top, greaterThan(chapterLabel.bottom));
    expect(tester.takeException(), isNull);
  });
}
