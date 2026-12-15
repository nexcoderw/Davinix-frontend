import 'dart:async';

import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/app/theme/theme_controller.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:danivix/features/authentication/domain/entities/auth_user.dart';
import 'package:danivix/features/authentication/presentation/providers/auth_providers.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/community/presentation/screens/notifications_screen.dart';
import 'package:danivix/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_controller_test.dart' as auth;

const socialProfile = CreatorProfile(
  id: 'creator',
  userId: 'user-id',
  displayName: 'Viewer',
  username: 'viewer',
  biography: 'Reader of thoughtful fantasy stories.',
  followerCount: 1200,
  followingCount: 18,
  publishedStoryCount: 4,
  isFollowing: false,
  isVerified: false,
);

class ProfileAuthRepository extends auth.FakeAuthRepository {
  int updates = 0;
  bool failUpdate = false;
  Completer<AuthUser>? updateCompleter;

  @override
  Future<AuthUser> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    updates++;
    if (failUpdate) throw StateError('offline');
    final updated = AuthUser(
      id: 'user-id',
      email: 'viewer@example.com',
      displayName: displayName ?? 'Viewer',
      role: 'viewer',
      bio: bio ?? '',
    );
    if (updateCompleter != null) return updateCompleter!.future;
    return updated;
  }
}

class PagingNotificationRepository extends CommunityRepository {
  PagingNotificationRepository() : super(ApiClient());
  int pageLoads = 0;

  @override
  Future<List<CommunityNotification>> notifications({int page = 1}) async {
    pageLoads++;
    if (page == 1) return const [];
    return [notification('later-page', daysAgo: 4)];
  }
}

class PreferenceRepository extends CommunityRepository {
  PreferenceRepository() : super(ApiClient());
  int updates = 0;
  bool fail = true;

  @override
  Future<NotificationPreferences> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    updates++;
    if (fail) throw StateError('offline');
    return preferences;
  }
}

CommunityNotification notification(String id, {int daysAgo = 0}) =>
    CommunityNotification(
      id: id,
      title: 'Account update $id',
      message: 'A clear notification message for $id.',
      destinationPath: '',
      isRead: false,
      createdAt: DateTime.now().subtract(Duration(days: daysAgo)),
    );

Future<ProviderContainer> authenticatedContainer({
  ProfileAuthRepository? repository,
  List<Override> overrides = const [],
}) async {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        repository ?? ProfileAuthRepository(),
      ),
      ...overrides,
    ],
  );
  await container.read(authControllerProvider.notifier).restore();
  return container;
}

Widget app(ProviderContainer container, Widget child) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.light, home: child),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'personal profile uses public identity and supported statistics',
    (tester) async {
      final container = await authenticatedContainer(
        overrides: [
          myCreatorProfileProvider.overrideWith((ref) async => socialProfile),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(app(container, const ProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Viewer'), findsOneWidget);
      expect(find.text('@viewer'), findsOneWidget);
      expect(find.text('viewer@example.com'), findsNothing);
      expect(find.text('1.2K'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Viewer profile photo',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('profile editor disables no-op saves and prevents duplicates', (
    tester,
  ) async {
    final repository = ProfileAuthRepository();
    repository.updateCompleter = Completer<AuthUser>();
    final container = await authenticatedContainer(repository: repository);
    addTearDown(container.dispose);
    await tester.pumpWidget(app(container, const EditProfileScreen()));
    await tester.pumpAndSettle();

    ElevatedButton saveButton() => tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Save changes'),
    );
    expect(saveButton().onPressed, isNull);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Display name'),
      'Updated Viewer',
    );
    await tester.pump();
    expect(saveButton().onPressed, isNotNull);
    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    expect(repository.updates, 1);
    repository.updateCompleter!.complete(
      const AuthUser(
        id: 'user-id',
        email: 'viewer@example.com',
        displayName: 'Updated Viewer',
        role: 'viewer',
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.updates, 1);
    expect(saveButton().onPressed, isNull);
  });

  testWidgets('settings show only functional groups and persist appearance', (
    tester,
  ) async {
    var selected = ThemeMode.system;
    await tester.pumpWidget(
      ProviderScope(
        child: DanivixThemeController(
          themeMode: selected,
          onChanged: (mode) => selected = mode,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('System'), findsOneWidget);
    expect(find.text('Reading preferences'), findsOneWidget);
    expect(find.text('Downloads'), findsNothing);
    expect(find.text('Streaming Quality'), findsNothing);
    await tester.tap(find.text('Dark'));
    expect(selected, ThemeMode.dark);
  });

  testWidgets('logout requires confirmation before ending the session', (
    tester,
  ) async {
    final repository = ProfileAuthRepository();
    final container = await authenticatedContainer(
      repository: repository,
      overrides: [
        myCreatorProfileProvider.overrideWith((ref) async => socialProfile),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(app(container, const ProfileScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sign out'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out?'), findsOneWidget);
    expect(repository.loggedOut, isFalse);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.loggedOut, isFalse);
  });

  testWidgets('failed notification preference updates roll back visibly', (
    tester,
  ) async {
    const preferences = NotificationPreferences(
      newFollowerEnabled: true,
      commentReplyEnabled: true,
      creatorReleaseEnabled: true,
      publicationUpdatesEnabled: true,
    );
    final repository = PreferenceRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          communityRepositoryProvider.overrideWithValue(repository),
          notificationPreferencesProvider.overrideWith(
            (ref) async => preferences,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const NotificationSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final finder = find.widgetWithText(SwitchListTile, 'New followers');
    expect(tester.widget<SwitchListTile>(finder).value, isTrue);
    await tester.tap(finder);
    await tester.pumpAndSettle();

    expect(repository.updates, 1);
    expect(tester.widget<SwitchListTile>(finder).value, isTrue);
    expect(find.byType(PrimaryToast), findsOneWidget);
  });

  testWidgets(
    'notifications are sorted, grouped, and expose unread semantics',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsProvider.overrideWith(
              (ref) async => [
                notification('old', daysAgo: 4),
                notification('today'),
                notification('yesterday', daysAgo: 1),
                notification('today'),
              ],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Account update today'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Unread notification.*Account update today'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('notification pagination loads and merges the next server page', (
    tester,
  ) async {
    final repository = PagingNotificationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          communityRepositoryProvider.overrideWithValue(repository),
          notificationsProvider.overrideWith(
            (ref) async =>
                List.generate(50, (index) => notification('page-one-$index')),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const NotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Load more notifications'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Load more notifications'));
    await tester.pumpAndSettle();

    expect(repository.pageLoads, 1);
    expect(find.text('Account update later-page'), findsOneWidget);
  });

  testWidgets('profile and settings remain stable at supported widths', (
    tester,
  ) async {
    final container = await authenticatedContainer(
      overrides: [
        myCreatorProfileProvider.overrideWith((ref) async => socialProfile),
      ],
    );
    addTearDown(container.dispose);
    for (final width in [320.0, 375.0, 390.0, 768.0, 1024.0, 1440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 1000));
      await tester.pumpWidget(app(container, const ProfileScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'failed at $width px');
    }
    await tester.binding.setSurfaceSize(null);
  });
}
