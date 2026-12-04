import 'dart:async';
import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:danivix/features/authentication/presentation/providers/auth_providers.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/data/contact_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/domain/contact_friend.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/community/presentation/community_screens.dart';
import 'package:danivix/features/community/presentation/reader_hubs.dart';
import 'package:danivix/features/community/presentation/screens/contact_settings_screen.dart';
import 'package:danivix/features/community/presentation/story_social_screens.dart';
import 'package:danivix/features/community/presentation/widgets/story_action_bar.dart';
import 'package:danivix/features/home/presentation/providers/home_providers.dart';
import 'package:danivix/features/home/presentation/screens/home_screen.dart';
import 'package:danivix/features/profile/presentation/screens/help_support_screen.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_controller_test.dart' as auth;
import 'reader_experience_test.dart' as fixtures;

class FeedbackRepository extends CommunityRepository {
  FeedbackRepository() : super(ApiClient());
  int count = 1;
  bool failRead = false;
  bool failLoad = false;
  bool read = false;
  Completer<ReaderPresenceSnapshot>? slowChapter;
  @override
  Future<ReaderPresenceSnapshot> readerPresence(
    String storyId,
    String chapterId,
  ) async => chapterId == 'slow'
      ? slowChapter!.future
      : ReaderPresenceSnapshot(activeCount: count, readers: const []);
  @override
  Future<List<CommunityNotification>> notifications() async {
    if (failLoad) throw StateError('offline');
    return [
      CommunityNotification(
        id: 'notice',
        title: 'New follower',
        message: 'Mika followed you.',
        destinationPath: '/creators/mika',
        isRead: read,
        createdAt: DateTime.utc(2026, 11, 28),
        notificationType: 'new_follower',
      ),
    ];
  }

  @override
  Future<void> markRead(String id) async {
    if (failRead) throw StateError('offline');
    read = true;
  }

  @override
  Future<void> markAllRead() async {
    read = true;
  }
}

class FailingContactRepository extends ContactRepository {
  FailingContactRepository() : super(ApiClient());
  bool failStatus = true;
  @override
  Future<ContactPhoneStatus> phoneStatus() async {
    if (failStatus) throw failure(500, 'Internal database error');
    return const ContactPhoneStatus(verified: false, discoverable: false);
  }

  @override
  Future<void> requestCode(String phone) async {
    throw failure(503, 'Phone verification is temporarily unavailable.');
  }
}

DioException failure(int status, String detail) {
  final options = RequestOptions(path: '/me/contact-phone/');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {'detail': detail},
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Home and library have no social action bars', (tester) async {
    for (final screen in [const HomeScreen(), const StoriesScreen()]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            publicStoriesProvider.overrideWith((ref) async => [fixtures.story]),
            homeWritersProvider.overrideWith((ref) async => []),
            openedStoriesProvider.overrideWith((ref) async => <String>{}),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: screen),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StoryActionBar), findsNothing);
      expect(find.byTooltip('Like story'), findsNothing);
    }
  });

  testWidgets(
    'chapter presence changes from neutral to green and opens a toast',
    (tester) async {
      final repository = FeedbackRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth.FakeAuthRepository()),
          communityRepositoryProvider.overrideWithValue(repository),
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
              body: ChapterReaderPresence(
                storyId: 'story',
                chapterId: 'chapter',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Color dot() =>
          (tester
                      .widget<Container>(
                        find.byKey(const ValueKey('chapter-presence-dot')),
                      )
                      .decoration
                  as BoxDecoration)
              .color!;
      expect(dot(), AppPresence.alone);
      await tester.tap(find.text('You’re the only reader here'));
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      repository.count = 2;
      await tester.pump(const Duration(seconds: 25));
      await tester.pumpAndSettle();
      expect(dot(), AppPresence.online);
      expect(find.text('Reading together'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a late heartbeat cannot replace the new chapter status', (
    tester,
  ) async {
    final repository = FeedbackRepository()
      ..count = 2
      ..slowChapter = Completer();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth.FakeAuthRepository()),
        communityRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.notifier).restore();
    Future<void> open(String chapter) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ChapterReaderPresence(storyId: 'story', chapterId: chapter),
          ),
        ),
      ),
    );
    await open('slow');
    await tester.pump();
    await open('current');
    await tester.pumpAndSettle();
    repository.slowChapter!.complete(
      const ReaderPresenceSnapshot(activeCount: 1, readers: []),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reading together'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'notifications match the app theme and failed writes show a toast',
    (tester) async {
      final repository = FeedbackRepository()..failRead = true;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            communityRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        AppTheme.light.scaffoldBackgroundColor,
      );
      await tester.tap(find.byTooltip('Mark as read'));
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(repository.read, isFalse);
      repository.failRead = false;
      await tester.tap(find.byTooltip('Mark as read'));
      await tester.pumpAndSettle();
      expect(repository.read, isTrue);
      expect(find.byTooltip('Mark as read'), findsNothing);
      repository.failLoad = true;
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(tester.takeException(), isNull);
      repository.failLoad = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Mika followed you.'), findsOneWidget);
    },
  );

  testWidgets('notifications open their linked page without a dialog', (
    tester,
  ) async {
    final repo = FeedbackRepository();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const NotificationsScreen()),
        GoRoute(
          path: '/creators/mika',
          builder: (_, _) => const Scaffold(body: Text('Mika profile')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [communityRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mika followed you.'));
    await tester.pumpAndSettle();
    expect(find.text('Mika profile'), findsOneWidget);
    expect(repo.read, isTrue);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets(
    'contact errors use actionable toasts and retry restores the form',
    (tester) async {
      final repository = FailingContactRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [contactRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ContactSettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(find.textContaining('Internal database error'), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      repository.failStatus = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Your phone number'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '+12025550101');
      await tester.tap(find.text('Send verification code'));
      await tester.pumpAndSettle();
      expect(
        find.text('Phone verification is temporarily unavailable.'),
        findsOneWidget,
      );
      expect(find.byType(BottomSheet), findsNothing);
    },
  );

  testWidgets('help search and topic expansion work for readers', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HelpSupportScreen()),
    );
    await tester.enterText(find.byType(TextField), 'contact discovery');
    await tester.pumpAndSettle();
    expect(find.text('Creating Movies'), findsNothing);
    await tester.tap(find.text('Contact discovery'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SMS code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no matching topic');
    await tester.pumpAndSettle();
    expect(
      find.text('No matching help topics. Try another word.'),
      findsOneWidget,
    );
  });
}
