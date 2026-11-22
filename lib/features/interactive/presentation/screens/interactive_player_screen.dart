import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../movies/presentation/widgets/cinematic_movie_widgets.dart';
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
    _controller?.removeListener(_onPlaybackChanged);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadVideo(StoryScene scene) async {
    final playbackUrl = scene.playbackUrl;
    if (_loadedSceneId == scene.id || playbackUrl == null) return;
    _loadedSceneId = scene.id;
    _decisionOpened = false;
    _playbackError = null;
    final previousController = _controller;
    _controller = null;
    previousController?.removeListener(_onPlaybackChanged);
    await previousController?.dispose();
    VideoPlayerController? candidate;
    try {
      final token = await ref.read(apiClientProvider).tokens.access();
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(AppConfig.apiBaseUrl).resolve(playbackUrl),
        httpHeaders: {if (token != null) 'Authorization': 'Bearer $token'},
      );
      candidate = controller;
      await controller.initialize();
      controller.addListener(_onPlaybackChanged);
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
      candidate?.removeListener(_onPlaybackChanged);
      await candidate?.dispose();
      if (mounted) setState(() => _playbackError = error);
    }
  }

  void _onPlaybackChanged() {
    if (mounted) setState(() {});
  }

  void _retryPlayback(StoryScene scene) {
    setState(() {
      _loadedSceneId = null;
      _playbackError = null;
    });
    _loadVideo(scene);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Interactive Player'),
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          tooltip: 'Close',
          onPressed: () => context.pop(),
          iconSize: 32,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    ),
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
                  aspectRatio: 1.15,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: _playbackError != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Scene playback failed.'),
                                TextButton(
                                  onPressed: () => _retryPlayback(scene),
                                  child: const Text('Retry playback'),
                                ),
                              ],
                            ),
                          )
                        : _controller == null
                        ? Center(
                            child: scene.previewMode
                                ? const MovieArtwork(
                                    fallbackAsset: 'assets/images/home5.png',
                                  )
                                : const CircularProgressIndicator(),
                          )
                        : _PlaybackSurface(controller: _controller!),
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
                  ...scene.decision!.choices.map(
                    (choice) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SecondaryButton(
                        label: choice.text,
                        onPressed: () => context.push(
                          '/interactive/sessions/${widget.sessionId}/decision',
                        ),
                      ),
                    ),
                  ),
                  if (scene.decision!.timeLimitSeconds != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Time to choose',
                            style: TextStyle(color: AppColors.lavender),
                          ),
                        ),
                        Text('${scene.decision!.timeLimitSeconds}s'),
                      ],
                    ),
                  ],
                ],
              ],
            );
          },
        ),
  );
}

class _PlaybackSurface extends StatelessWidget {
  const _PlaybackSurface({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      ),
      VideoProgressIndicator(controller, allowScrubbing: true),
      if (controller.value.isBuffering)
        const Center(child: CircularProgressIndicator()),
      Center(
        child: IconButton.filled(
          tooltip: controller.value.isPlaying ? 'Pause scene' : 'Play scene',
          iconSize: 36,
          onPressed: () {
            controller.value.isPlaying ? controller.pause() : controller.play();
          },
          icon: Icon(
            controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
        ),
      ),
    ],
  );
}
