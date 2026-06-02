// home_screen.dart — Dashboard utama buat user biasa bray!

import 'package:flutter/material.dart';
import 'dart:async';
import '../../models/app_user.dart';
import '../../models/doctor.dart';
import '../../models/promo.dart';
import '../../services/firestore_service.dart';
import '../category_doctors_screen.dart';
import '../search_screen.dart';
import '../status_page.dart';
import 'appointments_tab.dart';
import 'profile_tab.dart';
import 'booking_confirmation_screen.dart';

// Palette warna dasar brand kita, biar seragam estetiknya bray
const _primary   = Color(0xFF1D7885);
const _secondary = Color(0xFFDDECEF);
const _white     = Colors.white;

// Model lokal buat nampung kategori spesialis dokter
class _Category {
  final String key;
  final String label;
  final IconData icon;
  final Color bg;
  const _Category(this.key, this.label, this.icon, this.bg);
}

// Daftar kategori dokter spesialis yang nongol di grid dashboard
const _categories = [
  _Category('general physician', 'General\nPhysician', Icons.local_hospital,     Color(0xFFFDE8E8)),
  _Category('dentist',           'Dentist',            Icons.medical_services,    Color(0xFFDDF5EA)),
  _Category('cardiology',        'Cardiology',         Icons.favorite,            Color(0xFFDDECEF)),
  _Category('pediatric',         'Pediatric',          Icons.child_care,          Color(0xFFE8F5E9)),
  _Category('orthopedic',        'Orthopedic',         Icons.accessibility_new,   Color(0xFFEDE7F6)),
  _Category('oncology',          'Oncology',           Icons.biotech,             Color(0xFFFCE4EC)),
  _Category('eye care',          'Eye Care',           Icons.remove_red_eye,      Color(0xFFE0F7FA)),
  _Category('neurology',         'Neurology',          Icons.psychology,          Color(0xFFF3E5F5)),
];

class HomeScreen extends StatefulWidget {
  final AppUser user;
  final int initialTab;
  const HomeScreen({super.key, required this.user, this.initialTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _service = FirestoreService();
  List<Doctor> _doctors = [];
  List<Promo>  _promos  = [];
  bool _isLoading = true;
  late int  _selectedTab; // State buat tau tab bawah mana yang lagi aktif
  late PageController _promoPageController;
  Timer? _promoTimer;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _promoPageController = PageController(viewportFraction: 0.92);
    _load(); // Ambil data pas dashboard pertama kali dimuat
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoPageController.dispose();
    super.dispose();
  }

  // Fungsi buat ngambil data dokter & promo dari Firebase Firestore bray
  Future<void> _load() async {
    try {
      final docs   = await _service.getDoctors();
      final promos = await _service.getPromos();
      if (mounted) {
        setState(() {
          _doctors   = docs;
          _promos    = promos;
          _isLoading = false; // Kelar loading
        });
        _startAutoScroll();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Fungsi buat jalanin auto-scroll banner secara otomatis bray
  void _startAutoScroll() {
    _promoTimer?.cancel();
    if (_promos.length <= 1) return;
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_promoPageController.hasClients) {
        int nextPage = (_promoPageController.page?.round() ?? 0) + 1;
        if (nextPage >= _promos.length) {
          nextPage = 0;
        }
        _promoPageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  // Dialog pemesanan dokter spesialis bray! Bisa pilih tanggal & jam booking.
  void _showBookingDialog(Doctor doctor) {
    DateTime selectedDate = DateTime.now();
    final parts = doctor.availableTime.split(' ');
    String selectedTime = parts.isNotEmpty ? parts.first : '09:00';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Booking dengan ${doctor.name}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${doctor.specialty}  •  ${doctor.availableTime}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              const Text('Pilih Tanggal:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              // Tombol buat munculin DatePicker Flutter bawaan
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text('${selectedDate.year}-'
                    '${selectedDate.month.toString().padLeft(2, '0')}-'
                    '${selectedDate.day.toString().padLeft(2, '0')}'),
                style: OutlinedButton.styleFrom(foregroundColor: _primary),
                onPressed: () async {
                  final p = await showDatePicker(
                      context: ctx, initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)));
                  if (p != null) setD(() => selectedDate = p);
                },
              ),
              const SizedBox(height: 12),
              const Text('Pilih Jam:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              // Tombol buat munculin TimePicker Flutter bawaan
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time, size: 16),
                label: Text(selectedTime),
                style: OutlinedButton.styleFrom(foregroundColor: _primary),
                onPressed: () async {
                  final tp = selectedTime.split(':');
                  final p = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay(
                          hour: int.tryParse(tp[0]) ?? 9,
                          minute: int.tryParse(tp[1]) ?? 0));
                  if (p != null) {
                    setD(() => selectedTime =
                        '${p.hour.toString().padLeft(2, '0')}:'
                        '${p.minute.toString().padLeft(2, '0')}');
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _primary, foregroundColor: _white),
              onPressed: () async {
                Navigator.pop(ctx);
                final dateStr = '${selectedDate.year}-'
                    '${selectedDate.month.toString().padLeft(2, '0')}-'
                    '${selectedDate.day.toString().padLeft(2, '0')}';
                
                // Simpan janji temu ke Firestore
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
              child: const Text('Konfirmasi Booking'),
            ),
          ],
        );
      }),
    );
  }

  // Aksi pas promo spanduk diklik bray
  void _onPromoTap(Promo promo) {
    if (!promo.isActive) {
      // Kalo promo kadaluwarsa, arahin ke halaman status ended
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => StatusPage.promoEnded(promo.subtitle)));
      return;
    }
    if (promo.targetRoute != null &&
        promo.targetRoute!.startsWith('/category/')) {
      final key = promo.targetRoute!.replaceFirst('/category/', '');
      final cat = _categories.firstWhere((c) => c.key == key,
          orElse: () => _categories[0]);
      
      // Lompat ke list dokter berdasarkan kategori promo bray
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => CategoryDoctorsScreen(
          categoryKey: cat.key,
          categoryLabel: cat.label.replaceAll('\n', ' '),
          categoryColor: cat.bg,
          categoryIcon: cat.icon,
          user: widget.user,
        ),
      ));
    }
  }

  // Pas kategori dokter diklik
  void _onCategoryTap(_Category cat) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => CategoryDoctorsScreen(
        categoryKey: cat.key,
        categoryLabel: cat.label.replaceAll('\n', ' '),
        categoryColor: cat.bg,
        categoryIcon: cat.icon,
        user: widget.user,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    // Pindah konten halaman sesuai tab bawah yang aktif cuy
    switch (_selectedTab) {
      case 0:  body = _buildHome(); break;
      case 1:  body = SearchScreen(user: widget.user); break;
      case 2:  body = AppointmentsTab(user: widget.user); break;
      case 3:  body = ProfileTab(user: widget.user); break;
      default: body = _buildHome(); break;
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFC),
      body: SafeArea(child: body),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // Bikin widget Bottom Navigation Bar dengan lengkungan estetik di atasnya
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (i) => setState(() => _selectedTab = i),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: _primary,
          unselectedItemColor: Colors.grey.shade400,
          showSelectedLabels: false, // Matiin teks label biar clean cuma icon doang
          showUnselectedLabels: false,
          backgroundColor: _white,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined),           activeIcon: Icon(Icons.home),           label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.search_outlined),         activeIcon: Icon(Icons.search),         label: 'Search'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), activeIcon: Icon(Icons.calendar_month), label: 'Appointments'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline),          activeIcon: Icon(Icons.person),         label: 'Profile'),
          ],
        ),
      ),
    );
  }

  // Tampilan halaman Home Utama bray
  Widget _buildHome() {
    return RefreshIndicator(
      color: _primary,
      onRefresh: _load, // Tarik layar ke bawah buat reload data
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildSearchBar(),
          const SizedBox(height: 24),
          _buildDealsSection(),
          const SizedBox(height: 24),
          _buildCategoriesSection(),
          const SizedBox(height: 24),
          _buildTopDoctorsSection(),
        ]),
      ),
    );
  }

  // Bagian Header Welcoming User di bagian atas
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
      ),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: _secondary, shape: BoxShape.circle,
            border: Border.all(color: _white, width: 2)),
          child: const Icon(Icons.person, color: _primary, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Welcome Back!',
              style: TextStyle(color: _white.withValues(alpha: 0.85), fontSize: 12)),
          Text('Hi, ${widget.user.name} 👋',
              style: const TextStyle(color: _white, fontSize: 16, fontWeight: FontWeight.bold)),
        ])),
        // Lonceng notifikasi
        Stack(alignment: Alignment.center, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: const Icon(Icons.notifications_outlined, color: _white, size: 22),
          ),
          Positioned(top: 6, right: 6,
            child: Container(
              width: 9, height: 9,
              decoration: const BoxDecoration(
                color: Color(0xFFFF5252), shape: BoxShape.circle)),
          ),
        ]),
      ]),
    );
  }

  // Kolom Pencarian Dokter & Teks Sapaan dengan Animasi Ketik (Typing Text)
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Animasi ketik tulisan sapaan bray! Biar keliatan dinamis.
        const TypingText(
          text: 'How are you\nfeeling today?',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E), height: 1.15),
        ),
        const SizedBox(height: 16),
        // Teken search bar langsung loncat ke tab Search
        GestureDetector(
          onTap: () => Navigator.push(context, PageRouteBuilder(
            pageBuilder: (_, __, ___) => SearchScreen(user: widget.user),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 200),
          )),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: _secondary, borderRadius: BorderRadius.circular(30)),
            child: Row(children: [
              const SizedBox(width: 16),
              Icon(Icons.search, color: Colors.grey.shade500),
              const SizedBox(width: 10),
              Text('Search doctor Appointment..',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
            ]),
          ),
        ),
      ]),
    );
  }

  // List Banner Promo Menarik (Carousel horizontal)
  Widget _buildDealsSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionHeader('Great Deals'),
      const SizedBox(height: 12),
      if (_isLoading)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(height: 155,
              decoration: BoxDecoration(color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20))),
        )
      else if (_promos.isEmpty)
        const SizedBox.shrink()
      else
        SizedBox(
          height: 165,
          child: PageView.builder(
            controller: _promoPageController,
            itemCount: _promos.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _PromoBanner(promo: _promos[i], onTap: () => _onPromoTap(_promos[i])),
            ),
          ),
        ),
    ]);
  }

  // Grid Kategori Dokter Spesialis (2 baris x 4 kolom)
  Widget _buildCategoriesSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionHeader('Categories'),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, childAspectRatio: 0.85,
            crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: _categories.length,
          itemBuilder: (context, i) {
            final cat = _categories[i];
            return GestureDetector(
              onTap: () => _onCategoryTap(cat),
              child: _CategoryTile(category: cat),
            );
          },
        ),
      ),
    ]);
  }

  // List Dokter Spesialis Unggulan (Top Doctors)
  Widget _buildTopDoctorsSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Top Doctors',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E))),
          TextButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => SearchScreen(user: widget.user))),
            child: const Text('See All', style: TextStyle(color: _primary, fontSize: 13)),
          ),
        ]),
      ),
      const SizedBox(height: 8),
      if (_isLoading)
        const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: _primary)))
      else if (_doctors.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: _secondary, borderRadius: BorderRadius.circular(16)),
            child: const Row(children: [
              Icon(Icons.info_outline, color: _primary),
              SizedBox(width: 10),
              Text('No doctors found. Run seed_firestore.js first.',
                  style: TextStyle(color: _primary)),
            ]),
          ),
        )
      else
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _doctors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, i) {
              final doc = _doctors[i];
              return _DoctorCard(doctor: doc, onBook: () => _showBookingDialog(doc));
            },
          ),
        ),
    ]);
  }

  // Pemisah antar bagian section di home screen
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E))),
        const SizedBox(width: 12),
        Expanded(child: Divider(color: Colors.grey.shade300)),
      ]),
    );
  }
}

// Widget Banner Promo bray, isinya penawaran potongan harga/checkup gratis
class _PromoBanner extends StatelessWidget {
  final Promo promo;
  final VoidCallback onTap;
  const _PromoBanner({required this.promo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isEnded = !promo.isActive;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isEnded ? 0.75 : 1.0,
        child: Container(
          decoration: BoxDecoration(color: const Color(0xFF1D7885),
              borderRadius: BorderRadius.circular(20)),
          clipBehavior: Clip.hardEdge,
          child: Stack(children: [
            Positioned(left: -30, top: -30,
              child: Container(width: 160, height: 160,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05)))),

            Positioned(left: 0, bottom: 0,
              child: SizedBox(width: 130, height: 165,
                child: promo.imageAsset != null
                    ? Image.asset(promo.imageAsset!, fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, __, ___) => _placeholder())
                    : _placeholder(),
              ),
            ),

            if (isEnded)
              Positioned(left: 0, bottom: 0,
                child: Container(width: 130, height: 165,
                  color: Colors.black.withValues(alpha: 0.4),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE57373),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('ENDED', style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                )),

            Positioned(right: 14, top: 16,
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(promo.title, style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w900, fontSize: 20)),
                ),
                const SizedBox(height: 5),
                Text(promo.subtitle, style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold, fontSize: 14)),
                Text(promo.description, style: const TextStyle(
                    color: Colors.white, fontSize: 12)),
                const SizedBox(height: 8),
                if (promo.patientCount > 0)
                  Row(children: [
                    const SizedBox(width: 36, height: 22,
                      child: Stack(children: [
                        CircleAvatar(radius: 11, backgroundColor: Color(0xFFDDECEF),
                            child: Icon(Icons.person, size: 13, color: Color(0xFF1D7885))),
                        Positioned(left: 12,
                            child: CircleAvatar(radius: 11, backgroundColor: Color(0xFFDDF5EA),
                                child: Icon(Icons.person, size: 13, color: Color(0xFF1D7885)))),
                      ])),
                    const SizedBox(width: 4),
                    Text('${_fmt(promo.patientCount)}+ Patients',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11)),
                  ]),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isEnded
                        ? const Color(0xFFE57373).withValues(alpha: 0.25)
                        : Colors.green.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: isEnded ? const Color(0xFFE57373) : Colors.green,
                        width: 0.8),
                  ),
                  child: Text(isEnded ? '🔴  Promo Berakhir' : '🟢  Aktif',
                      style: TextStyle(
                          color: isEnded ? const Color(0xFFFF8A80) : Colors.greenAccent,
                          fontSize: 10, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
      color: Colors.white.withValues(alpha: 0.1),
      child: const Icon(Icons.person, color: Colors.white54, size: 80));

  String _fmt(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(0)}.000' : n.toString();
}

// Widget Kategori Bulat-Bulat bray
class _CategoryTile extends StatelessWidget {
  final _Category category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 58, height: 58,
        decoration: BoxDecoration(color: category.bg,
            borderRadius: BorderRadius.circular(16)),
        child: Icon(category.icon, color: const Color(0xFF1D7885), size: 28),
      ),
      const SizedBox(height: 6),
      Text(category.label, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500,
              color: Color(0xFF4A4A4A), height: 1.25)),
    ]);
  }
}

// Widget Kartu Informasi Dokter spesialis bray
class _DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback onBook;
  const _DoctorCard({required this.doctor, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: const Color(0xFF1D7885).withValues(alpha: 0.08),
          blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 48, height: 48,
          decoration: const BoxDecoration(
              color: Color(0xFFDDECEF), shape: BoxShape.circle),
          child: doctor.photoAsset != null
              ? ClipOval(child: Image.asset(doctor.photoAsset!, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.person, color: Color(0xFF1D7885), size: 28)))
              : const Icon(Icons.person, color: Color(0xFF1D7885), size: 28),
        ),
        const SizedBox(height: 8),
        Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold,
            fontSize: 13, color: Color(0xFF1A1A2E)),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(doctor.specialty, style: const TextStyle(color: Colors.grey, fontSize: 11),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.star, color: Color(0xFFFFB300), size: 13),
          const SizedBox(width: 2),
          Text(doctor.rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
        const Spacer(),
        SizedBox(
          width: double.infinity, height: 32,
          child: ElevatedButton(
            onPressed: onBook,
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D7885),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.zero, elevation: 0),
            child: const Text('Book', style: TextStyle(fontSize: 12)),
          ),
        ),
      ]),
    );
  }
}

// Widget khusus buat bikin tulisan ngetik (typing text animation) di dashboard.
class TypingText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration speed;

  const TypingText({
    super.key,
    required this.text,
    required this.style,
    this.speed = const Duration(milliseconds: 100),
  });

  @override
  State<TypingText> createState() => _TypingTextState();
}

class _TypingTextState extends State<TypingText> with SingleTickerProviderStateMixin {
  late String _displayedText = '';
  late AnimationController _cursorController;
  bool _showCursor = true;

  @override
  void initState() {
    super.initState();
    // Bikin animasi kursor kedap-kedip bray
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _showCursor = !_showCursor;
          });
          _cursorController.reverse();
        } else if (status == AnimationStatus.dismissed) {
          setState(() {
            _showCursor = !_showCursor;
          });
          _cursorController.forward();
        }
      });
    _cursorController.forward();
    _type(); // Jalanin efek ngetik tulisan
  }

  // Cetak huruf per huruf pake delay bray
  void _type() async {
    for (int i = 0; i <= widget.text.length; i++) {
      if (!mounted) return;
      setState(() {
        _displayedText = widget.text.substring(0, i);
      });
      await Future.delayed(widget.speed);
    }
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: _displayedText,
            style: widget.style,
          ),
          // Tambahin karakter kursor tegak '▎' kedap-kedip di belakang tulisan
          TextSpan(
            text: '▎',
            style: widget.style.copyWith(
              color: _showCursor ? widget.style.color : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}
