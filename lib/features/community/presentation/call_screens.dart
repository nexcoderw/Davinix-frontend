import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/feedback/primary_toast.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';

class IncomingCallMonitor extends ConsumerStatefulWidget {
  const IncomingCallMonitor({super.key});

  @override
  ConsumerState<IncomingCallMonitor> createState() =>
      _IncomingCallMonitorState();
}

class _IncomingCallMonitorState extends ConsumerState<IncomingCallMonitor> {
  Timer? timer;
  DirectCall? incoming;
  bool responding = false;
  bool enabled = false;

  @override
  void initState() {
    super.initState();
    check();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => check());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> check() async {
    if (!enabled || responding) return;
    try {
      final value = await ref.read(communityRepositoryProvider).incomingCall();
      if (mounted && value?.id != incoming?.id) {
        setState(() => incoming = value);
      }
    } catch (_) {
      // Signed-out and temporarily offline states stay silent.
    }
  }

  Future<void> respond(String action) async {
    final call = incoming;
    if (call == null || responding) return;
    setState(() => responding = true);
    try {
      final updated = await ref
          .read(communityRepositoryProvider)
          .callAction(call.id, action);
      if (!mounted) return;
      setState(() => incoming = null);
      if (action == 'accept') context.push('/calls/${updated.id}');
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: 'The call could not be updated.',
          variant: AppToastVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => responding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    enabled =
        ref.watch(authControllerProvider).status == AuthStatus.authenticated;
    if (!enabled) return const SizedBox.shrink();
    final call = incoming;
    if (call == null) return const SizedBox.shrink();
    final name = call.otherMember.displayName.isEmpty
        ? call.otherMember.username
        : call.otherMember.displayName;
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.cinematicScrim,
        child: SafeArea(
          child: Center(
            child: Container(
              width: 360,
              margin: const EdgeInsets.all(AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(AppRadii.xl),
                boxShadow: const [
                  BoxShadow(color: AppColors.primaryGlow, blurRadius: 36),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'INCOMING ${call.mode.toUpperCase()} CALL',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.lavender,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CallAvatar(author: call.otherMember, radius: 52),
                  const SizedBox(height: AppSpacing.md),
                  Text(name, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  const Text('wants to talk with you'),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: responding
                              ? null
                              : () => respond('reject'),
                          icon: const AppIcon(AppIcons.callEnd),
                          label: const Text('Decline'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: responding
                              ? null
                              : () => respond('accept'),
                          icon: AppIcon(
                            call.mode == 'video'
                                ? AppIcons.videocam
                                : AppIcons.call,
                          ),
                          label: const Text('Accept'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({required this.callId, super.key});
  final String callId;

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  final localRenderer = RTCVideoRenderer();
  final remoteRenderer = RTCVideoRenderer();
  final handledSignals = <String>{};
  final queuedCandidates = <RTCIceCandidate>[];
  RTCPeerConnection? peer;
  MediaStream? localStream;
  DirectCall? call;
  Timer? signalTimer;
  Timer? statusTimer;
  String status = 'Preparing your call…';
  bool muted = false;
  bool cameraOff = false;
  bool started = false;

  @override
  void initState() {
    super.initState();
    initialize();
  }

  Future<void> initialize() async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    try {
      final value = await ref
          .read(communityRepositoryProvider)
          .call(widget.callId);
      if (!mounted) return;
      setState(() {
        call = value;
        status = value.status == 'ringing' ? 'Calling…' : 'Connecting…';
      });
      await startMedia(value);
      signalTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => receiveSignals(),
      );
      statusTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => refreshStatus(),
      );
      await receiveSignals();
    } catch (_) {
      if (mounted) setState(() => status = 'This call is unavailable.');
    }
  }

  Future<void> startMedia(DirectCall value) async {
    if (started) return;
    started = true;
    try {
      final stream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': value.mode == 'video' ? {'facingMode': 'user'} : false,
      });
      localStream = stream;
      localRenderer.srcObject = stream;
      peer = await createPeerConnection({'iceServers': value.iceServers});
      for (final track in stream.getTracks()) {
        await peer!.addTrack(track, stream);
      }
      peer!.onTrack = (event) {
        if (event.streams.isNotEmpty) {
          remoteRenderer.srcObject = event.streams.first;
          if (mounted) setState(() => status = 'Connected');
        }
      };
      peer!.onIceCandidate = (candidate) {
        if (candidate.candidate != null) {
          ref
              .read(communityRepositoryProvider)
              .sendCallSignal(widget.callId, 'ice', {
                'candidate': candidate.candidate,
                'sdpMid': candidate.sdpMid,
                'sdpMLineIndex': candidate.sdpMLineIndex,
              });
        }
      };
      peer!.onConnectionState = (state) {
        if (!mounted) return;
        if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
          setState(() => status = 'Connected');
        } else if (state ==
                RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
            state ==
                RTCPeerConnectionState.RTCPeerConnectionStateDisconnected) {
          setState(() => status = 'Connection lost');
        }
      };
      if (value.isCaller) {
        final offer = await peer!.createOffer();
        await peer!.setLocalDescription(offer);
        await ref.read(communityRepositoryProvider).sendCallSignal(
          widget.callId,
          'offer',
          {'type': offer.type, 'sdp': offer.sdp},
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => status = 'Allow camera and microphone access to join the call.',
        );
      }
    }
  }

  Future<void> receiveSignals() async {
    final connection = peer;
    final current = call;
    if (connection == null || current == null || current.isFinished) return;
    try {
      final signals = await ref
          .read(communityRepositoryProvider)
          .callSignals(widget.callId);
      for (final signal in signals) {
        if (!handledSignals.add(signal.id)) continue;
        if (signal.kind == 'offer' && !current.isCaller) {
          await connection.setRemoteDescription(
            RTCSessionDescription(
              signal.payload['sdp'] as String?,
              signal.payload['type'] as String?,
            ),
          );
          final answer = await connection.createAnswer();
          await connection.setLocalDescription(answer);
          await ref.read(communityRepositoryProvider).sendCallSignal(
            widget.callId,
            'answer',
            {'type': answer.type, 'sdp': answer.sdp},
          );
          await flushCandidates();
        } else if (signal.kind == 'answer' && current.isCaller) {
          await connection.setRemoteDescription(
            RTCSessionDescription(
              signal.payload['sdp'] as String?,
              signal.payload['type'] as String?,
            ),
          );
          await flushCandidates();
        } else if (signal.kind == 'ice') {
          final candidate = RTCIceCandidate(
            signal.payload['candidate'] as String?,
            signal.payload['sdpMid'] as String?,
            signal.payload['sdpMLineIndex'] as int?,
          );
          if (await connection.getRemoteDescription() == null) {
            queuedCandidates.add(candidate);
          } else {
            await connection.addCandidate(candidate);
          }
        }
      }
    } catch (_) {
      // Polling retries transient signaling errors.
    }
  }

  Future<void> flushCandidates() async {
    final connection = peer;
    if (connection == null) return;
    for (final candidate in queuedCandidates) {
      await connection.addCandidate(candidate);
    }
    queuedCandidates.clear();
  }

  Future<void> refreshStatus() async {
    try {
      final value = await ref
          .read(communityRepositoryProvider)
          .call(widget.callId);
      if (!mounted) return;
      setState(() {
        call = value;
        if (value.status == 'rejected') status = 'The call was declined.';
        if (value.status == 'missed') status = 'The call was missed.';
        if (value.status == 'ended') status = 'The call has ended.';
      });
      if (value.isFinished) await stopMedia();
    } catch (_) {}
  }

  void toggleMute() {
    muted = !muted;
    for (final track in localStream?.getAudioTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = !muted;
    }
    setState(() {});
  }

  void toggleCamera() {
    cameraOff = !cameraOff;
    for (final track in localStream?.getVideoTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = !cameraOff;
    }
    setState(() {});
  }

  Future<void> endCall() async {
    try {
      final value = await ref
          .read(communityRepositoryProvider)
          .callAction(widget.callId, 'end');
      if (mounted) setState(() => call = value);
    } finally {
      await stopMedia();
      if (mounted) setState(() => status = 'The call has ended.');
    }
  }

  Future<void> stopMedia() async {
    signalTimer?.cancel();
    for (final track in localStream?.getTracks() ?? <MediaStreamTrack>[]) {
      track.stop();
    }
    await peer?.close();
  }

  @override
  void dispose() {
    signalTimer?.cancel();
    statusTimer?.cancel();
    for (final track in localStream?.getTracks() ?? <MediaStreamTrack>[]) {
      track.stop();
    }
    peer?.close();
    localRenderer.dispose();
    remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = call;
    final video = current?.mode == 'video';
    final finished = current?.isFinished ?? false;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(current?.otherMember.displayName ?? 'DANIVIX call'),
            Text(status, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(AppSpacing.md),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.cinematicScrim,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: AppColors.surfaceElevated),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (video)
                      RTCVideoView(
                        remoteRenderer,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    else
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (current != null)
                              _CallAvatar(
                                author: current.otherMember,
                                radius: 76,
                              ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              status,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                    if (video)
                      Positioned(
                        right: AppSpacing.md,
                        bottom: AppSpacing.md,
                        width: 116,
                        height: 164,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          child: RTCVideoView(localRenderer, mirror: true),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (finished)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Return Home'),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _CallControl(
                      icon: muted ? AppIcons.micOff : AppIcons.mic,
                      label: muted ? 'Unmute' : 'Mute',
                      onPressed: toggleMute,
                    ),
                    if (video) ...[
                      const SizedBox(width: AppSpacing.sm),
                      _CallControl(
                        icon: cameraOff
                            ? AppIcons.videocamOff
                            : AppIcons.videocam,
                        label: cameraOff ? 'Camera on' : 'Camera off',
                        onPressed: toggleCamera,
                      ),
                    ],
                    const SizedBox(width: AppSpacing.sm),
                    _CallControl(
                      icon: AppIcons.callEnd,
                      label: 'End',
                      color: AppColors.error,
                      onPressed: endCall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CallControl extends StatelessWidget {
  const _CallControl({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.surfaceElevated,
  });
  final AppIconData icon;
  final String label;
  final FutureOr<void> Function() onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        child: Column(
          children: [
            AppIcon(icon),
            const SizedBox(height: AppSpacing.xxs),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class _CallAvatar extends StatelessWidget {
  const _CallAvatar({required this.author, required this.radius});
  final CommunityAuthor author;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: AppColors.primaryDark,
    backgroundImage: author.avatarUrl == null
        ? null
        : NetworkImage(author.avatarUrl!),
    child: author.avatarUrl == null
        ? Text(
            (author.displayName.isEmpty ? author.username : author.displayName)
                .characters
                .first
                .toUpperCase(),
            style: TextStyle(fontSize: radius * .7),
          )
        : null,
  );
}
