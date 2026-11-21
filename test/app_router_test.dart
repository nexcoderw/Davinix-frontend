import 'package:danivix/app/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('allows guests to open login signup and onboarding', () {
    expect(authRedirect(path: '/login', authenticated: false), isNull);
    expect(authRedirect(path: '/signup', authenticated: false), isNull);
    expect(authRedirect(path: '/onboarding', authenticated: false), isNull);
  });

  test(
    'protects application routes and redirects authenticated auth routes',
    () {
      expect(
        authRedirect(path: '/stories/id/read', authenticated: false),
        '/login',
      );
      expect(authRedirect(path: '/signup', authenticated: true), '/');
      expect(
        authRedirect(path: '/stories/id/read', authenticated: true),
        isNull,
      );
    },
  );
}
