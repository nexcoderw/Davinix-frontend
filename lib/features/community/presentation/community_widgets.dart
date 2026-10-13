import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../domain/community_models.dart';

class CreatorProfileHeader extends StatelessWidget {
  const CreatorProfileHeader({required this.profile, super.key});
  final CreatorProfile profile;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: 150,
        decoration: BoxDecoration(
          gradient: AppGradients.cinematic,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          image: profile.coverUrl == null
              ? null
              : DecorationImage(
                  image: NetworkImage(profile.coverUrl!),
                  fit: BoxFit.cover,
                ),
        ),
      ),
      Transform.translate(
        offset: const Offset(0, -38),
        child: CircleAvatar(
          radius: 46,
          backgroundColor: AppColors.primaryDark,
          backgroundImage: profile.avatarUrl == null
              ? null
              : NetworkImage(profile.avatarUrl!),
          child: profile.avatarUrl == null
              ? Text(
                  profile.displayName.characters.first.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall,
                )
              : null,
        ),
      ),
      Transform.translate(
        offset: const Offset(0, -28),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  profile.displayName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (profile.isVerified)
                  const Padding(
                    padding: EdgeInsets.only(left: AppSpacing.xs),
                    child: Icon(
                      Icons.verified,
                      color: AppColors.lavender,
                      size: 20,
                    ),
                  ),
              ],
            ),
            Text(
              '@${profile.username}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (profile.publicRegion.isNotEmpty) Text(profile.publicRegion),
            const SizedBox(height: AppSpacing.sm),
            Text(profile.biography, textAlign: TextAlign.center),
          ],
        ),
      ),
    ],
  );
}

class FollowButton extends StatelessWidget {
  const FollowButton({
    required this.following,
    required this.onPressed,
    super.key,
  });
  final bool following;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => following
      ? SecondaryButton(label: 'Unfollow', onPressed: onPressed)
      : PrimaryButton(label: 'Follow', onPressed: onPressed);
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
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            comment.author.displayName.isEmpty
                ? '@${comment.author.username}'
                : comment.author.displayName,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(comment.content),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Text(
                '${comment.replyCount} replies',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Report comment',
                onPressed: onReport,
                icon: const Icon(Icons.flag_outlined),
              ),
              TextButton(onPressed: onReply, child: const Text('Reply')),
            ],
          ),
        ],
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
          icon: Icon(
            index < value ? Icons.star : Icons.star_border,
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
        icon: const Icon(Icons.flag_outlined),
      ),
    ),
  );
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.notification,
    required this.onTap,
    super.key,
  });
  final CommunityNotification notification;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: notification.isRead ? AppColors.surface : AppColors.surfaceElevated,
    child: ListTile(
      leading: Icon(
        notification.isRead
            ? Icons.notifications_none
            : Icons.notifications_active,
        color: AppColors.lavender,
      ),
      title: Text(notification.title),
      subtitle: Text(notification.message),
      onTap: onTap,
    ),
  );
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
