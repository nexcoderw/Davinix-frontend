import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../domain/entities/interactive_story.dart';
import '../providers/interactive_providers.dart';

class InteractivePlayerScreen extends ConsumerStatefulWidget {
  const InteractivePlayerScreen({required this.sessionId, super.key});
  final String sessionId;

  @override
  ConsumerState<InteractivePlayerScreen> createState() =>
      _InteractivePlayerScreenState();
}

class _InteractivePlayerScreenState
    extends ConsumerState<InteractivePlayerScreen> {
  VideoPlayerController? _controller;
  String? _loadedSceneId;
  Object? _playbackError;
  bool _decisionOpened = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadVideo(StoryScene scene) async {
    final playbackUrl = scene.playbackUrl;
    if (_loadedSceneId == scene.id || playbackUrl == null) return;
    _loadedSceneId = scene.id;
    _decisionOpened = false;
    await _controller?.dispose();
    try {
      final token = await ref.read(apiClientProvider).tokens.access();
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(AppConfig.apiBaseUrl).resolve(playbackUrl),
        httpHeaders: {if (token != null) 'Authorization': 'Bearer $token'},
      );
      await controller.initialize();
      controller.addListener(() {
        if (controller.value.isCompleted &&
            scene.decision != null &&
            !_decisionOpened &&
            mounted) {
          _decisionOpened = true;
          context.push('/interactive/sessions/${widget.sessionId}/decision');
        }
      });
      await controller.play();
      if (!mounted) return controller.dispose();
      setState(() => _controller = controller);
    } catch (error) {
      if (mounted) setState(() => _playbackError = error);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Interactive Story')),
    body: ref
        .watch(interactiveSessionProvider(widget.sessionId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(
            child: StatusPanel(message: 'Scene loading failed.', error: true),
          ),
          data: (session) {
            final scene = session.currentScene;
            if (session.status == 'completed') {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  context.go(
                    '/interactive/sessions/${widget.sessionId}/ending',
                  );
                }
              });
            }
            if (scene == null) {
              return const Center(child: Text('The story has not started.'));
            }
            if (scene.playbackUrl != null) {
              _loadVideo(scene);
            }
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: AppGradients.cinematic,
                    ),
                    child: _playbackError != null
                        ? const Center(
                            child: Text(
                              'Scene playback failed. Try reloading.',
                            ),
                          )
                        : _controller == null
                        ? Center(
                            child: scene.previewMode
                                ? const Icon(Icons.auto_stories, size: 64)
                                : const CircularProgressIndicator(),
                          )
                        : Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              VideoPlayer(_controller!),
                              VideoProgressIndicator(
                                _controller!,
                                allowScrubbing: true,
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  scene.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  scene.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (scene.previewMode) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const Text('Development text-preview scene'),
                ],
                if (scene.decision != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Make a Choice',
                    icon: Icons.alt_route,
                    onPressed: () => context.push(
                      '/interactive/sessions/${widget.sessionId}/decision',
                    ),
                  ),
                ],
              ],
            );
          },
        ),
  );
}
