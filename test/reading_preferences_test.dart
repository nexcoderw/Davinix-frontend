import 'package:danivix/features/writing/data/reading_preferences_repository.dart';
import 'package:danivix/features/writing/data/reading_progress_repository.dart';
import 'package:danivix/features/writing/domain/reading_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reading preferences persist independently for each account', () async {
    final repository = ReadingPreferencesRepository();
    const preferences = ReadingPreferences(
      appearance: ReadingAppearance.sepia,
      fontSize: 22,
      lineHeight: 2,
      font: ReadingFont.sansSerif,
    );

    expect(await repository.load('reader-a'), isNull);
    await repository.save('reader-a', preferences);

    final restored = await repository.load('reader-a');
    expect(restored?.appearance, ReadingAppearance.sepia);
    expect(restored?.fontSize, 22);
    expect(restored?.lineHeight, 2);
    expect(restored?.font, ReadingFont.sansSerif);
    expect(await repository.load('reader-b'), isNull);

    await repository.reset('reader-a');
    expect(await repository.load('reader-a'), isNull);
  });

  test('invalid saved preferences fall back safely', () async {
    SharedPreferences.setMockInitialValues({
      'reading_preferences_v1_guest': '{not-json',
    });

    expect(await ReadingPreferencesRepository().load(null), isNull);
    expect(
      ReadingPreferences.defaults(darkApplicationTheme: true).appearance,
      ReadingAppearance.dark,
    );
  });

  test(
    'local positions and current chapters are real and account isolated',
    () async {
      final repository = ReadingProgressRepository();

      await repository.savePosition('reader-a', 'story', 'chapter', .63);
      await repository.saveLastChapter('reader-a', 'story', 'chapter');

      expect(
        await repository.position('reader-a', 'story', 'chapter'),
        closeTo(.63, .001),
      );
      expect(await repository.lastChapter('reader-a', 'story'), 'chapter');
      expect(await repository.position('reader-b', 'story', 'chapter'), isNull);
      expect(await repository.lastChapter('reader-b', 'story'), isNull);
    },
  );

  test('preference values are clamped to accessible reader ranges', () {
    const preferences = ReadingPreferences(appearance: ReadingAppearance.light);

    final clamped = preferences.copyWith(fontSize: 80, lineHeight: .5);
    expect(clamped.fontSize, ReadingPreferences.maximumFontSize);
    expect(clamped.lineHeight, ReadingPreferences.minimumLineHeight);
  });
}
