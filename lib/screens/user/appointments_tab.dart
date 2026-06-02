// appointments_tab.dart — Halaman daftar janji temu user biasa bray!

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../models/appointment.dart';
import '../../services/firestore_service.dart';

class AppointmentsTab extends StatelessWidget {
  final AppUser user;
  const AppointmentsTab({super.key, required this.user});

  // Tentukan warna status appointment (Hijau/Merah/Oranye) biar gampang dipahami
  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed': return AppColors.green;
      case 'Cancelled': return AppColors.red;
      default: return AppColors.orange;
    }
  }

  // Dialog konfirmasi pembatalan janji temu bray
  void _cancelConfirm(BuildContext context, FirestoreService svc, Appointment a) {
    if (a.status == 'Cancelled') return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalin Janji Temu?'),
        content: Text('Yakin mau batalin janji temu dengan ${a.doctorName} pada tanggal ${a.date}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Gak Jadi')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              // Panggil service cancelAppointment ke Firestore bray
              await svc.cancelAppointment(a.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Janji temu berhasil dibatalkan.'),
                      backgroundColor: AppColors.red),
                );
              }
            },
            child: const Text('Ya, Batalin', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final svc = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Appointments')),
      // StreamBuilder biar datanya realtime update pas status berubah di Firestore bray!
      body: StreamBuilder<List<Appointment>>(
        stream: svc.getUserAppointmentsStream(user.id),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final list = snap.data ?? [];
          // Kalo data kosong melompong
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 56, color: AppColors.grey),
                  SizedBox(height: 12),
                  Text('Belum ada janji temu nih cuy.',
                      style: TextStyle(color: AppColors.grey, fontSize: 16)),
                ],
              ),
            );
          }
          // Tampilkan list card janji temu
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final a = list[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(a.doctorName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 15)),
                          ),
                          // Label Status yang warnanya dinamis bray
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(a.status).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _statusColor(a.status)),
                            ),
                            child: Text(a.status,
                                style: TextStyle(
                                    color: _statusColor(a.status),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.local_hospital, size: 14, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text(a.specialty, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                      ]),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.calendar_today, size: 14, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text(a.date, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time, size: 14, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text(a.time, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                      ]),
                      // Tampilkan tombol Batalin Janji Temu kalo statusnya bukan Cancelled
                      if (a.status != 'Cancelled') ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _cancelConfirm(context, svc, a),
                            icon: const Icon(Icons.cancel_outlined, size: 16),
                            label: const Text('Batalin Janji Temu'),
                            style: TextButton.styleFrom(
                                foregroundColor: AppColors.red),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
