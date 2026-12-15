import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/storage/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final initialThemeMode = await AppPreferences().themeMode();
  runApp(ProviderScope(child: DanivixApp(initialThemeMode: initialThemeMode)));
}
