import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/storage/token_storage.dart';
import 'package:danivix/features/authentication/data/repositories/api_auth_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage({this.accessToken, this.refreshToken})
    : super(const FlutterSecureStorage());

  String? accessToken;
  String? refreshToken;
  int clearCount = 0;

  @override
  Future<String?> access() async => accessToken;

  @override
  Future<String?> refresh() async => refreshToken;

  @override
  Future<void> save(String access, String refresh) async {
    accessToken = access;
    refreshToken = refresh;
  }

  @override
  Future<void> clear() async {
    clearCount += 1;
    accessToken = null;
    refreshToken = null;
  }
}

class StubResponse {
  const StubResponse(this.statusCode, [this.body]);

  final int statusCode;
  final Object? body;
}

class QueueAdapter implements HttpClientAdapter {
  QueueAdapter(this.responses);

  final List<StubResponse> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = responses.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(response.body ?? <String, dynamic>{}),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio stubDio(QueueAdapter adapter) => Dio()..httpClientAdapter = adapter;

Map<String, dynamic> userJson() => {
  'id': 'user-id',
  'email': 'viewer@example.com',
  'display_name': 'DANIVIX Viewer',
  'role': 'viewer',
};

void main() {
  test('login uses the Django contract and stores returned tokens', () async {
    final adapter = QueueAdapter([
      StubResponse(200, {
        'access': 'access-1',
        'refresh': 'refresh-1',
        'user': userJson(),
      }),
    ]);
    final tokens = FakeTokenStorage(
      accessToken: 'stale-access',
      refreshToken: 'stale-refresh',
    );
    final repository = ApiAuthRepository(
      ApiClient(
        client: stubDio(adapter),
        tokenStorage: tokens,
        baseUrl: 'http://test/api/v1',
      ),
    );

    final user = await repository.login(
      'viewer@example.com',
      'A-strong-password-938!',
    );

    expect(adapter.requests.single.path, '/auth/login/');
    expect(adapter.requests.single.headers['Authorization'], isNull);
    expect(adapter.requests.single.data, {
      'email': 'viewer@example.com',
      'password': 'A-strong-password-938!',
    });
    expect(tokens.accessToken, 'access-1');
    expect(tokens.refreshToken, 'refresh-1');
    expect(user.displayName, 'DANIVIX Viewer');
  });

  test(
    'registration sends the Django fields then establishes a session',
    () async {
      final adapter = QueueAdapter([
        StubResponse(201, userJson()),
        StubResponse(200, {
          'access': 'access-1',
          'refresh': 'refresh-1',
          'user': userJson(),
        }),
      ]);
      final tokens = FakeTokenStorage();
      final repository = ApiAuthRepository(
        ApiClient(
          client: stubDio(adapter),
          tokenStorage: tokens,
          baseUrl: 'http://test/api/v1',
        ),
      );

      final user = await repository.register(
        'DANIVIX Viewer',
        'viewer@example.com',
        'A-strong-password-938!',
      );

      expect(adapter.requests.first.path, '/auth/register/');
      expect(adapter.requests.first.data, {
        'full_name': 'DANIVIX Viewer',
        'email': 'viewer@example.com',
        'password': 'A-strong-password-938!',
      });
      expect(adapter.requests.last.path, '/auth/login/');
      expect(tokens.refreshToken, 'refresh-1');
      expect(user.email, 'viewer@example.com');
    },
  );

  test('profile refreshes an expired access token and retries once', () async {
    final apiAdapter = QueueAdapter([
      const StubResponse(401, {'detail': 'Token is invalid or expired'}),
      StubResponse(200, userJson()),
    ]);
    final refreshAdapter = QueueAdapter([
      const StubResponse(200, {'access': 'access-2', 'refresh': 'refresh-2'}),
    ]);
    final tokens = FakeTokenStorage(
      accessToken: 'expired-access',
      refreshToken: 'refresh-1',
    );
    final repository = ApiAuthRepository(
      ApiClient(
        client: stubDio(apiAdapter),
        refreshClient: stubDio(refreshAdapter),
        tokenStorage: tokens,
        baseUrl: 'http://test/api/v1',
      ),
    );

    final user = await repository.profile();

    expect(apiAdapter.requests, hasLength(2));
    expect(
      apiAdapter.requests.last.headers['Authorization'],
      'Bearer access-2',
    );
    expect(refreshAdapter.requests.single.path, '/auth/refresh/');
    expect(refreshAdapter.requests.single.data, {'refresh': 'refresh-1'});
    expect(tokens.accessToken, 'access-2');
    expect(tokens.refreshToken, 'refresh-2');
    expect(user.email, 'viewer@example.com');
  });

  test('profile image upload sends managed multipart data', () async {
    final adapter = QueueAdapter([StubResponse(200, userJson())]);
    final repository = ApiAuthRepository(
      ApiClient(
        client: stubDio(adapter),
        tokenStorage: FakeTokenStorage(accessToken: 'access-1'),
        baseUrl: 'http://test/api/v1',
      ),
    );

    await repository.uploadProfileImage(
      bytes: [0x89, 0x50, 0x4e, 0x47],
      filename: 'avatar.png',
      contentType: 'image/png',
    );

    expect(adapter.requests.single.path, '/auth/me/profile-image/');
    final form = adapter.requests.single.data as FormData;
    expect(Map<String, String>.fromEntries(form.fields)['kind'], 'avatar');
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.filename, 'avatar.png');
    expect(form.files.single.value.contentType.toString(), 'image/png');
  });

  test('invalid refresh clears the secure local session', () async {
    final apiAdapter = QueueAdapter([
      const StubResponse(401, {'detail': 'Token is invalid or expired'}),
    ]);
    final refreshAdapter = QueueAdapter([
      const StubResponse(401, {'detail': 'Token is invalid or expired'}),
    ]);
    final tokens = FakeTokenStorage(
      accessToken: 'expired-access',
      refreshToken: 'invalid-refresh',
    );
    final repository = ApiAuthRepository(
      ApiClient(
        client: stubDio(apiAdapter),
        refreshClient: stubDio(refreshAdapter),
        tokenStorage: tokens,
        baseUrl: 'http://test/api/v1',
      ),
    );

    await expectLater(repository.profile(), throwsA(isA<DioException>()));

    expect(tokens.clearCount, 1);
    expect(tokens.accessToken, isNull);
    expect(tokens.refreshToken, isNull);
  });

  test('logout revokes the refresh token and clears local tokens', () async {
    final adapter = QueueAdapter([const StubResponse(204)]);
    final tokens = FakeTokenStorage(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
    );
    final repository = ApiAuthRepository(
      ApiClient(
        client: stubDio(adapter),
        tokenStorage: tokens,
        baseUrl: 'http://test/api/v1',
      ),
    );

    await repository.logout();

    expect(adapter.requests.single.path, '/auth/logout/');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer access-1');
    expect(adapter.requests.single.data, {'refresh': 'refresh-1'});
    expect(tokens.clearCount, 1);
    expect(tokens.accessToken, isNull);
    expect(tokens.refreshToken, isNull);
  });
}
