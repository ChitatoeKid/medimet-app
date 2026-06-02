import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/app_user.dart';
import '../../models/doctor.dart';
import '../../services/firestore_service.dart';

class AdminDoctorsTab extends StatelessWidget {
  final AppUser admin;
  const AdminDoctorsTab({super.key, required this.admin});

  void _showForm(BuildContext context, FirestoreService svc, {Doctor? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final specCtrl = TextEditingController(text: existing?.specialty ?? '');
    final timeCtrl = TextEditingController(text: existing?.availableTime ?? '');
    final formKey = GlobalKey<FormState>();
    final isEdit = existing != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isEdit ? 'Edit Doctor' : 'Add Doctor'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Doctor Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: specCtrl,
                decoration: const InputDecoration(
                  labelText: 'Specialty',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: timeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Available Time (e.g. 09:00 - 12:00)',
                  prefixIcon: Icon(Icons.access_time),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              if (isEdit) {
                await svc.updateDoctor(Doctor(
                  id: existing.id,
                  name: nameCtrl.text.trim(),
                  specialty: specCtrl.text.trim(),
                  availableTime: timeCtrl.text.trim(),
                ));
              } else {
                await svc.addDoctor(Doctor(
                  id: '',
                  name: nameCtrl.text.trim(),
                  specialty: specCtrl.text.trim(),
                  availableTime: timeCtrl.text.trim(),
                ));
              }
            },
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _delete(BuildContext context, FirestoreService svc, Doctor doc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Doctor?'),
        content: Text('Remove Dr. ${doc.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await svc.deleteDoctor(doc.id);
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
      appBar: AppBar(title: const Text('Manage Doctors')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'admin_add_doctor',
        onPressed: () => _showForm(context, svc),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Doctor', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<List<Doctor>>(
        stream: svc.getDoctorsStream(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_hospital_outlined,
                      size: 56, color: AppColors.grey),
                  const SizedBox(height: 12),
                  const Text('No doctors yet.',
                      style: TextStyle(color: AppColors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showForm(context, svc),
                    icon: const Icon(Icons.add),
                    label: const Text('Add First Doctor'),
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(180, 44)),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final doc = list[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.secondary,
                    child: Text(
                      doc.name.split(' ').last[0],
                      style: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(doc.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.specialty,
                          style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                      Row(children: [
                        const Icon(Icons.access_time, size: 12, color: AppColors.grey),
                        const SizedBox(width: 4),
                        Text(doc.availableTime,
                            style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                      ]),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                        onPressed: () => _showForm(context, svc, existing: doc),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.red),
                        onPressed: () => _delete(context, svc, doc),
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
