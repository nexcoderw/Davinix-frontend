import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/storage/token_storage.dart';
import '../../features/authentication/presentation/screens/auth_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/community/presentation/community_screens.dart';
import '../../features/community/presentation/call_screens.dart';
import '../../features/community/presentation/screens/chapter_invite_screen.dart';
import '../../features/community/presentation/screens/chapter_readers_screen.dart';
import '../../features/community/presentation/screens/contact_settings_screen.dart';
import '../../features/community/presentation/reader_hubs.dart';
import '../../features/community/presentation/story_social_screens.dart';
import '../../features/billing/presentation/billing_screens.dart';
import '../../features/admin/presentation/admin_screens.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/interactive/presentation/screens/character_customization_screen.dart';
import '../../features/interactive/presentation/screens/character_selection_screen.dart';
import '../../features/interactive/presentation/screens/decision_screen.dart';
import '../../features/interactive/presentation/screens/enter_movie_screen.dart';
import '../../features/interactive/presentation/screens/interactive_player_screen.dart';
import '../../features/interactive/presentation/screens/story_ending_screen.dart';
import '../../features/movies/presentation/screens/continue_watching_screen.dart';
import '../../features/movies/presentation/screens/movie_detail_screen.dart';
import '../../features/movies/presentation/screens/player_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/writing/presentation/story_screens.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    return resolveAuthRedirect(
      path: state.uri.path,
      readSession: () async =>
          await const TokenStorage(FlutterSecureStorage()).refresh() != null,
    );
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
    GoRoute(
      path: '/continue-watching',
      builder: (_, _) => const ContinueWatchingScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (_, _) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/movies/:id',
      builder: (_, state) =>
          MovieDetailScreen(movieId: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'comments',
          builder: (_, state) =>
              MovieCommentsScreen(movieId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: 'reviews',
          builder: (_, state) =>
              MovieReviewsScreen(movieId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: 'play',
          builder: (_, state) =>
              PlayerScreen(movieId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: 'enter',
          builder: (_, state) =>
              EnterMovieScreen(movieId: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/creators/:id',
      builder: (_, state) =>
          CreatorProfileScreen(profileId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/creators/:id/followers',
      builder: (_, state) => FollowListScreen(
        profileId: state.pathParameters['id']!,
        followers: true,
      ),
    ),
    GoRoute(
      path: '/creators/:id/following',
      builder: (_, state) => FollowListScreen(
        profileId: state.pathParameters['id']!,
        followers: false,
      ),
    ),
    GoRoute(
      path: '/notifications',
      builder: (_, _) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/messages/:id',
      builder: (_, state) =>
          ConversationScreen(conversationId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (_, _) => const EditProfileScreen(),
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(
      path: '/settings/contacts',
      builder: (_, _) => const ContactSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/notifications',
      builder: (_, _) => const NotificationSettingsScreen(),
    ),
    GoRoute(path: '/help', builder: (_, _) => const HelpSupportScreen()),
    GoRoute(
      path: '/creator-profile/manage',
      builder: (_, _) => const CreatorProfileManagerScreen(),
    ),
    GoRoute(
      path: '/billing/plans',
      builder: (_, _) => const SubscriptionPlansScreen(),
    ),
    GoRoute(
      path: '/billing/subscription',
      builder: (_, _) => const SubscriptionManagementScreen(),
    ),
    GoRoute(
      path: '/billing/history',
      builder: (_, _) => const BillingHistoryScreen(),
    ),
    GoRoute(
      path: '/billing/checkout/subscription/:productId',
      builder: (_, state) => CheckoutScreen(
        purpose: 'subscription',
        productId: state.pathParameters['productId']!,
      ),
    ),
    GoRoute(
      path: '/creator/earnings',
      builder: (_, _) => const CreatorEarningsScreen(),
    ),
    GoRoute(
      path: '/creator/payouts',
      builder: (_, _) => const CreatorPayoutsScreen(),
    ),
    GoRoute(path: '/admin', builder: (_, _) => const AdminOverviewScreen()),
    GoRoute(
      path: '/admin/moderation',
      builder: (_, _) => const AdminModerationScreen(),
    ),
    GoRoute(path: '/admin/audit', builder: (_, _) => const AdminAuditScreen()),
    GoRoute(
      path: '/admin/system',
      builder: (_, _) => const AdminSystemScreen(),
    ),
    GoRoute(
      path: '/interactive/:storyId/characters',
      builder: (_, state) => CharacterSelectionScreen(
        storyId: state.pathParameters['storyId']!,
        sessionId: state.uri.queryParameters['session']!,
      ),
    ),
    GoRoute(
      path: '/interactive/sessions/:sessionId/customize',
      builder: (_, state) => CharacterCustomizationScreen(
        sessionId: state.pathParameters['sessionId']!,
      ),
    ),
    GoRoute(
      path: '/interactive/sessions/:sessionId/play',
      builder: (_, state) => InteractivePlayerScreen(
        sessionId: state.pathParameters['sessionId']!,
      ),
    ),
    GoRoute(
      path: '/interactive/sessions/:sessionId/decision',
      builder: (_, state) =>
          DecisionScreen(sessionId: state.pathParameters['sessionId']!),
    ),
    GoRoute(
      path: '/interactive/sessions/:sessionId/ending',
      builder: (_, state) =>
          StoryEndingScreen(sessionId: state.pathParameters['sessionId']!),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (_, state) => PasswordResetScreen(
        uid: state.uri.queryParameters['uid'] ?? '',
        token: state.uri.queryParameters['token'] ?? '',
      ),
    ),
    GoRoute(
      path: '/stories/:id/read',
      builder: (_, state) => StoryReaderScreen(
        storyId: state.pathParameters['id']!,
        initialChapterId: state.uri.queryParameters['chapter'],
      ),
    ),
    GoRoute(
      path: '/stories/:storyId/chapters/:chapterId/invite',
      builder: (_, state) => ChapterInviteScreen(
        storyId: state.pathParameters['storyId']!,
        chapterId: state.pathParameters['chapterId']!,
        chapterTitle: state.uri.queryParameters['title'] ?? 'this chapter',
      ),
    ),
    GoRoute(
      path: '/stories/:storyId/chapters/:chapterId/readers',
      builder: (_, state) => ChapterReadersScreen(
        storyId: state.pathParameters['storyId']!,
        chapterId: state.pathParameters['chapterId']!,
      ),
    ),
    GoRoute(
      path: '/calls/:id',
      builder: (_, state) => CallScreen(callId: state.pathParameters['id']!),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(
        index: shell.currentIndex,
        onSelect: shell.goBranch,
        child: shell,
      ),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/stories', builder: (_, _) => const StoriesScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/community',
              builder: (_, _) => const CommunitiesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
  ],
);

String? authRedirect({required String path, required bool authenticated}) {
  const authRoutes = {'/onboarding', '/login', '/signup'};
  if (authRoutes.contains(path)) {
    return authenticated ? '/' : null;
  }
  if (authenticated) return null;

  return isPublicRoute(path) ? null : '/login';
}

bool isPublicRoute(String path) {
  const publicRoutes = {
    '/',
    '/splash',
    '/stories',
    '/community',
    '/forgot-password',
    '/reset-password',
  };
  final publicStory = path.startsWith('/stories/') && path.endsWith('/read');
  final publicCreator = path.startsWith('/creators/');
  return publicRoutes.contains(path) || publicStory || publicCreator;
}

/// Public reading must not wait for browser or native credential storage.
Future<String?> resolveAuthRedirect({
  required String path,
  required Future<bool> Function() readSession,
}) async {
  if (isPublicRoute(path)) return null;
  bool authenticated;
  try {
    authenticated = await readSession();
  } on Exception {
    // A storage failure must still deny private routes and allow sign-in.
    authenticated = false;
  }
  return authRedirect(path: path, authenticated: authenticated);
}
