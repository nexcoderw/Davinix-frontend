class CreatorProfile {
  const CreatorProfile({
    required this.id,
    required this.displayName,
    required this.username,
    required this.biography,
    required this.followerCount,
    required this.followingCount,
    required this.publishedMovieCount,
    required this.isFollowing,
    required this.isVerified,
    this.avatarUrl,
    this.coverUrl,
    this.publicRegion = '',
  });
  final String id, displayName, username, biography, publicRegion;
  final int followerCount, followingCount, publishedMovieCount;
  final bool isFollowing, isVerified;
  final String? avatarUrl, coverUrl;
  factory CreatorProfile.fromJson(Map<String, dynamic> json) => CreatorProfile(
    id: json['id'] as String,
    displayName: json['display_name'] as String,
    username: json['username'] as String,
    biography: json['biography'] as String? ?? '',
    publicRegion: json['public_region'] as String? ?? '',
    followerCount: json['follower_count'] as int? ?? 0,
    followingCount: json['following_count'] as int? ?? 0,
    publishedMovieCount: json['published_movie_count'] as int? ?? 0,
    isFollowing: json['is_following'] as bool? ?? false,
    isVerified: json['is_verified'] as bool? ?? false,
    avatarUrl: _text(json['avatar_url']),
    coverUrl: _text(json['cover_url']),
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
  });
  final String id, title, message, destinationPath;
  final bool isRead;
  final DateTime createdAt;
  factory CommunityNotification.fromJson(Map<String, dynamic> json) =>
      CommunityNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        destinationPath: json['destination_path'] as String? ?? '',
        isRead: json['is_read'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

String? _text(Object? value) {
  final text = value as String?;
  return text == null || text.isEmpty ? null : text;
}
