// ─────────────────────────────────────────────
// Screen: HomeScreen (Dashboard)
//
// Loads doctors from Firestore once on init,
// then shows them as cards. When the user taps
// "Book", we show a dialog to pick date & time,
// then write the appointment to Firestore.
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../services/firestore_service.dart';
import '../widgets/doctor_card.dart';
import 'appointments_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _service = FirestoreService();

  // We store doctors in local state after fetching
  List<Doctor> _doctors = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  // Fetch doctors once when the screen opens
  Future<void> _loadDoctors() async {
    try {
      final doctors = await _service.getDoctors();
      setState(() {
        _doctors = doctors;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load doctors. Check Firestore.';
        _isLoading = false;
      });
    }
  }

  // Show a dialog that lets the user pick date and time before booking
  void _showBookingDialog(Doctor doctor) {
    // Default values shown in the dialog
    DateTime selectedDate = DateTime.now();
    String selectedTime = doctor.availableTime.split(' ').first; // first time

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          // StatefulBuilder lets us rebuild just the dialog on state change
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Book with ${doctor.name}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${doctor.specialty}  •  ${doctor.availableTime}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // ── Date picker ──
                  const Text('Select Date:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      '${selectedDate.year}-'
                      '${selectedDate.month.toString().padLeft(2, '0')}-'
                      '${selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          const Duration(days: 60),
                        ),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // ── Time picker ──
                  const Text('Select Time:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.access_time, size: 16),
                    label: Text(selectedTime),
                    onPressed: () async {
                      final parts = selectedTime.split(':');
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay(
                          hour: int.tryParse(parts[0]) ?? 9,
                          minute: int.tryParse(parts[1]) ?? 0,
                        ),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedTime =
                              '${picked.hour.toString().padLeft(2, '0')}:'
                              '${picked.minute.toString().padLeft(2, '0')}';
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx); // close dialog first

                    // Format date as YYYY-MM-DD string for storage
                    final dateStr =
                        '${selectedDate.year}-'
                        '${selectedDate.month.toString().padLeft(2, '0')}-'
                        '${selectedDate.day.toString().padLeft(2, '0')}';

                    // Write to Firestore
                    await _service.bookAppointment(
                      doctorName: doctor.name,
                      specialty: doctor.specialty,
                      date: dateStr,
                      time: selectedTime,
                      userId: 'user_1',
                      userName: 'Esteban',
                    );

                    // Show confirmation snackbar
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Appointment booked with ${doctor.name}!',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  child: const Text('Confirm Booking'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medimet — Doctors'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          // Navigate to Appointments screen
          IconButton(
            icon: const Icon(Icons.event_note),
            tooltip: 'My Appointments',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AppointmentsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Show spinner while loading
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show error if Firestore call failed
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(_errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _loadDoctors();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Show empty state if no doctors in Firestore yet
    if (_doctors.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              'No doctors found.\nAdd documents to the doctors/ collection.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Show the list of doctor cards
    return RefreshIndicator(
      onRefresh: _loadDoctors,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: _doctors.length,
        itemBuilder: (context, index) {
          final doctor = _doctors[index];
          return DoctorCard(
            doctor: doctor,
            onBook: () => _showBookingDialog(doctor),
          );
        },
      ),
    );
  }
}
