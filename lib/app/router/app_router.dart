import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/storage/token_storage.dart';
import '../../features/authentication/presentation/screens/auth_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/ai_studio/presentation/studio_screens.dart';
import '../../features/community/presentation/community_screens.dart';
import '../../features/billing/presentation/billing_screens.dart';
import '../../features/admin/presentation/admin_screens.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/interactive/presentation/screens/character_customization_screen.dart';
import '../../features/interactive/presentation/screens/character_selection_screen.dart';
import '../../features/interactive/presentation/screens/decision_screen.dart';
import '../../features/interactive/presentation/screens/enter_movie_screen.dart';
import '../../features/interactive/presentation/screens/interactive_player_screen.dart';
import '../../features/interactive/presentation/screens/story_ending_screen.dart';
import '../../features/movies/presentation/screens/explore_screen.dart';
import '../../features/movies/presentation/screens/continue_watching_screen.dart';
import '../../features/movies/presentation/screens/movie_detail_screen.dart';
import '../../features/movies/presentation/screens/my_list_screen.dart';
import '../../features/movies/presentation/screens/player_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/shell/presentation/app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final path = state.uri.path;
    const alwaysPublic = {'/splash', '/forgot-password', '/reset-password'};
    if (alwaysPublic.contains(path)) return null;
    final refresh = await const TokenStorage(FlutterSecureStorage()).refresh();
    return authRedirect(path: path, authenticated: refresh != null);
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
      path: '/profile/edit',
      builder: (_, _) => const EditProfileScreen(),
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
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
      path: '/billing/checkout/:purpose/:productId',
      builder: (_, state) => CheckoutScreen(
        purpose: state.pathParameters['purpose']!,
        productId: state.pathParameters['productId']!,
      ),
    ),
    GoRoute(
      path: '/credits/wallet',
      builder: (_, _) => const CreditWalletScreen(),
    ),
    GoRoute(
      path: '/credits/packages',
      builder: (_, _) => const CreditPackagesScreen(),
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
      path: '/studio/projects/new',
      builder: (_, _) => const CreateProjectScreen(),
    ),
    GoRoute(
      path: '/studio/projects/:id/script',
      builder: (_, state) =>
          ScriptEditorScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/studio/projects/:id/characters',
      builder: (_, state) =>
          CharacterCreationScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/studio/projects/:id/scenes',
      builder: (_, state) =>
          SceneEditorScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/studio/projects/:id/generate',
      builder: (_, state) =>
          GenerationScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/studio/projects/:id/preview',
      builder: (_, state) =>
          MoviePreviewScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/studio/projects/:id/publish',
      builder: (_, state) =>
          PublishMovieScreen(projectId: state.pathParameters['id']!),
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
            GoRoute(path: '/explore', builder: (_, _) => const ExploreScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/create',
              builder: (_, _) => const CreatorDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/my-list', builder: (_, _) => const MyListScreen()),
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
  const guestRoutes = {'/onboarding', '/login', '/signup'};
  if (guestRoutes.contains(path)) {
    return authenticated ? '/' : null;
  }
  return authenticated ? null : '/login';
}
