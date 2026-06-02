// ─────────────────────────────────────────────
// Screen: SearchScreen
//
// Opened when user taps the search bar on dashboard.
// - Auto-focuses the search field
// - Shows all doctors by default
// - Filters as user types (searches name)
// - Tapping a result shows booking dialog
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/app_user.dart';
import '../services/firestore_service.dart';
import 'user/booking_confirmation_screen.dart';

const _primary = Color(0xFF1D7885);
const _secondary = Color(0xFFDDECEF);

class SearchScreen extends StatefulWidget {
  final AppUser user;
  const SearchScreen({super.key, required this.user});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final FirestoreService _service = FirestoreService();
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();

  List<Doctor> _allDoctors = [];
  List<Doctor> _results = [];
  bool _isLoading = true;

  // For category filter chips
  String? _activeCategory;
  static const _chips = [
    'All',
    'cardiology',
    'dentist',
    'general physician',
    'pediatric',
    'orthopedic',
    'oncology',
    'eye care',
    'neurology',
  ];

  @override
  void initState() {
    super.initState();
    _load();
    // Auto-focus keyboard
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final docs = await _service.getDoctors();
    setState(() {
      _allDoctors = docs;
      _results = docs;
      _isLoading = false;
    });
  }

  void _filter(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      _results = _allDoctors.where((d) {
        final matchName = d.name.toLowerCase().contains(q);
        final matchSpec = d.specialty.toLowerCase().contains(q);
        final matchCat = _activeCategory == null ||
            d.specialty.toLowerCase() == _activeCategory;
        return (q.isEmpty || matchName || matchSpec) && matchCat;
      }).toList();
    });
  }

  void _setCategory(String chip) {
    setState(() {
      _activeCategory = chip == 'All' ? null : chip;
    });
    _filter(_ctrl.text);
  }

  void _showBookingDialog(Doctor doctor) {
    DateTime selectedDate = DateTime.now();
    final parts = doctor.availableTime.split(' ');
    String selectedTime = parts.isNotEmpty ? parts.first : '09:00';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                      lastDate:
                          DateTime.now().add(const Duration(days: 60)));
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
                  backgroundColor: _primary,
                  foregroundColor: Colors.white),
              child: const Text('Confirm Booking'),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: _primary),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: _secondary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focus,
                    onChanged: _filter,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari dokter, spesialisasi...',
                      hintStyle: TextStyle(
                          color: Colors.grey.shade500, fontSize: 14),
                      prefixIcon:
                          Icon(Icons.search, color: Colors.grey.shade500),
                      suffixIcon: _ctrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close,
                                  size: 18, color: Colors.grey),
                              onPressed: () {
                                _ctrl.clear();
                                _filter('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Filter chips ──────────────────
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final chip = _chips[i];
                final isActive = chip == 'All'
                    ? _activeCategory == null
                    : _activeCategory == chip;
                return GestureDetector(
                  onTap: () => _setCategory(chip),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? _primary : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color:
                              isActive ? _primary : Colors.grey.shade300),
                    ),
                    child: Text(
                      chip == 'All'
                          ? 'All'
                          : chip[0].toUpperCase() + chip.substring(1),
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.grey,
                        fontSize: 12,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // ── Result count ──────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _isLoading
                  ? 'Loading...'
                  : '${_results.length} dokter ditemukan',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),

          // ── Results ───────────────────────
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _primary))
                : _results.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off,
                                size: 64,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text('Tidak ada dokter yang cocok.',
                                style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 15)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: _results.length,
                        itemBuilder: (context, i) {
                          final doc = _results[i];
                          return _SearchResultCard(
                            doctor: doc,
                            query: _ctrl.text,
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

// ── Search result card with highlight ────────
class _SearchResultCard extends StatelessWidget {
  final Doctor doctor;
  final String query;
  final VoidCallback onBook;
  const _SearchResultCard(
      {required this.doctor, required this.query, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _secondary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: doctor.photoAsset != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(doctor.photoAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            color: _primary,
                            size: 30)),
                  )
                : const Icon(Icons.person, color: _primary, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HighlightText(text: doctor.name, query: query),
                const SizedBox(height: 2),
                Text(doctor.specialty,
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star,
                        color: Color(0xFFFFB300), size: 13),
                    const SizedBox(width: 2),
                    Text(doctor.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Text('Rp ${doctor.price}k',
                        style: const TextStyle(
                            color: _primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onBook,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(60, 32),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              elevation: 0,
              textStyle: const TextStyle(fontSize: 12),
            ),
            child: const Text('Book'),
          ),
        ],
      ),
    );
  }
}

// Highlights the matching query portion in bold
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  const _HighlightText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF1A1A2E)));
    }
    final lower = text.toLowerCase();
    final idx = lower.indexOf(query.toLowerCase());
    if (idx == -1) {
      return Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF1A1A2E)));
    }
    return RichText(
      text: TextSpan(
        style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E)),
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + query.length),
            style: const TextStyle(
                color: _primary,
                backgroundColor: Color(0xFFDDECEF)),
          ),
          TextSpan(text: text.substring(idx + query.length)),
        ],
      ),
    );
  }
}
