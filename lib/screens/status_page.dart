// ─────────────────────────────────────────────
// Screen: StatusPage
//
// Flexible "not available" screen used for:
//   • Promo ended
//   • Category with no doctors (404)
//   • Coming soon pages
//
// Usage:
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => StatusPage.promoEnded(),
//   ));
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => StatusPage.notFound(),
//   ));
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => StatusPage.comingSoon('Eye Care'),
//   ));
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';

const _primary = Color(0xFF1D7885);
const _secondary = Color(0xFFDDECEF);

enum _StatusType { notFound, promoEnded, comingSoon, empty }

class StatusPage extends StatelessWidget {
  final _StatusType _type;
  final String? _label; // optional context label (category name, etc.)

  const StatusPage._({
    required _StatusType type,
    String? label,
  })  : _type = type,
        _label = label;

  // ── Named constructors ────────────────────
  factory StatusPage.notFound([String? label]) =>
      StatusPage._(type: _StatusType.notFound, label: label);

  factory StatusPage.promoEnded([String? label]) =>
      StatusPage._(type: _StatusType.promoEnded, label: label);

  factory StatusPage.comingSoon([String? label]) =>
      StatusPage._(type: _StatusType.comingSoon, label: label);

  factory StatusPage.empty([String? label]) =>
      StatusPage._(type: _StatusType.empty, label: label);

  // ── Config per type ───────────────────────
  _StatusConfig get _config {
    switch (_type) {
      case _StatusType.notFound:
        return _StatusConfig(
          code: '404',
          icon: Icons.search_off_rounded,
          iconColor: const Color(0xFFE57373),
          iconBg: const Color(0xFFFDEDED),
          title: 'Page Not Found',
          subtitle: _label != null
              ? '"$_label" is not available right now.'
              : 'The page you\'re looking for doesn\'t exist.',
          badgeText: '404 Not Found',
          badgeColor: const Color(0xFFE57373),
        );
      case _StatusType.promoEnded:
        return _StatusConfig(
          code: null,
          icon: Icons.local_offer_outlined,
          iconColor: const Color(0xFFFFB300),
          iconBg: const Color(0xFFFFF8E1),
          title: 'Promo Sudah Berakhir',
          subtitle: _label != null
              ? '"$_label" telah berakhir. Pantau terus promo berikutnya!'
              : 'Promo ini telah berakhir. Pantau terus promo berikutnya!',
          badgeText: 'Promo Ended',
          badgeColor: const Color(0xFFFFB300),
        );
      case _StatusType.comingSoon:
        return _StatusConfig(
          code: null,
          icon: Icons.rocket_launch_outlined,
          iconColor: _primary,
          iconBg: _secondary,
          title: 'Coming Soon',
          subtitle: _label != null
              ? '$_label akan segera hadir. Stay tuned!'
              : 'Fitur ini akan segera hadir. Stay tuned!',
          badgeText: 'Coming Soon',
          badgeColor: _primary,
        );
      case _StatusType.empty:
        return _StatusConfig(
          code: null,
          icon: Icons.inbox_outlined,
          iconColor: Colors.grey,
          iconBg: const Color(0xFFF5F5F5),
          title: 'Tidak Ada Data',
          subtitle: _label != null
              ? 'Belum ada ${_label?.toLowerCase()} yang tersedia.'
              : 'Tidak ada data yang tersedia saat ini.',
          badgeText: 'Empty',
          badgeColor: Colors.grey,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _config;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: _primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Big icon ──────────────────
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: cfg.iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(cfg.icon, size: 56, color: cfg.iconColor),
              ),
              const SizedBox(height: 24),

              // ── Status badge ──────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: cfg.badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cfg.badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  cfg.badgeText,
                  style: TextStyle(
                    color: cfg.badgeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── 404 code (optional) ───────
              if (cfg.code != null) ...[
                Text(
                  cfg.code!,
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                    color: cfg.iconColor.withOpacity(0.15),
                    height: 1,
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // ── Title ─────────────────────
              Text(
                cfg.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // ── Subtitle ──────────────────
              Text(
                cfg.subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // ── Back button ───────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Kembali ke Home',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusConfig {
  final String? code;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;

  const _StatusConfig({
    this.code,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
  });
}
