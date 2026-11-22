import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/features/community/data/community_repository.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/community_providers.dart';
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
  test('mobile navigation is reader-only', () {
    expect(AppShell.destinations.map((item) => item.label), [
      'Home',
      'Messages',
      'Profile',
    ]);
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
    expect(find.text('Swipe pages'), findsOneWidget);
    expect(find.text('Only you here'), findsOneWidget);

    final pageView = tester.widget<PageView>(find.byType(PageView));
    pageView.controller!.jumpToPage(1);
    await tester.pumpAndSettle();
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Chapter 2 of 2'), findsOneWidget);
  });
}
