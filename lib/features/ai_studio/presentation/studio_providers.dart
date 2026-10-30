import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/presentation/providers/auth_providers.dart';
import '../data/studio_repository.dart';
import '../domain/studio_models.dart';

final studioRepositoryProvider = Provider<StudioRepository>(
  (ref) => StudioRepository(ref.watch(apiClientProvider)),
);
final studioProjectsProvider = FutureProvider<List<StudioProject>>(
  (ref) => ref.watch(studioRepositoryProvider).projects(),
);
final studioScriptProvider = FutureProvider.family<StudioScript, String>(
  (ref, projectId) => ref.watch(studioRepositoryProvider).script(projectId),
);
 #olivine
