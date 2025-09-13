import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../models/video_item.dart';
import '../providers/video_provider.dart';
import '../utils/video_controller_manager.dart';


class VideoPlayerItem extends ConsumerStatefulWidget {
final VideoItem item;
final VideoControllerManager controllerManager;
const VideoPlayerItem({required this.item, required this.controllerManager, super.key});


@override
ConsumerState<VideoPlayerItem> createState() => _VideoPlayerItemState();
}


class _VideoPlayerItemState extends ConsumerState<VideoPlayerItem> {
VideoPlayerController? get _controller => widget.controllerManager.controllerFor(widget.item.id);


@override
Widget build(BuildContext context) {
final provider = ref.read(videoListProvider.notifier);


return Stack(
fit: StackFit.expand,
children: [
if (_controller != null && _controller!.value.isInitialized)
FittedBox(
fit: BoxFit.cover,
child: SizedBox(
width: _controller!.value.size.width,
height: _controller!.value.size.height,
child: VideoPlayer(_controller!),
),
)
else
const Center(child: CircularProgressIndicator()),


Positioned(
right: 10,
top: 80,
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
IconButton(
icon: Icon(widget.item.isLiked ? Icons.favorite : Icons.favorite_border, size: 36),
onPressed: () {
provider.toggleLike(widget.item.id);
},
),
const SizedBox(height: 20),
Column(
children: [
const Icon(Icons.remove_red_eye),
Text(widget.item.views.toString()),
],
),
],
),
),
],
);
}
}