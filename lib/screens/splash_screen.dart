// splash_screen.dart — Animasi Splash Screen pas pertama masuk aplikasi, biar keliatan keren bray!

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/auth_service.dart';
import 'auth/onboarding_screen.dart';
import 'user/home_screen.dart';
import 'admin/admin_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Color?> _bgAnim;

  @override
  void initState() {
    super.initState();

    // Inisialisasi controller animasi biar jalan selama 2.5 detik.
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Fade animation buat nge-crossfade logo hitam (putih di figma) ke logo warna.
    // Mulai dari detik ke-1 (0.4) sampe ke -2.25 (0.9).
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.4, 0.9, curve: Curves.easeInOut),
      ),
    );

    // Animasi perubahan warna background dari Hitam pekat ke Putih bersih.
    _bgAnim = ColorTween(begin: Colors.black, end: Colors.white).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.4, 0.9, curve: Curves.easeInOut),
      ),
    );

    // Mulai jalanin animasinya
    _ctrl.forward();
    
    // Habis animasi selesai ini yg tentuin arah navigasi selanjutnya.
    _navigate();
  }

  // Fungsi buat ngecek status login user pas aplikasi dibuka.
  Future<void> _navigate() async {
    // Kasih delay total 3.5 detik biar user puas liatin animasi transisinya.
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!mounted) return;

    // Cek di background, apakah si user ini sebenernya udah login atau belum.
    final user = await AuthService().getCurrentUser();

    if (!mounted) return;

    if (user == null) {
      // Kalo user baru pertama kali masuk/belum login, giring ke halaman Onboarding.
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const OnboardingScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else if (user.isAdmin) {
      // Kalo ternyata dia admin, langsung lempar ke halaman admin dashboard.
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => AdminHomeScreen(admin: user),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      // Kalo dia user biasa, buka dashboard home screen.
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => HomeScreen(user: user),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    // Jangan lupa di-dispose controller-nya biar ram HP user aman gak bocor!
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Scaffold(
          // Set background color sesuai nilai animasi bray.
          backgroundColor: _bgAnim.value ?? Colors.black,
          body: Center(
            child: SizedBox(
              width: 178,
              height: 189,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Logo putih: tampil pas awal background-nya hitam.
                  // Perlahan bakal ngilang (fade out) seiring berjalannya animasi.
                  Opacity(
                    opacity: (1.0 - _fadeAnim.value).clamp(0.0, 1.0),
                    child: SvgPicture.asset(
                      'assets/logo/Logo-hitam.svg',
                      width: 178,
                      height: 189,
                    ),
                  ),
                  // Logo warna: nimbul pas background-nya udah berubah jadi putih.
                  // Perlahan bakal keliatan (fade in) sampai jelas bray.
                  Opacity(
                    opacity: _fadeAnim.value.clamp(0.0, 1.0),
                    child: SvgPicture.asset(
                      'assets/logo/logo-warna.svg',
                      width: 178,
                      height: 189,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
