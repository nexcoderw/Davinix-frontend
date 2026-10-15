import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/storage/app_preferences.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({this.destinationResolver, super.key});
  final Future<String> Function()? destinationResolver;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _minimumDisplayDuration = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    final minimumDisplay = Future<void>.delayed(_minimumDisplayDuration);
    final destination =
        await (widget.destinationResolver?.call() ?? _defaultDestination());
    await minimumDisplay;
    if (mounted) context.go(destination);
  }

  Future<String> _defaultDestination() async {
    const secureStorage = FlutterSecureStorage();
    try {
      if (await const TokenStorage(secureStorage).refresh() != null) {
        final restored = await ref
            .read(authControllerProvider.notifier)
            .restore();
        return restored ? '/' : '/login';
      }
      if (await AppPreferences().hasCompletedOnboarding()) {
        return '/login';
      }
    } catch (_) {
      // A storage failure must not trap the user on the splash screen.
    }
    return '/onboarding';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Image(
            image: AssetImage('assets/images/moon_background.png'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
            excludeFromSemantics: true,
          ),
          Align(
            alignment: Alignment(0, -0.43),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 80),
              child: Semantics(
                image: true,
                label: 'DANIVIX — Beyond Watching',
                child: Image(
                  image: AssetImage('assets/images/d_logo.png'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
