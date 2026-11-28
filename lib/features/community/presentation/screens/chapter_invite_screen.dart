import 'package:flutter/material.dart';
import '../../../../core/widgets/navigation/app_top_bar.dart';
import '../widgets/chapter_invite_sheet.dart';

class ChapterInviteScreen extends StatelessWidget {
  const ChapterInviteScreen({
    required this.storyId,
    required this.chapterId,
    required this.chapterTitle,
    super.key,
  });
  final String storyId, chapterId, chapterTitle;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(title: 'Invite a friend'),
    body: ChapterInviteSheet(
      storyId: storyId,
      chapterId: chapterId,
      chapterTitle: chapterTitle,
      embedded: true,
    ),
  );
}
