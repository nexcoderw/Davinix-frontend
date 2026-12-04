enum ReadingAppearance { light, sepia, dark }

enum ReadingFont { serif, sansSerif }

class ReadingPreferences {
  const ReadingPreferences({
    required this.appearance,
    this.fontSize = defaultFontSize,
    this.lineHeight = defaultLineHeight,
    this.font = ReadingFont.serif,
  });

  static const defaultFontSize = 18.0;
  static const defaultLineHeight = 1.8;
  static const minimumFontSize = 14.0;
  static const maximumFontSize = 28.0;
  static const minimumLineHeight = 1.4;
  static const maximumLineHeight = 2.2;

  final ReadingAppearance appearance;
  final double fontSize;
  final double lineHeight;
  final ReadingFont font;

  factory ReadingPreferences.defaults({required bool darkApplicationTheme}) =>
      ReadingPreferences(
        appearance: darkApplicationTheme
            ? ReadingAppearance.dark
            : ReadingAppearance.light,
      );

  ReadingPreferences copyWith({
    ReadingAppearance? appearance,
    double? fontSize,
    double? lineHeight,
    ReadingFont? font,
  }) => ReadingPreferences(
    appearance: appearance ?? this.appearance,
    fontSize: (fontSize ?? this.fontSize).clamp(
      minimumFontSize,
      maximumFontSize,
    ),
    lineHeight: (lineHeight ?? this.lineHeight).clamp(
      minimumLineHeight,
      maximumLineHeight,
    ),
    font: font ?? this.font,
  );

  Map<String, Object> toJson() => {
    'appearance': appearance.name,
    'font_size': fontSize,
    'line_height': lineHeight,
    'font': font.name,
  };

  factory ReadingPreferences.fromJson(Map<String, dynamic> json) {
    final appearanceName = json['appearance'] as String?;
    final fontName = json['font'] as String?;
    return ReadingPreferences(
      appearance: ReadingAppearance.values.firstWhere(
        (value) => value.name == appearanceName,
        orElse: () => ReadingAppearance.light,
      ),
      fontSize: ((json['font_size'] as num?)?.toDouble() ?? defaultFontSize)
          .clamp(minimumFontSize, maximumFontSize),
      lineHeight:
          ((json['line_height'] as num?)?.toDouble() ?? defaultLineHeight)
              .clamp(minimumLineHeight, maximumLineHeight),
      font: ReadingFont.values.firstWhere(
        (value) => value.name == fontName,
        orElse: () => ReadingFont.serif,
      ),
    );
  }
}
