import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../domain/community_models.dart';
import '../community_widgets.dart';

class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({
    required this.name,
    this.avatarUrl,
    this.size = 48,
    super.key,
  });

  final String name;
  final String? avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = name.trim().isEmpty ? 'Community member' : name.trim();
    return Semantics(
      image: true,
      label: '$label profile photo',
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: avatarUrl == null || avatarUrl!.isEmpty
              ? _AvatarPlaceholder(colors: colors)
              : Image.network(
                  avatarUrl!,
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (_, _, _) => _AvatarPlaceholder(colors: colors),
                ),
        ),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.colors});

  final AppThemeColors colors;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: colors.secondarySurface,
    child: Center(
      child: AppIcon(
        AppIcons.personOutlineRounded,
        color: colors.information,
        size: 22,
      ),
    ),
  );
}

class CommunityMemberCard extends StatelessWidget {
  const CommunityMemberCard({
    required this.member,
    required this.onFollow,
    this.following,
    this.followingBusy = false,
    this.showFollow = true,
    this.onTap,
    super.key,
  });

  final CreatorProfile member;
  final bool? following;
  final bool followingBusy;
  final bool showFollow;
  final VoidCallback? onFollow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final displayName = member.displayName.trim().isEmpty
        ? member.username
        : member.displayName.trim();
    final isFollowing = following ?? member.isFollowing;
    return Material(
      key: ValueKey('community-member-${member.id}'),
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: onTap ?? () => context.push('/creators/${member.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommunityAvatar(name: displayName, avatarUrl: member.avatarUrl),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (member.isVerified) ...[
                          const SizedBox(width: AppSpacing.xxs),
                          AppIcon(
                            AppIcons.verified,
                            semanticLabel: 'Verified member',
                            color: colors.information,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '@${member.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                    if (member.biography.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        member.biography.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showFollow) ...[
                const SizedBox(width: AppSpacing.xs),
                FollowButton(
                  following: isFollowing,
                  loading: followingBusy,
                  compact: true,
                  onPressed: followingBusy ? null : onFollow,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
