// onboarding_screen.dart — Halaman Onboarding keren buat ngenalin fitur Medimet ke user baru bray!

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Controller buat ngatur geser-geser halaman onboarding.
  final _pageCtrl = PageController();
  // Nyimpen state halaman keberapa yang lagi dibuka sekarang (mulai dari 0).
  int _currentPage = 0;

  // Fungsi buat geser ke halaman berikutnya pas tombol bulet dipencet.
  void _next() {
    if (_currentPage < 2) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      // Kalo udah di slide terakhir, langsung giring ke menu Login bray.
      _goToLogin();
    }
  }

  // Pindah halaman ke Login dengan efek transisi fade biar keliatan smooth abis.
  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    // Jangan lupa di-dispose biar HP user gak kebebanan memori.
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── ORNAMEN DEKORASI BACKGROUND (Biar mirip Figma cuy) ────────────────
          // Bintang abu-abu manis di kanan tengah.
          Positioned(
            top: MediaQuery.of(context).size.height * 0.22,
            right: -20,
            child: const Icon(
              Icons.star,
              size: 150,
              color: Color(0xFFF1F5F9),
            ),
          ),
          // Kapsul diagonal abu-abu muda di pojok kanan atas.
          Positioned(
            top: -60,
            right: -60,
            child: Transform.rotate(
              angle: -0.4,
              child: Container(
                width: 140,
                height: 320,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(70),
                ),
              ),
            ),
          ),
          // Kapsul diagonal abu-abu muda di pojok kiri bawah.
          Positioned(
            bottom: -80,
            left: -80,
            child: Transform.rotate(
              angle: -0.4,
              child: Container(
                width: 160,
                height: 300,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(80),
                ),
              ),
            ),
          ),

          // ── PAGEVIEW UTAMA (Geser-geser Onboarding) ────────────────────────
          PageView(
            controller: _pageCtrl,
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: [
              _buildPage1(),
              _buildPage2(),
              _buildPage3(),
            ],
          ),

          // ── TOMBOL SKIP (Biar cepet gak pake ribet) ──────────────────────────
          // Hanya nongol di slide 1 dan slide 2, kalo udah di slide 3 ya tinggal klik tombol masuk.
          if (_currentPage < 2)
            Positioned(
              top: 48,
              right: 16,
              child: TextButton(
                onPressed: _goToLogin,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          // ── DOTS INDIKATOR (Di pojok kiri bawah) ─────────────────────────
          Positioned(
            bottom: 48,
            left: 24,
            child: Row(
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  // Kalo aktif dibikin lebar (efek kapsul), kalo pasif bulet biasa.
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? AppColors.primary
                        : const Color(0xFFDDECEF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),

          // ── TOMBOL NEXT BULET (Di pojok kanan bawah) ───────────────────────
          Positioned(
            bottom: 24,
            right: 24,
            child: GestureDetector(
              onTap: _next,
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x221D7885),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SLIDE 1: Pesen Antrean Tanpa Ngantri ─────────────────────────────────
  Widget _buildPage1() {
    return Stack(
      children: [
        Positioned(
          top: 80,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Book an\nAppointment,\nSkip the\nQueue',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Book your appointment in a few taps and wait at home, not in line.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        // Gambar Dokter 1: Diambil dari aset PNG hasil ekstraksi SVG berkualitas tajam bro!
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.58,
          child: Image.asset(
            'assets/images/onboarding_doc1.png',
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ],
    );
  }

  // ── SLIDE 2: Cari Dokter Spesialis Terdekat ──────────────────────────────
  Widget _buildPage2() {
    const double pi = 3.1415926535;
    const double rot = -pi / 5; // Kemiringan kapsul spesialis biar keliatan estetik

    return Stack(
      children: [
        Positioned(
          top: 80,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                    height: 1.15,
                    letterSpacing: -0.5,
                    fontFamily: 'Roboto',
                  ),
                  children: [
                    TextSpan(text: 'The Right\n'),
                    TextSpan(
                      text: 'Doctor',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    TextSpan(text: ', Just\nfor '),
                    TextSpan(
                      text: 'You',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Choose from hundreds of verified specialist doctors from general practitioners to cardiologists, pediatricians, and dermatologists. All ready to help you.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        // Aliran kartu diagonal specialty: dibikin miring biar eye-catching.
        Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.44,
          child: ClipRect(
            child: Stack(
              children: [
                // Baris Diagonal 1 (Utama)
                _buildCategoryCard('General Physician', Icons.local_hospital, const Color(0xFFFDE8E8), bottom: 30, left: 10, rotation: rot),
                _buildCategoryCard('Dentist', Icons.medical_services, const Color(0xFFDDF5EA), bottom: 100, left: 90, rotation: rot),
                _buildCategoryCard('Cardiology', Icons.favorite, const Color(0xFFDDECEF), bottom: 170, left: 170, rotation: rot),
                _buildCategoryCard('Pediatric', Icons.child_care, const Color(0xFFE8F5E9), bottom: 240, left: 250, rotation: rot),

                // Baris Diagonal 2 (Paralel di bawahnya)
                _buildCategoryCard('Pediatric', Icons.child_care, const Color(0xFFE8F5E9), bottom: -40, left: 90, rotation: rot),
                _buildCategoryCard('Oncology', Icons.biotech, const Color(0xFFEDE7F6), bottom: 30, left: 170, rotation: rot),
                _buildCategoryCard('Eye Care', Icons.remove_red_eye, const Color(0xFFE0F7FA), bottom: 100, left: 250, rotation: rot),
                _buildCategoryCard('Neurology', Icons.psychology, const Color(0xFFF3E5F5), bottom: 170, left: 330, rotation: rot),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper widget buat bikin kartu spesialis diagonal.
  Widget _buildCategoryCard(String label, IconData icon, Color bg,
      {double? top, double? bottom, double? left, double? right, required double rotation}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: rotation,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── SLIDE 3: Rekam Medis Selalu di Genggaman ─────────────────────────────
  Widget _buildPage3() {
    return Stack(
      children: [
        Positioned(
          top: 80,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Health\nRecords,\nAlways Within\nReach',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Access your digital prescriptions, medical history, and lab reports securely at any time.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        // Gambar Dokter 2: Diambil dari aset PNG hasil ekstraksi SVG kece badai di pojok bawah.
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.58,
          child: Image.asset(
            'assets/images/onboarding_doc2.png',
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ],
    );
  }
}
