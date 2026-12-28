import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'data.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen(this.titleId, {this.episodeId, super.key});
  final String titleId;
  final String? episodeId;
  @override
  State<PlayerScreen> createState() => _PlayerState();
}

class _PlayerState extends State<PlayerScreen> {
  VideoPlayerController? video;
  Timer? timer;
  String? error;
  bool phone = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight
    ]);
    start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    phone = MediaQuery.sizeOf(context).shortestSide < 600;
  }

  Future<void> start() async {
    try {
      final url = await videoUrl(
          titleId: widget.episodeId == null ? widget.titleId : null,
          episodeId: widget.episodeId);
      final v = VideoPlayerController.networkUrl(Uri.parse(url));
      await v.initialize();
      if (!mounted) return v.dispose();
      setState(() => video = v);
      await v.play();
      timer = Timer.periodic(const Duration(seconds: 15), (_) => save());
    } catch (_) {
      if (mounted) setState(() => error = 'This video could not be played');
    }
  }

  void save() {
    final v = video;
    if (v == null) return;
    saveProgress(widget.titleId, widget.episodeId, v.value.position.inSeconds,
            v.value.duration.inSeconds)
        .catchError((_) {});
  }

  @override
  void dispose() {
    save();
    timer?.cancel();
    video?.dispose();
    SystemChrome.setPreferredOrientations(
        phone ? [DeviceOrientation.portraitUp] : []);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = video;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: v == null
            ? (error != null ? Text(error!) : const CircularProgressIndicator())
            : Column(children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                        aspectRatio: v.value.aspectRatio,
                        child: VideoPlayer(v)),
                  ),
                ),
                VideoProgressIndicator(v, allowScrubbing: true),
                ValueListenableBuilder(
                  valueListenable: v,
                  builder: (_, value, __) => IconButton(
                    iconSize: 40,
                    icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                    onPressed: () => value.isPlaying ? v.pause() : v.play(),
                  ),
                ),
              ]),
      ),
    );
  }
}
