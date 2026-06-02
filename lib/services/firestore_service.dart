// firestore_service.dart — Service buat ngurus database Firestore bray!

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor.dart';
import '../models/appointment.dart';
import '../models/app_user.dart';
import '../models/promo.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // ════════════════════════════════════════════
  // ── FITUR DATA DOKTER
  // ════════════════════════════════════════════

  // Ambil semua list dokter pake Future (sekali ambil selesai)
  Future<List<Doctor>> getDoctors() async {
    final snap = await _db.collection('doctors').get();
    return snap.docs.map((d) => Doctor.fromMap(d.id, d.data())).toList();
  }

  // Ambil data dokter pake Stream (kalo database berubah langsung update realtime bray)
  Stream<List<Doctor>> getDoctorsStream() {
    return _db.collection('doctors').snapshots().map(
          (s) => s.docs.map((d) => Doctor.fromMap(d.id, d.data())).toList(),
        );
  }

  // Tambah dokter baru (akses admin cuy)
  Future<void> addDoctor(Doctor doctor) async {
    await _db.collection('doctors').add(doctor.toMap());
  }

  // Edit profil dokter (akses admin)
  Future<void> updateDoctor(Doctor doctor) async {
    await _db.collection('doctors').doc(doctor.id).update(doctor.toMap());
  }

  // Hapus dokter dari database (akses admin)
  Future<void> deleteDoctor(String id) async {
    await _db.collection('doctors').doc(id).delete();
  }

  // Ambil dokter berdasarkan kategori spesialis bray
  Future<List<Doctor>> getDoctorsByCategory(String category) async {
    final snapshot = await _db
        .collection('doctors')
        .where('specialty', isEqualTo: category)
        .get();
    return snapshot.docs
        .map((doc) => Doctor.fromMap(doc.id, doc.data()))
        .toList();
  }

  // Fitur search dokter berdasarkan namanya bray
  Future<List<Doctor>> searchDoctors(String query) async {
    if (query.trim().isEmpty) return getDoctors();
    final snapshot = await _db
        .collection('doctors')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '$query\uf8ff')
        .get();
    return snapshot.docs
        .map((doc) => Doctor.fromMap(doc.id, doc.data()))
        .toList();
  }

  // ════════════════════════════════════════════
  // ── FITUR PROMO / DISKON
  // ════════════════════════════════════════════

  // Ambil daftar promo aktif. Kalo Firestore-nya masih kosong, kita kasih promo demo bray!
  Future<List<Promo>> getPromos() async {
    try {
      final snapshot = await _db.collection('promos').get();
      if (snapshot.docs.isEmpty) return [Promo.demo()];
      return snapshot.docs
          .map((doc) => Promo.fromMap(doc.id, doc.data()))
          .toList();
    } catch (_) {
      return [Promo.demo()];
    }
  }

  // ════════════════════════════════════════════
  // ── FITUR JANJI TEMU (APPOINTMENT)
  // ════════════════════════════════════════════

  // Stream janji temu khusus milik user yang lagi login.
  // Diurutin manual di client side bray biar gak usah bikin composite index rumit di Firestore!
  Stream<List<Appointment>> getUserAppointmentsStream(String userId) {
    return _db
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => Appointment.fromMap(d.id, d.data())).toList();
      // Urutin berdasarkan tanggal & waktu terbaru di atas
      list.sort((a, b) {
        int cmp = b.date.compareTo(a.date);
        if (cmp != 0) return cmp;
        return b.time.compareTo(a.time);
      });
      return list;
    });
  }

  // Admin berhak ngeliat semua list janji temu yang masuk di aplikasi bray
  Stream<List<Appointment>> getAllAppointmentsStream() {
    return _db
        .collection('appointments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => Appointment.fromMap(d.id, d.data())).toList());
  }

  // Fungsi buat bikin janji temu baru sama dokter pilihan user
  Future<String> bookAppointment({
    required String doctorName,
    required String specialty,
    required String date,
    required String time,
    required String userId,
    required String userName,
  }) async {
    final ref = await _db.collection('appointments').add({
      'doctorName': doctorName,
      'specialty': specialty,
      'date': date,
      'time': time,
      'status': 'Pending', // Awal booking statusnya pending nunggu konfirmasi admin
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // User batalin janji temu, statusnya kita ubah jadi Cancelled bray
  Future<void> cancelAppointment(String id) async {
    await _db
        .collection('appointments')
        .doc(id)
        .update({'status': 'Cancelled'});
  }

  // Hapus data janji temu (akses admin)
  Future<void> deleteAppointment(String id) async {
    await _db.collection('appointments').doc(id).delete();
  }

  // Admin ubah status janji temu (bisa Confirmed / Cancelled)
  Future<void> updateAppointmentStatus(String id, String status) async {
    await _db.collection('appointments').doc(id).update({'status': status});
  }

  // ════════════════════════════════════════════
  // ── KELOLA USER (AKSES ADMIN SAJA)
  // ════════════════════════════════════════════

  // Stream data semua user yang kedaftar di aplikasi
  Stream<List<AppUser>> getUsersStream() {
    return _db.collection('users').snapshots().map(
          (s) => s.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList(),
        );
  }

  // Admin bikinin akun user baru bray
  Future<void> addUser(AppUser user, String password) async {
    await _db.collection('users').add({
      ...user.toMap(),
      'password': password,
    });
  }

  // Update profil user
  Future<void> updateUser(AppUser user) async {
    await _db.collection('users').doc(user.id).update(user.toMap());
  }

  // Hapus user dari database
  Future<void> deleteUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }
}
