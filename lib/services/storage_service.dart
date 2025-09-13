import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:reels_gallery/models/video_item.dart';

class StorageService {
  static late Box _likesBox;
  static late Box _viewsBox;
  static late Box _customBox; // stores custom videos (list of json strings)
  static late Box _queueBox;  // queued offline actions

  static Future<void> init() async {
    _likesBox = await Hive.openBox('likes');
    _viewsBox = await Hive.openBox('views');
    _customBox = await Hive.openBox('custom_videos');
    _queueBox = await Hive.openBox('offline_queue');

    // Process queued actions whenever connectivity returns
    Connectivity().onConnectivityChanged.listen((status) {
      if (status != ConnectivityResult.none) {
        _processQueue();
      }
    });

    // Try once at startup
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      _processQueue();
    }
  }

  // ===== Likes =====
  static Future<int?> getLikes(String id) async {
    return _likesBox.get(id) as int?;
  }

  static Future<bool?> getIsLiked(String id) async {
    return _likesBox.get('${id}_isLiked') as bool?;
  }

  static Future<void> saveLike(String id, bool isLiked, int likesCount) async {
    final online = await _isOnline();
    if (online) {
      await _likesBox.put(id, likesCount);
      await _likesBox.put('${id}_isLiked', isLiked);
    } else {
      final q = {'type': 'like', 'id': id, 'isLiked': isLiked, 'likes': likesCount};
      await _queueBox.add(jsonEncode(q));
      // Update local storage immediately so UI reflects change
      await _likesBox.put(id, likesCount);
      await _likesBox.put('${id}_isLiked', isLiked);
    }
  }

  // ===== Views =====
  static Future<int?> getViews(String id) async {
    return _viewsBox.get(id) as int?;
  }

  static Future<void> saveView(String id, int views) async {
    final online = await _isOnline();
    if (online) {
      await _viewsBox.put(id, views);
    } else {
      final q = {'type': 'view', 'id': id, 'views': views};
      await _queueBox.add(jsonEncode(q));
      await _viewsBox.put(id, views);
    }
  }

  // ===== Custom videos =====
  static Future<void> saveCustomVideo(VideoItem item) async {
    final list = getRawCustomList();
    list.add(jsonEncode(_serializeVideo(item)));
    await _customBox.put('list', list);
  }

  static List<String> getRawCustomList() {
    final raw = _customBox.get('list');
    if (raw is List) return List<String>.from(raw);
    return <String>[];
  }

  static Future<List<VideoItem>> getCustomVideos() async {
    final raw = getRawCustomList();
    final out = <VideoItem>[];
    for (var s in raw) {
      try {
        final jsonm = jsonDecode(s);
        out.add(VideoItem(
          id: jsonm['id'],
          path: jsonm['path'],
          isAsset: jsonm['isAsset'] ?? false,
          likes: jsonm['likes'] ?? 0,
          views: jsonm['views'] ?? 0,
        ));
      } catch (_) {
        // skip malformed entries
      }
    }
    return out;
  }

  static Map<String, dynamic> _serializeVideo(VideoItem item) => {
        'id': item.id,
        'path': item.path,
        'isAsset': item.isAsset,
        'likes': item.likes,
        'views': item.views,
      };

  // ===== Queue processor =====
  static Future<void> _processQueue() async {
    final items = _queueBox.values.toList().map((e) => e.toString()).toList();
    if (items.isEmpty) return;
    for (var encoded in items) {
      try {
        final obj = jsonDecode(encoded);
        if (obj['type'] == 'like') {
          await _likesBox.put(obj['id'], obj['likes']);
          await _likesBox.put('${obj['id']}_isLiked', obj['isLiked']);
        } else if (obj['type'] == 'view') {
          await _viewsBox.put(obj['id'], obj['views']);
        }
      } catch (e) {
        // ignore malformed entry
      }
    }
    await _queueBox.clear();
  }

  // ===== Online check =====
  static Future<bool> _isOnline() async {
    final status = await Connectivity().checkConnectivity();
    return status != ConnectivityResult.none;
  }
}
