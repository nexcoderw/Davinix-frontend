class TextChapter {
  const TextChapter({
    required this.id,
    required this.title,
    required this.content,
    required this.position,
  });

  final String id;
  final String title;
  final String content;
  final int position;

  factory TextChapter.fromJson(Map<String, dynamic> json) => TextChapter(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
    position: json['position'] as int? ?? 0,
  );
}

class TextStory {
  const TextStory({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.coverUrl,
    required this.status,
    required this.genreName,
    required this.chapters,
  });

  final String id;
  final String title;
  final String synopsis;
  final String coverUrl;
  final String status;
  final String genreName;
  final List<TextChapter> chapters;

  bool get isPublished => status == 'published';

  factory TextStory.fromJson(Map<String, dynamic> json) => TextStory(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    synopsis: json['synopsis'] as String? ?? '',
    coverUrl: json['cover_url'] as String? ?? '',
    status: json['status'] as String? ?? 'draft',
    genreName: json['genre_name'] as String? ?? '',
    chapters: (json['chapters'] as List<dynamic>? ?? const [])
        .map((value) => TextChapter.fromJson(value as Map<String, dynamic>))
        .toList(),
  );
}
