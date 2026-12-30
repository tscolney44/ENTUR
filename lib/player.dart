import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'data.dart';
import 'fs_stub.dart' if (dart.library.js_interop) 'fs_web.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen(this.titleId, {this.episodeId, super.key});
  final String titleId;
  final String? episodeId;
  @override
  State<PlayerScreen> createState() => _PlayerState();
}

class _PlayerState extends State<PlayerScreen> {
  VideoPlayerController? video;
  Timer? saver, hider;
  String? error, quality;
  List<String> qualities = [];
  bool show = true, locked = false, phone = false, ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ready) return;
    ready = true;
    phone = MediaQuery.sizeOf(context).shortestSide < 600;
    if (phone) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight
      ]);
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    load(null);
    saver = Timer.periodic(const Duration(seconds: 15), (_) => save());
    poke();
  }

  Future<void> load(String? want) async {
    try {
      var at = video?.value.position ?? Duration.zero;
      final r = await db.functions.invoke('get-video-url', body: {
        if (widget.episodeId == null) 'title_id': widget.titleId,
        if (widget.episodeId != null) 'episode_id': widget.episodeId,
        if (want != null) 'quality': want,
      });
      if (video == null && db.auth.currentUser != null) {
        var q = db
            .from('watch_progress')
            .select('position_seconds, completed')
            .eq('user_id', db.auth.currentUser!.id)
            .eq('title_id', widget.titleId);
        q = widget.episodeId == null
            ? q.isFilter('episode_id', null)
            : q.eq('episode_id', widget.episodeId!);
        final p = await q.maybeSingle();
        if (p != null && p['completed'] != true) {
          at = Duration(seconds: p['position_seconds']);
        }
      }
      final v = VideoPlayerController.networkUrl(Uri.parse(r.data['url']));
      await v.initialize();
      await v.seekTo(at);
      if (!mounted) return v.dispose();
      final old = video;
      setState(() {
        video = v;
        quality = r.data['quality'];
        qualities = [for (final a in r.data['available']) a['quality']];
      });
      old?.dispose();
      await v.play();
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

  void poke() {
    hider?.cancel();
    if (mounted) setState(() => show = true);
    hider = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => show = false);
    });
  }

  void toggle() {
    final v = video;
    if (v != null) v.value.isPlaying ? v.pause() : v.play();
    poke();
  }

  void skip(int s) {
    final v = video;
    if (v != null) v.seekTo(v.value.position + Duration(seconds: s));
    poke();
  }

  @override
  void dispose() {
    save();
    saver?.cancel();
    hider?.cancel();
    video?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(
        phone ? [DeviceOrientation.portraitUp] : []);
    super.dispose();
  }

  String time(Duration d) => d.toString().split('.').first;

  Widget button(IconData icon, VoidCallback tap,
          {double size = 32, bool focus = false}) =>
      IconButton(
          autofocus: focus, iconSize: size, icon: Icon(icon), onPressed: tap);

  Widget controls(VideoPlayerController v) => ColoredBox(
        key: ObjectKey(v),
        color: Colors.black45,
        child: SafeArea(
          child: locked
              ? Align(
                  alignment: Alignment.centerRight,
                  child: button(
                      Icons.lock, () => setState(() => locked = false)))
              : ValueListenableBuilder(
                  valueListenable: v,
                  builder: (_, value, __) => Column(children: [
                    Row(children: [
                      const BackButton(),
                      const Spacer(),
                      PopupMenuButton<String>(
                        tooltip: 'Quality',
                        onSelected: load,
                        itemBuilder: (_) => [
                          for (final q in qualities)
                            PopupMenuItem(value: q, child: Text(q))
                        ],
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(quality ?? '')),
                      ),
                      if (!kIsWeb)
                        button(Icons.lock_open,
                            () => setState(() => locked = true))
                      else
                        button(Icons.fullscreen, toggleFullscreen),
                    ]),
                    const Spacer(),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          button(Icons.replay_10, () => skip(-10), size: 44),
                          button(
                              value.isPlaying ? Icons.pause : Icons.play_arrow,
                              toggle,
                              size: 64,
                              focus: true),
                          button(Icons.forward_10, () => skip(10), size: 44),
                        ]),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(children: [
                        Text(time(value.position)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: VideoProgressIndicator(v,
                                allowScrubbing: true,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14))),
                        const SizedBox(width: 10),
                        Text(time(value.duration)),
                        if (kIsWeb)
                          SizedBox(
                              width: 110,
                              child: Slider(
                                  value: value.volume, onChanged: v.setVolume)),
                      ]),
                    ),
                  ]),
                ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final v = video;
    return Scaffold(
      body: v == null
          ? Center(
              child: error != null
                  ? Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(error!),
                      const BackButton()
                    ])
                  : const CircularProgressIndicator())
          : CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.space): toggle,
                const SingleActivator(LogicalKeyboardKey.mediaPlayPause): toggle,
                const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                    skip(-10),
                const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                    skip(10),
              },
              child: Focus(
                autofocus: true,
                child: MouseRegion(
                  onHover: (_) => poke(),
                  child: GestureDetector(
                    onTap: poke,
                    onDoubleTapDown: (d) {
                      if (!locked) {
                        skip(d.localPosition.dx <
                                MediaQuery.sizeOf(context).width / 2
                            ? -10
                            : 10);
                      }
                    },
                    child: Stack(fit: StackFit.expand, children: [
                      Center(
                          child: AspectRatio(
                              aspectRatio: v.value.aspectRatio,
                              child: VideoPlayer(v))),
                      if (show) controls(v),
                    ]),
                  ),
                ),
              ),
            ),
    );
  }
}
