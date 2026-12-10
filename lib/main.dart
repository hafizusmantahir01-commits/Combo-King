import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'services/storage.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  // Game sirf seedhi (portrait) chalegi. Web par is ka asar nahi hota.
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  runApp(const ComboKingApp());
}

class ComboKingApp extends StatelessWidget {
  const ComboKingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final brightness = settings.night ? Brightness.dark : Brightness.light;
        final base = ThemeData(brightness: brightness, useMaterial3: true);
        return MaterialApp(
          title: 'Combo King',
          debugShowCheckedModeBanner: false,
          theme: base.copyWith(
            scaffoldBackgroundColor: P.bg,
            colorScheme: ColorScheme.fromSeed(seedColor: P.accent, brightness: brightness),
            textTheme: GoogleFonts.getTextTheme('Baloo 2', base.textTheme).apply(bodyColor: P.ink, displayColor: P.ink),
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
