import 'dart:io';
import 'package:video_player/video_player.dart';
import '../models/video_item.dart';


class VideoControllerManager {
final Map<String, VideoPlayerController> _controllers = {};


VideoPlayerController? controllerFor(String id) => _controllers[id];


Future<void> _createController(VideoItem item) async {
if (_controllers.containsKey(item.id)) return;
late VideoPlayerController controller;
if (item.isAsset) {
controller = VideoPlayerController.asset(item.path);
} else {
controller = VideoPlayerController.file(File(item.path));
}
try {
await controller.initialize();
controller.setLooping(true);
_controllers[item.id] = controller;
} catch (_) {
controller.dispose();
}
}


Future<void> ensureAroundIndex(int index, List<VideoItem> list) async {
final keep = <String>{};
for (int i = index - 1; i <= index + 1; i++) {
if (i >= 0 && i < list.length) keep.add(list[i].id);
}
for (var id in keep) {
if (!_controllers.containsKey(id)) {
final item = list.firstWhere((e) => e.id == id);
await _createController(item);
}
}
final toDispose = _controllers.keys.where((k) => !keep.contains(k)).toList();
for (var k in toDispose) {
await _controllers[k]?.dispose();
_controllers.remove(k);
}
}


void play(String id) {
_controllers.forEach((key, c) {
if (key == id) {
if (c.value.isInitialized) c.play();
} else {
if (c.value.isPlaying) c.pause();
}
});
}


void pauseAll() {
_controllers.forEach((_, c) {
if (c.value.isPlaying) c.pause();
});
}


void disposeAll() {
_controllers.forEach((_, c) => c.dispose());
_controllers.clear();
}
}