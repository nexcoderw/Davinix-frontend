import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../domain/community_models.dart';

class CreatorProfileHeader extends StatelessWidget {
  const CreatorProfileHeader({required this.profile, super.key});
  final CreatorProfile profile;
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final name = profile.displayName.trim().isEmpty
        ? profile.username
        : profile.displayName.trim();
    return Column(
      children: [
        _ProfileAvatar(name: name, avatarUrl: profile.avatarUrl),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            if (profile.isVerified)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xs),
                child: AppIcon(
                  AppIcons.verified,
                  color: colors.information,
                  size: 20,
                ),
              ),
          ],
        ),
        Text(
          '@${profile.username}',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: colors.secondaryText),
        ),
        if (profile.publicRegion.isNotEmpty)
          Text(
            profile.publicRegion,
            style: TextStyle(color: colors.secondaryText),
          ),
        if (profile.biography.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(profile.biography, textAlign: TextAlign.center),
          ),
        ],
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.name, this.avatarUrl});

  final String name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: '$name profile photo',
    child: SizedBox.square(
      dimension: 104,
      child: ClipOval(
        child: avatarUrl == null || avatarUrl!.isEmpty
            ? _AvatarPlaceholder(name: name)
            : Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                cacheWidth: (104 * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                errorBuilder: (_, _, _) => _AvatarPlaceholder(name: name),
              ),
      ),
    ),
  );
}

class FollowButton extends StatelessWidget {
  const FollowButton({
    required this.following,
    required this.onPressed,
    this.loading = false,
    this.compact = false,
    super.key,
  });
  final bool following;
  final VoidCallback? onPressed;
  final bool loading;
  final bool compact;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: compact ? AppSizes.minTouchTarget : null,
    child: AppButton(
      label: following ? 'Following' : 'Follow',
      variant: following
          ? AppButtonVariant.secondary
          : AppButtonVariant.primary,
      selected: following,
      loading: loading,
      leadingIcon: following
          ? AppIcons.checkRounded
          : AppIcons.personAddAlt1Rounded,
      onPressed: onPressed,
    ),
  );
}

class CommentCard extends StatelessWidget {
  const CommentCard({
    required this.comment,
    this.onReply,
    this.onReport,
    super.key,
  });
  final MovieComment comment;
  final VoidCallback? onReply;
  final VoidCallback? onReport;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AvatarRing(author: comment.author),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '@${comment.author.username}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    _relativeTime(comment.createdAt),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                comment.content,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Row(
                children: [
                  AppIcon(
                    AppIcons.favoriteBorder,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text('${comment.replyCount} replies'),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Report comment',
                    onPressed: onReport,
                    icon: const AppIcon(AppIcons.flagOutlined, size: 20),
                  ),
                  TextButton(onPressed: onReply, child: const Text('Reply')),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AvatarRing extends StatelessWidget {
  const _AvatarRing({required this.author});
  final CommunityAuthor author;
  @override
  Widget build(BuildContext context) => Container(
    width: 68,
    height: 68,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.appColors.secondarySurface,
      border: Border.all(
        color: Theme.of(context).colorScheme.primary,
        width: 2,
      ),
    ),
    child: ClipOval(
      child: author.avatarUrl == null
          ? _AvatarPlaceholder(name: author.displayName)
          : Image.network(
              author.avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  _AvatarPlaceholder(name: author.displayName),
            ),
    ),
  );
}

class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    required this.value,
    required this.onChanged,
    super.key,
  });
  final int value;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value out of 5 stars',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
        (index) => IconButton(
          tooltip: '${index + 1} stars',
          onPressed: () => onChanged(index + 1),
          icon: AppIcon(
            index < value ? AppIcons.star : AppIcons.starBorder,
            color: AppColors.warning,
          ),
        ),
      ),
    ),
  );
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({required this.review, this.onReport, super.key});
  final MovieReview review;
  final VoidCallback? onReport;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(
        review.author.displayName.isEmpty
            ? review.author.username
            : review.author.displayName,
      ),
      subtitle: Text(review.text),
      trailing: IconButton(
        tooltip: 'Report review',
        onPressed: onReport,
        icon: const AppIcon(AppIcons.flagOutlined),
      ),
    ),
  );
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.notification,
    required this.onTap,
    this.onMarkRead,
    this.readOverride,
    super.key,
  });
  final CommunityNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onMarkRead;
  final bool? readOverride;
  @override
  Widget build(BuildContext context) {
    final read = readOverride ?? notification.isRead;
    final colors = context.appColors;
    return Semantics(
      button: true,
      label:
          '${read ? 'Read' : 'Unread'} notification. ${notification.title}. ${notification.message}',
      child: Material(
        color: read
            ? Theme.of(context).colorScheme.surface
            : colors.informationContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _NotificationAvatar(actor: notification.actor),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                    fontWeight: read
                                        ? FontWeight.w400
                                        : FontWeight.w600,
                                  ),
                            ),
                          ),
                          if (!read)
                            Semantics(
                              label: 'Unread',
                              child: Padding(
                                padding: EdgeInsets.only(left: AppSpacing.xs),
                                child: CircleAvatar(
                                  radius: 3,
                                  backgroundColor: colors.information,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        notification.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _relativeTime(notification.createdAt),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onMarkRead != null)
                  IconButton(
                    tooltip: 'Mark as read',
                    onPressed: onMarkRead,
                    icon: AppIcon(
                      AppIcons.checkCircleOutline,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: AppSizes.inputIcon,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationAvatar extends StatelessWidget {
  const _NotificationAvatar({required this.actor});
  final CommunityAuthor? actor;
  @override
  Widget build(BuildContext context) {
    final name = actor == null
        ? 'Danivix'
        : actor!.displayName.trim().isEmpty
        ? actor!.username
        : actor!.displayName;
    final initial = name.trim().isEmpty
        ? 'D'
        : name.trim().characters.first.toUpperCase();
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Text(initial, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
    final url = actor?.avatarUrl;
    return Semantics(
      label: '$name profile photo',
      image: true,
      child: SizedBox.square(
        dimension: AppSizes.minTouchTarget,
        child: ClipOval(
          child: url == null || url.isEmpty
              ? fallback
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  cacheWidth:
                      (AppSizes.minTouchTarget *
                              MediaQuery.devicePixelRatioOf(context))
                          .round(),
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: context.appColors.secondarySurface),
    child: Center(
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
  );
}

String _relativeTime(DateTime value) {
  final difference = DateTime.now().difference(value);
  if (difference.isNegative || difference.inMinutes < 1) return 'now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
  if (difference.inHours < 24) return '${difference.inHours}h ago';
  return '${difference.inDays}d ago';
}

class NotificationBadge extends StatelessWidget {
  const NotificationBadge({
    required this.count,
    required this.child,
    super.key,
  });
  final int count;
  final Widget child;
  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: count > 0,
    label: Text(count > 99 ? '99+' : '$count'),
    child: child,
  );
}

Future<Map<String, String>?> showReportContentDialog(
  BuildContext context,
) async {
  final details = TextEditingController();
  String reason = 'spam';
  return showDialog<Map<String, String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Report content'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: reason,
              items: const [
                DropdownMenuItem(value: 'spam', child: Text('Spam')),
                DropdownMenuItem(
                  value: 'harassment',
                  child: Text('Harassment'),
                ),
                DropdownMenuItem(value: 'copyright', child: Text('Copyright')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (value) => setState(() => reason = value ?? 'other'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: details,
              decoration: const InputDecoration(
                labelText: 'Details (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, {
              'reason': reason,
              'details': details.text,
            }),
            child: const Text('Submit'),
          ),
        ],
      ),
    ),
  );
}
