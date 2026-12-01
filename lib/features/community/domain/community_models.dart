class CreatorProfile {
  const CreatorProfile({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.username,
    required this.biography,
    required this.followerCount,
    required this.followingCount,
    required this.publishedStoryCount,
    required this.isFollowing,
    required this.isVerified,
    this.avatarUrl,
    this.coverUrl,
    this.publicRegion = '',
  });
  final String id, userId, displayName, username, biography, publicRegion;
  final int followerCount, followingCount, publishedStoryCount;
  final bool isFollowing, isVerified;
  final String? avatarUrl, coverUrl;
  factory CreatorProfile.fromJson(Map<String, dynamic> json) => CreatorProfile(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    displayName: json['display_name'] as String,
    username: json['username'] as String,
    biography: json['biography'] as String? ?? '',
    publicRegion: json['public_region'] as String? ?? '',
    followerCount: json['follower_count'] as int? ?? 0,
    followingCount: json['following_count'] as int? ?? 0,
    publishedStoryCount: json['published_story_count'] as int? ?? 0,
    isFollowing: json['is_following'] as bool? ?? false,
    isVerified: json['is_verified'] as bool? ?? false,
    avatarUrl: _text(json['avatar_url']),
    coverUrl: _text(json['cover_url']),
  );
}

class StoryReaction {
  const StoryReaction({required this.count, required this.liked});
  final int count;
  final bool liked;

  factory StoryReaction.fromJson(Map<String, dynamic> json) => StoryReaction(
    count: json['count'] as int? ?? 0,
    liked: json['liked'] as bool? ?? false,
  );
}

class StoryComment {
  const StoryComment({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
  });
  final String id, content;
  final CommunityAuthor author;
  final DateTime createdAt;

  factory StoryComment.fromJson(Map<String, dynamic> json) => StoryComment(
    id: json['id'] as String,
    author: CommunityAuthor.fromJson(json['author'] as Map<String, dynamic>),
    content: json['content'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}

class DirectMessage {
  const DirectMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.createdAt,
    this.readAt,
  });
  final String id, content;
  final CommunityAuthor sender;
  final DateTime createdAt;
  final DateTime? readAt;

  factory DirectMessage.fromJson(Map<String, dynamic> json) => DirectMessage(
    id: json['id'] as String,
    sender: CommunityAuthor.fromJson(json['sender'] as Map<String, dynamic>),
    content: json['content'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    readAt: _date(json['read_at']),
  );
}

class DirectConversation {
  const DirectConversation({
    required this.id,
    required this.otherMember,
    required this.updatedAt,
    this.lastMessage,
  });
  final String id;
  final CommunityAuthor otherMember;
  final DateTime updatedAt;
  final DirectMessage? lastMessage;

  factory DirectConversation.fromJson(Map<String, dynamic> json) =>
      DirectConversation(
        id: json['id'] as String,
        otherMember: CommunityAuthor.fromJson(
          json['other_member'] as Map<String, dynamic>,
        ),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        lastMessage: json['last_message'] == null
            ? null
            : DirectMessage.fromJson(
                json['last_message'] as Map<String, dynamic>,
              ),
      );
}

class ReaderPresenceMember extends CommunityAuthor {
  const ReaderPresenceMember({
    required super.id,
    required super.username,
    required super.displayName,
    required this.creatorProfileId,
    required this.isFollowing,
    required this.followsYou,
    required this.canMessage,
    super.avatarUrl,
  });

  final String creatorProfileId;
  final bool isFollowing;
  final bool followsYou;
  final bool canMessage;

  factory ReaderPresenceMember.fromJson(Map<String, dynamic> json) =>
      ReaderPresenceMember(
        id: json['id'] as String,
        username: json['username'] as String,
        displayName: json['display_name'] as String? ?? '',
        avatarUrl: _text(json['avatar_url']),
        creatorProfileId: json['creator_profile_id'] as String,
        isFollowing: json['is_following'] as bool? ?? false,
        followsYou: json['follows_you'] as bool? ?? false,
        canMessage: json['can_message'] as bool? ?? false,
      );
}

class ReaderPresenceSnapshot {
  const ReaderPresenceSnapshot({
    required this.activeCount,
    required this.readers,
  });

  final int activeCount;
  final List<ReaderPresenceMember> readers;

  factory ReaderPresenceSnapshot.fromJson(Map<String, dynamic> json) =>
      ReaderPresenceSnapshot(
        activeCount: json['active_count'] as int? ?? 0,
        readers: (json['readers'] as List<dynamic>? ?? const [])
            .map(
              (value) =>
                  ReaderPresenceMember.fromJson(value as Map<String, dynamic>),
            )
            .toList(),
      );
}

class DirectCall {
  const DirectCall({
    required this.id,
    required this.mode,
    required this.status,
    required this.isCaller,
    required this.otherMember,
    required this.iceServers,
  });

  final String id;
  final String mode;
  final String status;
  final bool isCaller;
  final CommunityAuthor otherMember;
  final List<Map<String, dynamic>> iceServers;

  bool get isFinished => const {'ended', 'rejected', 'missed'}.contains(status);

  factory DirectCall.fromJson(Map<String, dynamic> json) => DirectCall(
    id: json['id'] as String,
    mode: json['mode'] as String,
    status: json['status'] as String,
    isCaller: json['is_caller'] as bool? ?? false,
    otherMember: CommunityAuthor.fromJson(
      json['other_member'] as Map<String, dynamic>,
    ),
    iceServers: (json['ice_servers'] as List<dynamic>? ?? const [])
        .map((value) => Map<String, dynamic>.from(value as Map))
        .toList(),
  );
}

class DirectCallSignal {
  const DirectCallSignal({
    required this.id,
    required this.kind,
    required this.payload,
  });

  final String id;
  final String kind;
  final Map<String, dynamic> payload;

  factory DirectCallSignal.fromJson(Map<String, dynamic> json) =>
      DirectCallSignal(
        id: json['id'] as String,
        kind: json['kind'] as String,
        payload: Map<String, dynamic>.from(json['payload'] as Map),
      );
}

class CommunityAuthor {
  const CommunityAuthor({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
  });
  final String id, username, displayName;
  final String? avatarUrl;
  factory CommunityAuthor.fromJson(Map<String, dynamic> json) =>
      CommunityAuthor(
        id: json['id'] as String,
        username: json['username'] as String,
        displayName: json['display_name'] as String? ?? '',
        avatarUrl: _text(json['avatar_url']),
      );
}

class MovieComment {
  const MovieComment({
    required this.id,
    required this.author,
    required this.content,
    required this.replyCount,
    required this.createdAt,
    this.parentId,
  });
  final String id, content;
  final CommunityAuthor author;
  final int replyCount;
  final DateTime createdAt;
  final String? parentId;
  factory MovieComment.fromJson(Map<String, dynamic> json) => MovieComment(
    id: json['id'] as String,
    author: CommunityAuthor.fromJson(json['author'] as Map<String, dynamic>),
    content: json['content'] as String,
    replyCount: json['reply_count'] as int? ?? 0,
    createdAt: DateTime.parse(json['created_at'] as String),
    parentId: _text(json['parent_id']),
  );
}

class MovieReview {
  const MovieReview({
    required this.id,
    required this.author,
    required this.rating,
    required this.text,
    required this.createdAt,
  });
  final String id, text;
  final CommunityAuthor author;
  final int rating;
  final DateTime createdAt;
  factory MovieReview.fromJson(Map<String, dynamic> json) => MovieReview(
    id: json['id'] as String,
    author: CommunityAuthor.fromJson(json['author'] as Map<String, dynamic>),
    rating: json['rating'] as int,
    text: json['review_text'] as String? ?? '',
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}

class ReviewPage {
  const ReviewPage({
    required this.reviews,
    required this.average,
    required this.count,
  });
  final List<MovieReview> reviews;
  final double average;
  final int count;
}

class CommunityNotification {
  const CommunityNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.destinationPath,
    required this.isRead,
    required this.createdAt,
    this.notificationType = '',
    this.actor,
  });
  final String id, title, message, destinationPath, notificationType;
  final bool isRead;
  final DateTime createdAt;
  final CommunityAuthor? actor;
  factory CommunityNotification.fromJson(Map<String, dynamic> json) =>
      CommunityNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        destinationPath: json['destination_path'] as String? ?? '',
        notificationType: json['notification_type'] as String? ?? '',
        actor: json['actor'] is Map<String, dynamic>
            ? CommunityAuthor.fromJson(json['actor'] as Map<String, dynamic>)
            : null,
        isRead: json['is_read'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class NotificationPreferences {
  const NotificationPreferences({
    required this.newFollowerEnabled,
    required this.commentReplyEnabled,
    required this.creatorReleaseEnabled,
    required this.publicationUpdatesEnabled,
  });

  final bool newFollowerEnabled;
  final bool commentReplyEnabled;
  final bool creatorReleaseEnabled;
  final bool publicationUpdatesEnabled;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      NotificationPreferences(
        newFollowerEnabled: json['new_follower_enabled'] as bool? ?? true,
        commentReplyEnabled: json['comment_reply_enabled'] as bool? ?? true,
        creatorReleaseEnabled: json['creator_release_enabled'] as bool? ?? true,
        publicationUpdatesEnabled:
            json['publication_updates_enabled'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
    'new_follower_enabled': newFollowerEnabled,
    'comment_reply_enabled': commentReplyEnabled,
    'creator_release_enabled': creatorReleaseEnabled,
    'publication_updates_enabled': publicationUpdatesEnabled,
  };

  NotificationPreferences copyWith({
    bool? newFollowerEnabled,
    bool? commentReplyEnabled,
    bool? creatorReleaseEnabled,
    bool? publicationUpdatesEnabled,
  }) => NotificationPreferences(
    newFollowerEnabled: newFollowerEnabled ?? this.newFollowerEnabled,
    commentReplyEnabled: commentReplyEnabled ?? this.commentReplyEnabled,
    creatorReleaseEnabled: creatorReleaseEnabled ?? this.creatorReleaseEnabled,
    publicationUpdatesEnabled:
        publicationUpdatesEnabled ?? this.publicationUpdatesEnabled,
  );
}

String? _text(Object? value) {
  final text = value as String?;
  return text == null || text.isEmpty ? null : text;
}

DateTime? _date(Object? value) {
  final text = value as String?;
  return text == null || text.isEmpty ? null : DateTime.parse(text);
}
