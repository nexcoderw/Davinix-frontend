import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../community/presentation/community_providers.dart';

final homeWritersProvider = FutureProvider((ref) {
  return ref.watch(creatorsProvider('').future);
});
