import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/utils/url_helper.dart';

/// Plays a network video inside shared content blocks.
///
/// The widget owns and disposes its video controller.
class ContentVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const ContentVideoPlayer({super.key, required this.videoUrl});

  @override
  State<ContentVideoPlayer> createState() => _ContentVideoPlayerState();
}

class _ContentVideoPlayerState extends State<ContentVideoPlayer> {
  VideoPlayerController? _controller;
  String? _errorMessage;
  bool _isInitializing = true;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    final resolvedUrl = UrlHelper.resolve(widget.videoUrl.trim());
    final uri = Uri.tryParse(resolvedUrl);

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      if (!mounted) return;

      setState(() {
        _isInitializing = false;
        _errorMessage = 'آدرس ویدئو معتبر نیست.';
      });
      return;
    }

    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    final previousController = _controller;
    _controller = null;

    if (previousController != null) {
      await previousController.dispose();
    }

    if (!mounted) return;

    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;

    try {
      await controller.initialize();

      if (!mounted || _controller != controller) return;

      await controller.setLooping(false);

      if (!mounted || _controller != controller) return;

      setState(() {
        _isInitializing = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted || _controller != controller) return;

      setState(() {
        _isInitializing = false;
        _errorMessage = 'بارگذاری ویدئو با مشکل مواجه شد.';
      });
    }
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      final position = controller.value.position;
      final duration = controller.value.duration;

      if (duration > Duration.zero && position >= duration) {
        await controller.seekTo(Duration.zero);
      }

      await controller.play();
    }
  }

  Future<void> _openFullscreen() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    setState(() {
      _isFullscreen = true;
    });

    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _VideoFullscreenPage(controller: controller),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFullscreen = false;
        });
      }
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: _isFullscreen
              ? const ColoredBox(color: Colors.black)
              : _buildPlayerContent(controller),
        ),
      ),
    );
  }

  Widget _buildPlayerContent(VideoPlayerController? controller) {
    if (_isInitializing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_errorMessage != null ||
        controller == null ||
        !controller.value.isInitialized) {
      return _buildErrorView();
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          ),
        ),
        ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            return Center(
              child: IconButton(
                onPressed: _togglePlayback,
                iconSize: 56,
                color: Colors.white,
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
                icon: Icon(
                  value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
            );
          },
        ),
        Positioned(
          left: 8,
          right: 8,
          bottom: 4,
          child: _buildControls(controller),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton(
            tooltip: 'تمام صفحه',
            onPressed: _openFullscreen,
            color: Colors.white,
            style: IconButton.styleFrom(backgroundColor: Colors.black54),
            icon: const Icon(Icons.fullscreen_rounded),
          ),
        ),
      ],
    );
  }

  Widget _buildControls(VideoPlayerController controller) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: Colors.red,
                  bufferedColor: Colors.white54,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
            Row(
              children: [
                Text(
                  _formatDuration(value.position),
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
                const Spacer(),
                Text(
                  _formatDuration(value.duration),
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: 36,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'امکان پخش ویدئو وجود ندارد.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _initializePlayer,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('تلاش مجدد'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fullscreen video page.
///
/// The controller is owned by ContentVideoPlayer and is not disposed here.
class _VideoFullscreenPage extends StatelessWidget {
  final VideoPlayerController controller;

  const _VideoFullscreenPage({required this.controller});

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _togglePlayback() async {
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      if (controller.value.position >= controller.value.duration) {
        await controller.seekTo(Duration.zero);
      }

      await controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('پخش ویدئو', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(controller),
                          IconButton(
                            onPressed: _togglePlayback,
                            iconSize: 72,
                            color: Colors.white,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                            ),
                            icon: Icon(
                              value.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: VideoProgressIndicator(
                          controller,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: Colors.red,
                            bufferedColor: Colors.white54,
                            backgroundColor: Colors.white24,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            _formatDuration(value.position),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const Spacer(),
                          Text(
                            _formatDuration(value.duration),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
