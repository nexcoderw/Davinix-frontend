import 'package:flutter/material.dart';

import '../core/storage/app_preferences.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import '../features/community/presentation/call_screens.dart';

class DanivixApp extends StatefulWidget {
  const DanivixApp({super.key});

  @override
  State<DanivixApp> createState() => _DanivixAppState();
}

class _DanivixAppState extends State<DanivixApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _restoreTheme();
  }

  Future<void> _restoreTheme() async {
    final usesLightTheme = await AppPreferences().usesLightTheme();
    if (mounted && usesLightTheme) {
      setState(() => _themeMode = ThemeMode.light);
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
    await AppPreferences().setUsesLightTheme(mode == ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) => DanivixThemeController(
    themeMode: _themeMode,
    onChanged: _setThemeMode,
    child: MaterialApp.router(
      title: 'DANIVIX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      routerConfig: appRouter,
      builder: (context, child) => Stack(
        children: [
          child ?? const SizedBox.shrink(),
          const IncomingCallMonitor(),
        ],
      ),
    ),
  );
}
