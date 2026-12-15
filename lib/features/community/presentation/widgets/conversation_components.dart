import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../../core/widgets/layouts/responsive_layout.dart';
import '../../domain/community_models.dart';
import 'community_member_card.dart';

class ConversationCard extends StatelessWidget {
  const ConversationCard({required this.conversation, super.key});

  final DirectConversation conversation;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final member = conversation.otherMember;
    final name = member.displayName.trim().isEmpty
        ? member.username
        : member.displayName.trim();
    return Material(
      key: ValueKey('conversation-${conversation.id}'),
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: () => context.push('/messages/${conversation.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              CommunityAvatar(name: name, avatarUrl: member.avatarUrl),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          communityTimestamp(
                            conversation.lastMessage?.createdAt ??
                                conversation.updatedAt,
                            context,
                          ),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.mutedText),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      conversation.lastMessage?.content ??
                          'Start the conversation',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppIcon(AppIcons.chevronRight, color: colors.mutedText, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.own,
    this.showSender = false,
    super.key,
  });

  final DirectMessage message;
  final bool own;
  final bool showSender;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final receivedBackground = colors.secondarySurface;
    final receivedForeground = colors.primaryText;
    return Semantics(
      label:
          '${own ? 'Sent' : 'Received'} message, ${communityTimestamp(message.createdAt, context)}',
      child: Align(
        alignment: own
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          key: ValueKey('message-${message.id}'),
          constraints: BoxConstraints(
            maxWidth: (MediaQuery.sizeOf(context).width * .78).clamp(
              1,
              AppResponsive.messageMaxWidth,
            ),
          ),
          margin: const EdgeInsets.only(bottom: AppSpacing.xxs),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: own ? colors.primaryButton : receivedBackground,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(AppRadii.large),
              topEnd: const Radius.circular(AppRadii.large),
              bottomStart: Radius.circular(
                own ? AppRadii.large : AppRadii.small,
              ),
              bottomEnd: Radius.circular(own ? AppRadii.small : AppRadii.large),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!own && showSender) ...[
                Text(
                  message.sender.displayName.trim().isEmpty
                      ? '@${message.sender.username}'
                      : message.sender.displayName,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.information,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
              ],
              Text(
                message.content,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: own ? colors.onPrimaryButton : receivedForeground,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  DateFormat.jm().format(message.createdAt.toLocal()),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: own ? colors.onPrimaryButton : colors.mutedText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MessageDateSeparator extends StatelessWidget {
  const MessageDateSeparator({required this.date, super.key});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final label = day == today
        ? 'Today'
        : day == today.subtract(const Duration(days: 1))
        ? 'Yesterday'
        : DateFormat.yMMMd().format(local);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Expanded(child: Divider(color: colors.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(child: Divider(color: colors.border)),
          ],
        ),
      ),
    );
  }
}

String communityTimestamp(DateTime value, BuildContext context) {
  final local = value.toLocal();
  final now = DateTime.now();
  final sameDay =
      local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  return sameDay
      ? DateFormat.jm().format(local)
      : DateFormat.MMMd().format(local);
}
