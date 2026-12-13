import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../core/config/app_config.dart';
import '../models/mitigation_video.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class MitigationVideoPlayer extends StatefulWidget {
  const MitigationVideoPlayer({super.key, required this.video});
  final MitigationVideo video;

  @override
  State<MitigationVideoPlayer> createState() => _MitigationVideoPlayerState();
}

class _MitigationVideoPlayerState extends State<MitigationVideoPlayer>
    with WidgetsBindingObserver {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.id,
      autoPlay: false,
      params: YoutubePlayerParams(
        origin: AppConfig.webBackendUrl,
        showFullscreenButton: true,
        interfaceLanguage: 'id',
        captionLanguage: 'id',
        videoStateUpdateInterval: 1000,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_controller.pauseVideo());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      YoutubePlayer(
        controller: _controller,
        aspectRatio: 16 / 9,
        autoFullScreen: false,
        enableFullScreenOnVerticalDrag: false,
      ),
      YoutubeValueBuilder(
        controller: _controller,
        buildWhen: (previous, current) => previous.error != current.error,
        builder: (context, value) => value.error == YoutubeError.none
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Video tidak dapat diputar di sini. Coba lagi atau buka di YouTube.',
                  style: AppTextStyles.caption.copyWith(color: AppColors.awas),
                ),
              ),
      ),
    ],
  );
}
