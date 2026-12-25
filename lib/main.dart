import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'services/progress_service.dart';
import 'services/sound_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0B1128),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final progress = ProgressService();
  await progress.load();
  await SoundService.instance.init(
    soundEnabled: progress.soundEnabled,
    voiceEnabled: progress.voiceEnabled,
  );

  runApp(ToanVuTruApp(progress: progress));
}

class ToanVuTruApp extends StatelessWidget {
  const ToanVuTruApp({super.key, required this.progress});

  final ProgressService progress;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toán Vũ Trụ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1128),
      ),
      home: HomeScreen(progress: progress),
    );
  }
}
