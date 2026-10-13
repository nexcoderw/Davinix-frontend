import '../../../core/network/api_client.dart';

class BillingRepository {
  BillingRepository(this._client);
  final ApiClient _client;

  Future<List<Map<String, dynamic>>> plans() async {
    final response = await _client.dio.get<dynamic>('/billing/plans/');
    final data = response.data;
    final values = data is Map
        ? data['results'] as List<dynamic>? ?? []
        : data as List<dynamic>? ?? [];
    return values.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>?> subscription() async {
    final response = await _client.dio.get<Map<String, dynamic>?>(
      '/billing/subscription/',
    );
    return response.data;
  }

  Future<List<Map<String, dynamic>>> transactions() async {
    final response = await _client.dio.get<dynamic>('/billing/transactions/');
    final data = response.data;
    final values = data is Map
        ? data['results'] as List<dynamic>? ?? []
        : data as List<dynamic>? ?? [];
    return values.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> wallet() async =>
      (await _client.dio.get<Map<String, dynamic>>('/credits/wallet/')).data!;

  Future<List<Map<String, dynamic>>> packages() async {
    final response = await _client.dio.get<dynamic>('/credits/packages/');
    final data = response.data;
    final values = data is Map
        ? data['results'] as List<dynamic>? ?? []
        : data as List<dynamic>? ?? [];
    return values.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> checkout({
    required String purpose,
    required String productId,
  }) async => (await _client.dio.post<Map<String, dynamic>>(
    '/billing/checkout/',
    data: {
      'purpose': purpose,
      'product_id': productId,
      'provider': 'sandbox',
      'idempotency_key':
          '${purpose}_${productId}_${DateTime.now().microsecondsSinceEpoch}',
    },
  )).data!;

  Future<Map<String, dynamic>> earnings() async =>
      (await _client.dio.get<Map<String, dynamic>>(
        '/creators/me/earnings/',
      )).data!;

  Future<List<Map<String, dynamic>>> payouts() async {
    final response = await _client.dio.get<dynamic>('/creators/me/payouts/');
    final data = response.data;
    final values = data is Map
        ? data['results'] as List<dynamic>? ?? []
        : data as List<dynamic>? ?? [];
    return values.cast<Map<String, dynamic>>();
  }

  Future<void> requestPayout(String amount, String currency, String method) =>
      _client.dio.post<void>(
        '/creators/me/payouts/',
        data: {
          'amount': amount,
          'currency': currency,
          'payout_method_reference': method,
        },
      );
}
