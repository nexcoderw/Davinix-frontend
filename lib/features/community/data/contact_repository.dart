import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/contact_friend.dart';

final contactRepositoryProvider = Provider(
  (ref) => ContactRepository(ref.watch(apiClientProvider)),
);
final contactPhoneProvider = FutureProvider.autoDispose((ref) {
  ref.watch(authControllerProvider.select((state) => state.user?.id));
  return ref.watch(contactRepositoryProvider).phoneStatus();
});

class ContactPermissionDenied implements Exception {}

class ContactRepository {
  ContactRepository(this.client);
  final ApiClient client;
  static bool get supportsDeviceContacts =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<ContactPhoneStatus> phoneStatus() async => ContactPhoneStatus.fromJson(
    (await client.dio.get<Map<String, dynamic>>('/me/contact-phone/')).data!,
  );
  Future<void> requestCode(String phone) async {
    await client.dio.post<void>(
      '/me/contact-phone/request/',
      data: {'phone': phone},
    );
  }

  Future<void> confirmCode(String code, bool discoverable) async {
    await client.dio.post<void>(
      '/me/contact-phone/confirm/',
      data: {'code': code, 'discoverable': discoverable},
    );
  }

  Future<void> setDiscoverable(bool enabled) async {
    await client.dio.patch<void>(
      '/me/contact-phone/',
      data: {'discoverable': enabled},
    );
  }

  Future<void> removePhone() async {
    await client.dio.delete<void>('/me/contact-phone/');
  }

  Future<List<String>> deviceNumbers() async {
    if (!supportsDeviceContacts) {
      throw UnsupportedError(
        'Use the Android or iPhone app to read phone contacts.',
      );
    }
    if (!await FlutterContacts.requestPermission(readonly: true)) {
      throw ContactPermissionDenied();
    }
    final contacts = await FlutterContacts.getContacts(withProperties: true);
    // Contact names, emails, photos, and addresses never leave the device.
    return contacts
        .expand((c) => c.phones.map((p) => p.number))
        .where((p) => p.trim().isNotEmpty)
        .toSet()
        .take(500)
        .toList();
  }

  Future<List<ContactFriend>> match(List<String> phones) async {
    if (phones.isEmpty) return [];
    final data = (await client.dio.post<Map<String, dynamic>>(
      '/me/contacts/match/',
      data: {'phones': phones},
    )).data!;
    return (data['matches'] as List<dynamic>)
        .map((entry) => ContactFriend.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> invite(
    String storyId,
    String chapterId,
    ContactFriend friend,
  ) async {
    await client.dio.post<void>(
      '/stories/$storyId/chapters/$chapterId/invitations/',
      data: {'contact_token': friend.token},
    );
  }
}

String contactError(Object error) {
  if (error is ContactPermissionDenied) {
    return 'Contact access was denied. You can enter a friend’s phone number instead, or enable access in your phone settings.';
  }
  if (error is DioException) {
    if (error.response?.statusCode == 401) {
      return 'Your session expired. Sign in again to use contact discovery.';
    }
    if (error.response?.statusCode == 404) {
      return 'Contact discovery is temporarily unavailable. Please try again later.';
    }
    if (error.response?.statusCode == 429) {
      return 'Too many requests. Please wait before trying again.';
    }
    final data = error.response?.data;
    if (data is Map && data['fields'] is Map) {
      for (final entry in (data['fields'] as Map).entries) {
        final value = entry.value;
        if (value is List && value.isNotEmpty && value.first is String) {
          return '${entry.key}: ${value.first}';
        }
        if (value is String) return '${entry.key}: $value';
      }
    }
    if ((error.response?.statusCode ?? 0) >= 500 &&
        error.response?.statusCode != 503) {
      return 'The contact service is unavailable. Please try again later.';
    }
    if (data is Map && data['detail'] is String) {
      return data['detail'] as String;
    }
    if (error.response == null) {
      return 'Could not connect. Check your connection and try again.';
    }
    return 'The request could not be completed. Check the phone number or code and try again.';
  }
  return 'Something went wrong. Please try again.';
}
