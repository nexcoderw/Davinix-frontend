import 'package:danivix/app/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('public tabs never wait for credential storage', () async {
    var reads = 0;
    Future<bool> unavailableStorage() async {
      reads++;
      throw Exception('Credential storage unavailable');
    }

    for (final path in ['/', '/stories', '/community', '/stories/id/read']) {
      expect(
        await resolveAuthRedirect(path: path, readSession: unavailableStorage),
        isNull,
      );
    }
    expect(reads, 0);
    expect(
      await resolveAuthRedirect(
        path: '/profile',
        readSession: unavailableStorage,
      ),
      '/login',
    );
    expect(reads, 1);
  });
  test('allows guests to open login signup and onboarding', () {
    expect(authRedirect(path: '/login', authenticated: false), isNull);
    expect(authRedirect(path: '/signup', authenticated: false), isNull);
    expect(authRedirect(path: '/onboarding', authenticated: false), isNull);
  });

  test('allows guest discovery but protects social and account routes', () {
    expect(authRedirect(path: '/', authenticated: false), isNull);
    expect(authRedirect(path: '/stories', authenticated: false), isNull);
    expect(
      authRedirect(path: '/stories/id/read', authenticated: false),
      isNull,
    );
    expect(authRedirect(path: '/creators/id', authenticated: false), isNull);
    expect(authRedirect(path: '/community', authenticated: false), isNull);
    expect(authRedirect(path: '/profile', authenticated: false), '/login');
    expect(
      authRedirect(
        path: '/stories/id/chapters/chapter/invite',
        authenticated: false,
      ),
      '/login',
    );
    expect(
      authRedirect(
        path: '/stories/id/chapters/chapter/readers',
        authenticated: false,
      ),
      '/login',
    );
    expect(authRedirect(path: '/signup', authenticated: true), '/');
    expect(authRedirect(path: '/stories/id/read', authenticated: true), isNull);
  });
}
