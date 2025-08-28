import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart';

class VideoTab extends StatefulWidget {
  final String topic;
  const VideoTab({super.key, required this.topic});

  @override
  State<VideoTab> createState() => _VideoTabState();
}

class _VideoTabState extends State<VideoTab> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  String getVideoPath(String topic) {
    switch (topic.toLowerCase()) {
      case 'variables':
        return 'assets/variable.mp4';
      case 'if-else':
        return 'assets/if-else.mp4';
      case 'loops':
        return 'assets/loops.mp4';
      case 'arrays':
        return 'assets/arrays.mp4';
      default:
        return 'assets/default.mp4';
    }
  }

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // Initialize video player ONLY on web
      _initializeVideoPlayer();
    }
  }

  Future<void> _initializeVideoPlayer() async {
    try {
      _controller = VideoPlayerController.asset(getVideoPath(widget.topic))
        ..initialize().then((_) {
          if (mounted) {
            setState(() {
              _isInitialized = true;
            });
            _controller.play();
          }
        });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load video: $e')));
      }
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      _controller.dispose(); // Dispose only if web
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      // Show a message on mobile (or return an empty container)
      return const Center(
        child: Text(
          'Videos are only available on web',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    // Show video on web
    return Center(
      child: _isInitialized
          ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
          : const CircularProgressIndicator(),
    );
  }
}
