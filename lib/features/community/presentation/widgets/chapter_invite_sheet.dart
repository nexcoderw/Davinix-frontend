import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../data/contact_repository.dart';
import '../../domain/contact_friend.dart';
import 'contact_phone_panel.dart';

class ChapterInviteSheet extends ConsumerStatefulWidget {
  const ChapterInviteSheet({
    required this.storyId,
    required this.chapterId,
    required this.chapterTitle,
    this.embedded = false,
    super.key,
  });
  final bool embedded;
  final String storyId;
  final String chapterId;
  final String chapterTitle;
  @override
  ConsumerState<ChapterInviteSheet> createState() => _ChapterInviteSheetState();
}

class _ChapterInviteSheetState extends ConsumerState<ChapterInviteSheet> {
  final phone = TextEditingController();
  List<ContactFriend>? friends;
  final sent = <String>{};
  String? sending;
  bool loading = false;
  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  Future<void> findFriends(bool device) async {
    if (loading) return;
    setState(() {
      loading = true;
    });
    try {
      final repo = ref.read(contactRepositoryProvider);
      final phones = device ? await repo.deviceNumbers() : [phone.text.trim()];
      final matches = await repo.match(phones);
      if (mounted) {
        setState(() {
          friends = matches;
          sent.clear();
        });
      }
    } catch (e) {
      if (mounted) showPrimaryToast(context, contactError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> invite(ContactFriend friend) async {
    if (sending != null || sent.contains(friend.userId)) return;
    setState(() {
      sending = friend.userId;
    });
    try {
      await ref
          .read(contactRepositoryProvider)
          .invite(widget.storyId, widget.chapterId, friend);
      if (mounted) {
        setState(() => sent.add(friend.userId));
        showPrimaryToast(
          context,
          'Invitation sent.',
          variant: AppToastVariant.success,
          icon: AppIcons.checkRounded,
        );
      }
    } catch (e) {
      if (mounted) showPrimaryToast(context, contactError(e));
    } finally {
      if (mounted) setState(() => sending = null);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.embedded)
              Text(
                'Invite a friend',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Read ${widget.chapterTitle} together. Your friend receives a notification that opens this chapter.',
            ),
            const SizedBox(height: AppSpacing.lg),
            ContactPhonePanel(
              verifiedChild: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Find contacts already on Danivix. Only verified readers who allow contact discovery appear. Phone numbers are used for a one-time match; contact names and photos are not uploaded.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (ContactRepository.supportsDeviceContacts) ...[
                    PrimaryButton(
                      label: 'Find my phone contacts',
                      icon: AppIcons.peopleOutline,
                      loading: loading,
                      onPressed: () => findFriends(true),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Checks up to 500 phone numbers after you allow contact access.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppTextField(
                    controller: phone,
                    label: 'Friend’s phone number',
                    keyboardType: TextInputType.phone,
                    icon: AppIcons.callOutlined,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Find this friend',
                    icon: AppIcons.search,
                    onPressed: loading ? null : () => findFriends(false),
                  ),
                  if (friends != null && friends!.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Text(
                        'No discoverable friends found. Ask your friend to verify their phone number and enable contact discovery in their profile.',
                      ),
                    ),
                  ...?friends?.map(
                    (friend) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(friend.name),
                      trailing: FilledButton.icon(
                        onPressed:
                            sending != null || sent.contains(friend.userId)
                            ? null
                            : () => invite(friend),
                        icon: AppIcon(
                          sent.contains(friend.userId)
                              ? AppIcons.checkRounded
                              : AppIcons.sendOutlined,
                          size: 16,
                        ),
                        label: Text(
                          sent.contains(friend.userId)
                              ? 'Invited'
                              : sending == friend.userId
                              ? 'Sending…'
                              : 'Invite',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
