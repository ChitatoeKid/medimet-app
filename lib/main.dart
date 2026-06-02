// main.dart — Gerbang masuk utama aplikasi Medimet bray!

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'screens/splash_screen.dart';

// Fungsi main, tempat semuanya dimulai. Jangan lupa pake async gara-gara ada init Firebase.
void main() async {
  // Biar Flutter siap nge-run widget-widget-nya, panggil ini dulu cuy.
  WidgetsFlutterBinding.ensureInitialized();
  
  // Konekin ke Firebase, biar database & login kita jalan lancar jaya.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Nyalain aplikasi utama kita, MedimetApp!
  runApp(const MedimetApp());
}

// Widget utama yang ngebuntel seluruh aplikasi.
class MedimetApp extends StatelessWidget {
  const MedimetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medimet',
      // Matiin banner debug merah di pojok kanan atas biar cakep dan bersih.
      debugShowCheckedModeBanner: false,
      // Pake tema custom kita yang udah didefisiin di app_theme.dart.
      theme: AppTheme.light,
      // Arahin halaman pertama langsung ke SplashScreen, biar dapet animasi loading mantap.
      home: const SplashScreen(),
    );
  }
}
