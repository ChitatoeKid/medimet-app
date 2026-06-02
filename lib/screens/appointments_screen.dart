// ─────────────────────────────────────────────
// Screen: AppointmentsScreen
//
// Uses StreamBuilder to listen to the
// appointments/ Firestore collection in real time.
// Any change (add/delete/update) automatically
// rebuilds the UI — no manual refresh needed.
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../services/firestore_service.dart';
import '../widgets/appointment_card.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      // ── StreamBuilder ─────────────────────────
      // stream: the real-time Firestore stream
      // snapshot: the latest data from the stream
      //
      // The widget rebuilds automatically whenever:
      //   • A new appointment is added
      //   • An appointment is deleted
      //   • An appointment's fields change
      // ─────────────────────────────────────────
      body: StreamBuilder<List<Appointment>>(
        stream: service.getUserAppointmentsStream('user_1'), // TODO: use real user ID
        builder: (context, snapshot) {

          // ① Waiting for the first data from Firestore
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ② Stream returned an error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 8),
                  const Text('Error loading appointments.'),
                  const SizedBox(height: 4),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // ③ Stream is active but list is empty
          final appointments = snapshot.data ?? [];
          if (appointments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 56, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No appointments yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Book a doctor from the home screen.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // ④ Data is ready — show the list
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appt = appointments[index];

              return AppointmentCard(
                appointment: appt,
                onDelete: () => _confirmDelete(context, service, appt),
              );
            },
          );
        },
      ),
    );
  }

  // Show a confirmation dialog before deleting
  void _confirmDelete(
    BuildContext context,
    FirestoreService service,
    Appointment appt,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Appointment?'),
        content: Text(
          'Cancel your appointment with ${appt.doctorName} on ${appt.date}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await service.deleteAppointment(appt.id);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Appointment cancelled.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Cancel Appointment',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
