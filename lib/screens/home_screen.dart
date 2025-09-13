import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import 'package:reels_gallery/providers/video_provider.dart';
import 'package:reels_gallery/utils/video_controller_manager.dart';
import 'package:reels_gallery/widgets/video_player_item.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final pageController = PageController();
  final VideoControllerManager controllerManager = VideoControllerManager();
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 200), _prepareControllersForIndex);
  }

  @override
  void dispose() {
    controllerManager.disposeAll();
    pageController.dispose();
    super.dispose();
  }

  Future<void> _prepareControllersForIndex([int? index]) async {
    final list = ref.read(videoListProvider);
    final idx = index ?? currentIndex;
    if (list.isEmpty) return;
    await controllerManager.ensureAroundIndex(idx, list);
    controllerManager.play(list[idx].id);
    ref.read(videoListProvider.notifier).recordView(list[idx].id);
  }

  Future<void> _pickAndAddVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.single.path != null) {
      await ref.read(videoListProvider.notifier).addVideo(result.files.single.path!);
      await Future.delayed(const Duration(milliseconds: 200));
      _prepareControllersForIndex(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(videoListProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (list.isEmpty)
              const Center(child: CircularProgressIndicator())
            else
              PageView.builder(
                controller: pageController,
                scrollDirection: Axis.vertical,
                itemCount: list.length,
                onPageChanged: (idx) async {
                  currentIndex = idx;
                  await _prepareControllersForIndex(idx);
                },
                itemBuilder: (context, index) {
                  final item = list[index];
                  return VideoPlayerItem(
                    item: item,
                    controllerManager: controllerManager,
                  );
                },
              ),
            Positioned(
              right: 16,
              bottom: 24,
              child: FloatingActionButton(
                onPressed: _pickAndAddVideo,
                child: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
