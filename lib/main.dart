import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:device_preview/device_preview.dart';

import 'package:reels_gallery/services/storage_service.dart';
import 'package:reels_gallery/screens/home_screen.dart';
import 'package:reels_gallery/models/video_item.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(VideoItemAdapter());
  await StorageService.init();

  runApp(
    ProviderScope(
      child: DevicePreview(
        enabled: true, // set false before release build
        builder: (context) => const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Reels App',
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}
