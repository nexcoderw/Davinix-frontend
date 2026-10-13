import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/presentation/providers/auth_providers.dart';
import '../data/admin_repository.dart';

final adminRepositoryProvider = Provider(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);
final adminOverviewProvider = FutureProvider.family<Map<String, dynamic>, int>(
  (ref, days) => ref.watch(adminRepositoryProvider).overview(days: days),
);
final adminModerationProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).moderation(),
);
final adminAuditProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).auditLogs(),
);
final adminHealthProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).health(),
);
