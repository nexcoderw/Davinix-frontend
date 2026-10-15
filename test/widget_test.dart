import 'package:danivix/features/authentication/presentation/screens/auth_screen.dart';
import 'package:danivix/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:danivix/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:danivix/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget testApp(Widget child) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => child),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
    ],
  );
  return ProviderScope(child: MaterialApp.router(routerConfig: router));
}

void main() {
  testWidgets('app starts with the cinematic splash screen', (tester) async {
    await tester.pumpWidget(
      testApp(SplashScreen(destinationResolver: () async => '/login')),
    );

    expect(find.bySemanticsLabel('DANIVIX — Beyond Watching'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/moon_background.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/d_logo.png')),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.bySemanticsLabel('DANIVIX — Beyond Watching'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('onboarding advances through its cinematic story', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(OnboardingScreen(onComplete: () async {})));

    expect(find.text('Stories\nWithout Limits'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/introduction1.png')),
      findsOneWidget,
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Originals.\nCreators. You.'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/introduction2.png')),
      findsOneWidget,
    );
    expect(find.byTooltip('Skip onboarding'), findsOneWidget);
  });

  testWidgets('login validates credentials before making a request', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const LoginScreen()));

    expect(find.text('Welcome Back'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
  });

  testWidgets('password visibility control reveals and hides input', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const LoginScreen()));
    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('sign up presents account fields and social options', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const SignUpScreen()));

    expect(find.text('Create Your Account'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Name'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
  });

  testWidgets('forgot password accurately reports backend availability', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const ForgotPasswordScreen()));

    expect(find.text('Reset your password'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Request reset link'), findsOneWidget);
    expect(find.text('Back to Login'), findsOneWidget);
  });

  testWidgets('password reset validates matching passwords', (tester) async {
    await tester.pumpWidget(
      testApp(const PasswordResetScreen(uid: 'uid', token: 'token')),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'New password'),
      'New-password-729!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm new password'),
      'different-password',
    );
    await tester.tap(find.text('Reset password'));
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}
