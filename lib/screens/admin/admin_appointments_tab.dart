import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../models/appointment.dart';
import '../../services/firestore_service.dart';

class AdminAppointmentsTab extends StatelessWidget {
  final AppUser admin;
  const AdminAppointmentsTab({super.key, required this.admin});

  Color _statusColor(String s) {
    switch (s) {
      case 'Confirmed': return AppColors.green;
      case 'Cancelled': return AppColors.red;
      default: return AppColors.orange;
    }
  }

  void _changeStatus(BuildContext ctx, FirestoreService svc, Appointment a) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Update Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Pending', 'Confirmed', 'Cancelled'].map((s) {
            return ListTile(
              title: Text(s),
              leading: CircleAvatar(
                radius: 10,
                backgroundColor: _statusColor(s),
              ),
              selected: a.status == s,
              onTap: () async {
                Navigator.pop(ctx);
                await svc.updateAppointmentStatus(a.id, s);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _delete(BuildContext ctx, FirestoreService svc, Appointment a) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Delete Appointment?'),
        content: Text('Delete appointment for ${a.userName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await svc.deleteAppointment(a.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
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
      appBar: AppBar(title: const Text('All Appointments')),
      body: StreamBuilder<List<Appointment>>(
        stream: svc.getAllAppointmentsStream(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return const Center(
              child: Text('No appointments yet.', style: TextStyle(color: AppColors.grey)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final a = list[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.doctorName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700, fontSize: 14)),
                                Text(a.specialty,
                                    style: const TextStyle(
                                        color: AppColors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _changeStatus(context, svc, a),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _statusColor(a.status).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _statusColor(a.status)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(a.status,
                                      style: TextStyle(
                                          color: _statusColor(a.status),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(width: 4),
                                  Icon(Icons.arrow_drop_down,
                                      size: 14, color: _statusColor(a.status)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.person_outline, size: 13, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text('Patient: ${a.userName}',
                            style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                      ]),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.calendar_today, size: 13, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text('${a.date}  ·  ${a.time}',
                            style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                      ]),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _delete(context, svc, a),
                          icon: const Icon(Icons.delete_outline, size: 15),
                          label: const Text('Delete'),
                          style: TextButton.styleFrom(foregroundColor: AppColors.red),
                        ),
                      ),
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
