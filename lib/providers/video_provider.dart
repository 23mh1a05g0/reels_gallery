import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/video_item.dart';
import '../services/storage_service.dart';

final videoListProvider =
    StateNotifierProvider<VideoListNotifier, List<VideoItem>>((ref) {
  return VideoListNotifier();
});

class VideoListNotifier extends StateNotifier<List<VideoItem>> {
  VideoListNotifier() : super([]) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    // nine sample bundled asset videos
    final initial = [
      VideoItem(id: 'asset1', path: 'assets/videos/sample1.mp4', isAsset: true),
      VideoItem(id: 'asset2', path: 'assets/videos/sample2.mp4', isAsset: true),
      VideoItem(id: 'asset3', path: 'assets/videos/sample3.mp4', isAsset: true),
      VideoItem(id: 'asset4', path: 'assets/videos/sample4.mp4', isAsset: true),
      VideoItem(id: 'asset5', path: 'assets/videos/sample5.mp4', isAsset: true),
      VideoItem(id: 'asset6', path: 'assets/videos/sample6.mp4', isAsset: true),
      VideoItem(id: 'asset7', path: 'assets/videos/sample7.mp4', isAsset: true),
      VideoItem(id: 'asset8', path: 'assets/videos/sample8.mp4', isAsset: true),
      VideoItem(id: 'asset9', path: 'assets/videos/sample9.mp4', isAsset: true),
    ];

    // hydrate likes/views/isLiked from storage if present
    for (var v in initial) {
      final savedLikes = await StorageService.getLikes(v.id);
      final savedViews = await StorageService.getViews(v.id);
      final savedLiked = await StorageService.getIsLiked(v.id);

      if (savedLikes != null) v.likes = savedLikes;
      if (savedViews != null) v.views = savedViews;
      if (savedLiked != null) v.isLiked = savedLiked;
    }

    final savedCustom = await StorageService.getCustomVideos();

    // mix asset videos + saved custom videos
    state = [...initial, ...savedCustom]..shuffle();
  }

  Future<void> addVideo(String path) async {
    final id = const Uuid().v4();
    final item = VideoItem(id: id, path: path, isAsset: false);

    // update state
    state = [item, ...state]..shuffle();

    // persist
    await StorageService.saveCustomVideo(item);
  }

  Future<void> toggleLike(String id) async {
    final updated = [...state];
    for (var v in updated) {
      if (v.id == id) {
        v.isLiked = !v.isLiked;
        v.likes = v.isLiked
            ? v.likes + 1
            : (v.likes > 0 ? v.likes - 1 : 0);

        // persist (with offline queue handled in StorageService)
        await StorageService.saveLike(id, v.isLiked, v.likes);
      }
    }
    state = updated;
  }

  Future<void> recordView(String id) async {
    final updated = [...state];
    for (var v in updated) {
      if (v.id == id) {
        v.views = v.views + 1;
        await StorageService.saveView(id, v.views);
      }
    }
    state = updated;
  }
}
