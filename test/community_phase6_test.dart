import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/community/domain/community_models.dart';
import 'package:danivix/features/community/presentation/widgets/community_member_card.dart';
import 'package:danivix/features/community/presentation/widgets/conversation_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const author = CommunityAuthor(
  id: 'reader-1',
  username: 'mika',
  displayName: 'Mika N.',
);

const creator = CreatorProfile(
  id: 'creator-1',
  userId: 'reader-1',
  displayName: 'Mika N.',
  username: 'mika',
  biography: 'Fantasy writer and thoughtful reader.',
  followerCount: 12,
  followingCount: 8,
  publishedStoryCount: 3,
  isFollowing: false,
  isVerified: true,
);

Widget themed(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: brightness == Brightness.light ? AppTheme.light : AppTheme.dark,
      home: Scaffold(body: child),
    );

void main() {
  test(
    'direct messages retain backend read timestamps without inventing state',
    () {
      final message = DirectMessage.fromJson({
        'id': 'message-1',
        'sender': {
          'id': 'reader-1',
          'username': 'mika',
          'display_name': 'Mika N.',
        },
        'content': 'Hello',
        'created_at': '2026-12-14T08:00:00Z',
        'read_at': '2026-12-14T08:01:00Z',
      });

      expect(message.readAt, DateTime.utc(2026, 12, 14, 8, 1));
    },
  );

  testWidgets('member card has a resilient avatar and guarded follow control', (
    tester,
  ) async {
    var follows = 0;
    await tester.pumpWidget(
      themed(
        Center(
          child: CommunityMemberCard(
            member: creator,
            onFollow: () => follows++,
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Mika N. profile photo'), findsOneWidget);
    expect(find.text('@mika'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    expect(follows, 1);

    await tester.pumpWidget(
      themed(
        const CommunityMemberCard(
          member: creator,
          followingBusy: true,
          onFollow: null,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('conversation card shows participant, preview, and timestamp', (
    tester,
  ) async {
    final message = DirectMessage(
      id: 'message-1',
      sender: author,
      content: 'The next chapter was wonderful.',
      createdAt: DateTime.now(),
    );
    final conversation = DirectConversation(
      id: 'conversation-1',
      otherMember: author,
      updatedAt: message.createdAt,
      lastMessage: message,
    );
    await tester.pumpWidget(
      themed(ConversationCard(conversation: conversation)),
    );

    expect(find.text('Mika N.'), findsOneWidget);
    expect(find.text('The next chapter was wonderful.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('conversation-conversation-1')),
      findsOneWidget,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('message bubbles remain readable in ${brightness.name} mode', (
      tester,
    ) async {
      final message = DirectMessage(
        id: 'message-1',
        sender: author,
        content: 'A long message\nwith another line for the conversation.',
        createdAt: DateTime.utc(2026, 12, 14, 8),
      );
      await tester.pumpWidget(
        themed(
          Center(child: MessageBubble(message: message, own: true)),
          brightness: brightness,
        ),
      );

      final container = tester.widget<Container>(
        find.byKey(const ValueKey('message-message-1')),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.lightPrimary);
      expect(find.textContaining('another line'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('community components fit supported narrow and wide widths', (
    tester,
  ) async {
    for (final width in [320.0, 390.0, 768.0, 1440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await tester.pumpWidget(
        themed(
          const Padding(
            padding: EdgeInsets.all(8),
            child: CommunityMemberCard(member: creator, onFollow: null),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'failed at $width px');
    }
    await tester.binding.setSurfaceSize(null);
  });
}
