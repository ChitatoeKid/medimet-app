// ─────────────────────────────────────────────
// Screen: CategoryDoctorsScreen
//
// Shows all doctors for a given category/specialty.
// If no doctors found → shows StatusPage.empty()
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/app_user.dart';
import '../services/firestore_service.dart';
import 'status_page.dart';
import 'user/booking_confirmation_screen.dart';

const _primary = Color(0xFF1D7885);
const _secondary = Color(0xFFDDECEF);

class CategoryDoctorsScreen extends StatefulWidget {
  final String categoryKey;   // e.g. "cardiology"
  final String categoryLabel; // e.g. "Cardiology"
  final Color categoryColor;
  final IconData categoryIcon;
  final AppUser user;

  const CategoryDoctorsScreen({
    super.key,
    required this.categoryKey,
    required this.categoryLabel,
    required this.categoryColor,
    required this.categoryIcon,
    required this.user,
  });

  @override
  State<CategoryDoctorsScreen> createState() => _CategoryDoctorsScreenState();
}

class _CategoryDoctorsScreenState extends State<CategoryDoctorsScreen> {
  final FirestoreService _service = FirestoreService();
  List<Doctor> _doctors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final docs = await _service.getDoctorsByCategory(widget.categoryKey);
    if (!mounted) return;
    setState(() {
      _doctors = docs;
      _isLoading = false;
    });
  }

  void _showBookingDialog(Doctor doctor) {
    DateTime selectedDate = DateTime.now();
    final parts = doctor.availableTime.split(' ');
    String selectedTime = parts.isNotEmpty ? parts.first : '09:00';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Book with ${doctor.name}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${doctor.specialty}  •  ${doctor.availableTime}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              const Text('Select Date:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                    '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}'),
                style: OutlinedButton.styleFrom(foregroundColor: _primary),
                onPressed: () async {
                  final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)));
                  if (picked != null) setD(() => selectedDate = picked);
                },
              ),
              const SizedBox(height: 12),
              const Text('Select Time:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time, size: 16),
                label: Text(selectedTime),
                style: OutlinedButton.styleFrom(foregroundColor: _primary),
                onPressed: () async {
                  final tp = selectedTime.split(':');
                  final picked = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay(
                          hour: int.tryParse(tp[0]) ?? 9,
                          minute: int.tryParse(tp[1]) ?? 0));
                  if (picked != null) {
                    setD(() => selectedTime =
                        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final dateStr =
                    '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
                await _service.bookAppointment(
                    doctorName: doctor.name,
                    specialty: doctor.specialty,
                    date: dateStr,
                    time: selectedTime,
                    userId: widget.user.id,
                    userName: widget.user.name);
                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingConfirmationScreen(
                        user: widget.user,
                        doctorName: doctor.name,
                        specialty: doctor.specialty,
                        date: dateStr,
                        time: selectedTime,
                        photoAsset: doctor.photoAsset,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: _primary, foregroundColor: Colors.white),
              child: const Text('Confirm Booking'),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If loaded & empty → show StatusPage inline-ish by navigating to it
    if (!_isLoading && _doctors.isEmpty) {
      // We use a post-frame callback to push so we don't call Navigator in build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => StatusPage.notFound(widget.categoryLabel),
            ),
          );
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: _primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.categoryLabel,
            style: const TextStyle(
                color: Color(0xFF1A1A2E), fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Category header chip ──────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: widget.categoryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.categoryIcon, color: _primary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${_doctors.length} dokter tersedia',
                          style: const TextStyle(
                              color: _primary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                // ── Doctor list ───────────────────
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: _doctors.length,
                    itemBuilder: (context, i) {
                      final doc = _doctors[i];
                      return _DoctorListCard(
                        doctor: doc,
                        onBook: () => _showBookingDialog(doc),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _DoctorListCard extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback onBook;
  const _DoctorListCard({required this.doctor, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar / photo
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _secondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: doctor.photoAsset != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(doctor.photoAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            color: _primary,
                            size: 36)),
                  )
                : const Icon(Icons.person, color: _primary, size: 36),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doctor.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1A1A2E))),
                const SizedBox(height: 2),
                Text(doctor.specialty,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFB300), size: 14),
                    const SizedBox(width: 3),
                    Text(doctor.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    const Icon(Icons.access_time, color: Colors.grey, size: 13),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(doctor.availableTime,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('Rp ${doctor.price}k / sesi',
                    style: const TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Book button
          SizedBox(
            width: 70,
            height: 36,
            child: ElevatedButton(
              onPressed: onBook,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.zero,
                elevation: 0,
              ),
              child: const Text('Book', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
