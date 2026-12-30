import 'package:web/web.dart';

void toggleFullscreen() {
  if (document.fullscreenElement == null) {
    document.documentElement?.requestFullscreen();
  } else {
    document.exitFullscreen();
  }
}
