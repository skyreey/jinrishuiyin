import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/video_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/template_manager_screen.dart';
import 'screens/pro_mode_screen.dart';
import 'screens/photo_editor_screen.dart';
import 'screens/mood_screen.dart';
import 'screens/period_screen.dart';
import 'screens/checkin_screen.dart';
import 'screens/collage_screen.dart';
import 'screens/voice_photo_screen.dart';
import 'screens/ar_camera_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const WatermarkCameraApp());
}

class WatermarkCameraApp extends StatelessWidget {
  const WatermarkCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Watermark Camera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      home: const CameraScreen(),
      routes: {
        '/settings': (context) => const SettingsScreen(),
        '/gallery': (context) => const GalleryScreen(),
        '/templates': (context) => const TemplateManagerScreen(),
        '/video': (context) => const VideoScreen(),
        '/pro': (context) => const ProModeScreen(),
        '/editor': (context) => PhotoEditorScreen(imageFile: ModalRoute.of(context)!.settings.arguments as File),
        '/mood': (context) => const MoodScreen(),
        '/period': (context) => const PeriodScreen(),
        '/checkin': (context) => const CheckinScreen(),
        '/collage': (context) => const CollageScreen(),
        '/voice-photo': (context) => const VoicePhotoScreen(),
        '/ar-camera': (context) => const ArCameraScreen(),
      },
    );
  }
}
