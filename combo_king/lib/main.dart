import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/splash_screen.dart';
import 'services/music.dart';
import 'services/storage.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  if (!kIsWeb) {
    // Portrait only, light status bar icons over the dark blue background.
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF0E1238),
      systemNavigationBarIconBrightness: Brightness.light,
    ));
  }
  runApp(const ComboKingApp());
}

class ComboKingApp extends StatefulWidget {
  const ComboKingApp({super.key});

  @override
  State<ComboKingApp> createState() => _ComboKingAppState();
}

class _ComboKingAppState extends State<ComboKingApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Music stops when the app goes to the background and comes back with it.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    Music.setAppVisible(state == AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    return MaterialApp(
      title: 'Combo King',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1238),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2B3A8C), brightness: Brightness.dark),
        textTheme: GoogleFonts.getTextTheme('Nunito', base.textTheme).apply(bodyColor: Colors.white, displayColor: Colors.white),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: P.gold, selectionHandleColor: P.gold),
      ),
      home: const SplashScreen(),
    );
  }
}
