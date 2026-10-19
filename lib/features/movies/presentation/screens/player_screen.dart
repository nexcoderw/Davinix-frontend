import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/theme/app_theme.dart';
import '../providers/movie_providers.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({required this.movieId, super.key});
  final String movieId;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  VideoPlayerController? _controller;
  Object? _error;
  Timer? _progressTimer;

  bool get _premiumDenied {
    final error = _error;
    if (error is! DioException || error.response?.statusCode != 403) {
      return false;
    }
    final data = error.response?.data;
    return data is Map && data['detail'].toString().contains('premium');
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _progressTimer?.cancel();
    final previousController = _controller;
    setState(() {
      _controller = null;
      _error = null;
    });
    await previousController?.dispose();
    VideoPlayerController? candidate;
    try {
      final source = await ref
          .read(movieRepositoryProvider)
          .createPlayback(widget.movieId);
      final controller = VideoPlayerController.networkUrl(
        source.url,
        httpHeaders: source.headers,
      );
      candidate = controller;
      controller.addListener(_onPlaybackChanged);
      await controller.initialize();
      final progress = await ref
          .read(movieRepositoryProvider)
          .continueWatching();
      final saved = progress
          .where((item) => item.movie?.id == widget.movieId)
          .firstOrNull;
      if (saved != null) {
        await controller.seekTo(Duration(seconds: saved.positionSeconds));
      }
      await controller.play();
      if (!mounted) return controller.dispose();
      setState(() => _controller = controller);
      _progressTimer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => _saveProgress(),
      );
    } catch (error) {
      candidate?.removeListener(_onPlaybackChanged);
      await candidate?.dispose();
      if (mounted) setState(() => _error = error);
    }
  }

  void _onPlaybackChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    unawaited(_saveProgress());
    _controller?.removeListener(_onPlaybackChanged);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _saveProgress() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await ref
          .read(movieRepositoryProvider)
          .saveMovieProgress(
            widget.movieId,
            controller.value.position.inSeconds,
            controller.value.duration.inSeconds,
          );
      ref.invalidate(continueWatchingProvider);
    } catch (_) {
      // Playback must remain usable if a progress update cannot reach the API.
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Now Playing')),
      body: Center(
        child: _error != null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _premiumDenied
                          ? 'A valid Premium subscription is required for this title.'
                          : 'Playback is unavailable. The title may still be processing or media delivery is not configured.',
                      textAlign: TextAlign.center,
                    ),
                    if (_premiumDenied)
                      TextButton(
                        onPressed: () => context.go('/billing/plans'),
                        child: const Text('View subscription plans'),
                      ),
                    if (!_premiumDenied)
                      TextButton(
                        onPressed: _initialize,
                        child: const Text('Retry playback'),
                      ),
                  ],
                ),
              )
            : controller == null
            ? const CircularProgressIndicator()
            : AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    VideoPlayer(controller),
                    VideoProgressIndicator(controller, allowScrubbing: true),
                    if (controller.value.isBuffering)
                      const Center(child: CircularProgressIndicator()),
                    Center(
                      child: IconButton.filled(
                        iconSize: 36,
                        tooltip: controller.value.isPlaying ? 'Pause' : 'Play',
                        onPressed: () => setState(() {
                          controller.value.isPlaying
                              ? controller.pause()
                              : controller.play();
                        }),
                        icon: Icon(
                          controller.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
