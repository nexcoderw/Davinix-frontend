class InteractiveCharacter {
  const InteractiveCharacter({
    required this.id,
    required this.name,
    required this.description,
    required this.role,
    required this.customizationConfig,
    this.imageUrl,
  });
  final String id;
  final String name;
  final String description;
  final String role;
  final String? imageUrl;
  final Map<String, dynamic> customizationConfig;

  factory InteractiveCharacter.fromJson(Map<String, dynamic> json) =>
      InteractiveCharacter(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        role: json['role'] as String,
        imageUrl: _optional(json['image_url']),
        customizationConfig:
            json['customization_config'] as Map<String, dynamic>? ?? const {},
      );
}

class InteractiveStory {
  const InteractiveStory({
    required this.id,
    required this.movieId,
    required this.title,
    required this.description,
    required this.version,
    required this.characters,
    this.estimatedDurationMinutes,
  });
  final String id;
  final String movieId;
  final String title;
  final String description;
  final int version;
  final int? estimatedDurationMinutes;
  final List<InteractiveCharacter> characters;

  factory InteractiveStory.fromJson(Map<String, dynamic> json) =>
      InteractiveStory(
        id: json['id'] as String,
        movieId: json['movie_id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        version: json['version'] as int,
        estimatedDurationMinutes: json['estimated_duration_minutes'] as int?,
        characters: (json['characters'] as List<dynamic>? ?? const [])
            .map(
              (item) =>
                  InteractiveCharacter.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
}

class StoryChoice {
  const StoryChoice({required this.id, required this.text});
  final String id;
  final String text;
  factory StoryChoice.fromJson(Map<String, dynamic> json) =>
      StoryChoice(id: json['id'] as String, text: json['text'] as String);
}

class StoryDecision {
  const StoryDecision({
    required this.id,
    required this.prompt,
    required this.choices,
    this.timeLimitSeconds,
  });
  final String id;
  final String prompt;
  final int? timeLimitSeconds;
  final List<StoryChoice> choices;
  factory StoryDecision.fromJson(Map<String, dynamic> json) => StoryDecision(
    id: json['id'] as String,
    prompt: json['prompt'] as String,
    timeLimitSeconds: json['time_limit_seconds'] as int?,
    choices: (json['choices'] as List<dynamic>? ?? const [])
        .map((item) => StoryChoice.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

class StoryScene {
  const StoryScene({
    required this.id,
    required this.title,
    required this.description,
    required this.previewMode,
    required this.isEnding,
    this.decision,
    this.playbackUrl,
    this.endingTitle,
    this.endingDescription,
  });
  final String id;
  final String title;
  final String description;
  final bool previewMode;
  final bool isEnding;
  final StoryDecision? decision;
  final String? playbackUrl;
  final String? endingTitle;
  final String? endingDescription;
  factory StoryScene.fromJson(Map<String, dynamic> json) => StoryScene(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    previewMode: json['preview_mode'] as bool? ?? false,
    isEnding: json['is_ending'] as bool? ?? false,
    decision: json['decision'] == null
        ? null
        : StoryDecision.fromJson(json['decision'] as Map<String, dynamic>),
    playbackUrl: _optional(json['playback_url']),
    endingTitle: _optional(json['ending_title']),
    endingDescription: _optional(json['ending_description']),
  );
}

class RecordedChoice {
  const RecordedChoice({required this.prompt, required this.choiceText});
  final String prompt;
  final String choiceText;
  factory RecordedChoice.fromJson(Map<String, dynamic> json) => RecordedChoice(
    prompt: json['prompt'] as String,
    choiceText: json['choice_text'] as String,
  );
}

class InteractiveSession {
  const InteractiveSession({
    required this.id,
    required this.storyId,
    required this.status,
    required this.choices,
    this.selectedCharacter,
    this.currentScene,
    this.customization = const {},
  });
  final String id;
  final String storyId;
  final String status;
  final InteractiveCharacter? selectedCharacter;
  final StoryScene? currentScene;
  final Map<String, dynamic> customization;
  final List<RecordedChoice> choices;

  factory InteractiveSession.fromJson(
    Map<String, dynamic> json,
  ) => InteractiveSession(
    id: json['id'] as String,
    storyId: json['story_id'] as String,
    status: json['status'] as String,
    selectedCharacter: json['selected_character'] == null
        ? null
        : InteractiveCharacter.fromJson(
            json['selected_character'] as Map<String, dynamic>,
          ),
    currentScene: json['current_scene'] == null
        ? null
        : StoryScene.fromJson(json['current_scene'] as Map<String, dynamic>),
    customization:
        (json['customization'] as Map<String, dynamic>?)?['attributes']
            as Map<String, dynamic>? ??
        const {},
    choices: (json['choices'] as List<dynamic>? ?? const [])
        .map((item) => RecordedChoice.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

String? _optional(Object? value) {
  final text = value as String?;
  return text == null || text.isEmpty ? null : text;
}
