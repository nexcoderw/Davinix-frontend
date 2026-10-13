class StudioProject {
  const StudioProject({
    required this.id,
    required this.title,
    required this.status,
    required this.genreName,
  });
  final String id;
  final String title;
  final String status;
  final String genreName;

  factory StudioProject.fromJson(Map<String, dynamic> json) => StudioProject(
    id: json['id'] as String,
    title: json['title'] as String,
    status: json['status'] as String,
    genreName: json['genre_name'] as String? ?? '',
  );
}

class StudioScript {
  const StudioScript({required this.content, required this.version});
  final String content;
  final int version;

  factory StudioScript.fromJson(Map<String, dynamic> json) => StudioScript(
    content: json['content'] as String? ?? '',
    version: json['version'] as int,
  );
}
