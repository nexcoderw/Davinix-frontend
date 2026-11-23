import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
import 'package:danivix/features/community/presentation/community_screens.dart';
import 'package:danivix/features/community/presentation/community_widgets.dart';
import 'package:danivix/features/movies/domain/entities/movie.dart';
import 'package:danivix/features/movies/presentation/providers/movie_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const creator = CreatorProfile(
  id: 'creator',
  userId: 'viewer',
  displayName: 'Ari Films',
  username: 'ari',
  biography: 'Independent filmmaker.',
  followerCount: 12,
  followingCount: 3,
  publishedStoryCount: 2,
  isFollowing: false,
  isVerified: true,
);
const author = CommunityAuthor(
  id: 'viewer',
  username: 'mika',
  displayName: 'Mika',
);
const movie = Movie(
  id: 'movie',
  title: 'API Movie',
  synopsis: '',
  contentType: 'movie',
  sourceType: 'creator',
  ageRating: 'PG',
  genres: [],
);

Widget app(Widget child, [List<Override> overrides = const []]) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(theme: AppTheme.dark, home: child),
    );

class FakeCommunityRepository extends CommunityRepository {
  FakeCommunityRepository() : super(ApiClient());
  @override
  Future<List<CommunityAuthor>> followers(
    String id, {
    String search = '',
  }) async => const [author];
  @override
  Future<List<CreatorProfile>> following(
    String id, {
    String search = '',
  }) async => const [creator];
}

void main() {
  testWidgets('creator profile displays verified public counts', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const CreatorProfileScreen(profileId: 'creator'), [
        creatorProfileProvider('creator').overrideWith((ref) async => creator),
        creatorStoriesProvider('creator').overrideWith((ref) async => []),
      ]),
    );
    await tester.pump();
    expect(find.text('Ari Films'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AppIcon && widget.icon == AppIcons.verified,
      ),
      findsOneWidget,
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Follow'), findsOneWidget);
  });

  testWidgets('followers list uses public author information', (tester) async {
    await tester.pumpWidget(
      app(const FollowListScreen(profileId: 'creator', followers: true), [
        communityRepositoryProvider.overrideWithValue(
          FakeCommunityRepository(),
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mika'), findsOneWidget);
    expect(find.text('@mika'), findsOneWidget);
  });

  testWidgets('comments screen renders discussion and reply action', (
    tester,
  ) async {
    final comment = MovieComment(
      id: 'comment',
      author: author,
      content: 'A thoughtful ending.',
      replyCount: 1,
      createdAt: DateTime.utc(2026),
    );
    await tester.pumpWidget(
      app(const MovieCommentsScreen(movieId: 'movie'), [
        commentsProvider('movie').overrideWith((ref) async => [comment]),
      ]),
    );
    await tester.pump();
    expect(find.text('A thoughtful ending.'), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
  });

  testWidgets('reviews screen provides accessible star input', (tester) async {
    await tester.pumpWidget(
      app(const MovieReviewsScreen(movieId: 'movie'), [
        reviewsProvider('movie').overrideWith(
          (ref) async => const ReviewPage(reviews: [], average: 0, count: 0),
        ),
        movieProvider('movie').overrideWith((ref) async => movie),
      ]),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('0.0 out of 5'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byTooltip('4 stars'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('4 stars'));
    await tester.pump();
    expect(find.bySemanticsLabel('4 out of 5 stars'), findsOneWidget);
  });

  testWidgets('notifications render unread items and badge', (tester) async {
    final notification = CommunityNotification(
      id: 'notice',
      title: 'New follower',
      message: 'Mika followed you.',
      destinationPath: '',
      isRead: false,
      createdAt: DateTime.utc(2026),
    );
    await tester.pumpWidget(
      app(const NotificationsScreen(), [
        notificationsProvider.overrideWith((ref) async => [notification]),
      ]),
    );
    await tester.pump();
    expect(find.text('New follower'), findsOneWidget);
    expect(find.text('Mika followed you.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: NotificationBadge(count: 3, child: Icon(Icons.notifications)),
        ),
      ),
    );
    expect(find.text('3'), findsOneWidget);
  });
}
