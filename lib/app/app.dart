import 'package:flutter/material.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class DanivixApp extends StatelessWidget {
  const DanivixApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'DANIVIX',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.dark,
    routerConfig: appRouter,
  );
}
