// auth_service.dart — Service buat ngurusin login, logout, & session bray!
// Di sini kita cek data langsung ke koleksi 'users' di Firestore.
// Biar simpel buat demo, password disimpen polos bray. Aslinya wajib di-hash biar aman!

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';

class AuthService {
  final _db = FirebaseFirestore.instance;
  // Key buat nyimpen uid user di lokal HP biar gak perlu login bolak-balik
  static const _prefUid = 'current_uid';

  // ── Aksi Login ──────────────────────────────────
  Future<AppUser?> login(String email, String password) async {
    // Cari dokumen user di Firestore yang email & password-nya cocok bray
    final snap = await _db
        .collection('users')
        .where('email', isEqualTo: email.trim())
        .where('password', isEqualTo: password)
        .limit(1)
        .get();

    // Kalo kosong berarti email/password salah cuy, return null aja
    if (snap.docs.isEmpty) return null;

    final user = AppUser.fromMap(snap.docs.first.id, snap.docs.first.data());
    
    // Simpen UID user ke memori lokal HP (SharedPreferences)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUid, user.id);
    return user;
  }

  // ── Ambil User yang Lagi Aktif Sekarang ────────
  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_prefUid);
    // Kalo di memori lokal gak ada UID, berarti dia emang belom login bray
    if (uid == null) return null;

    // Ambil detail profil user dari Firestore berdasarkan UID lokal tadi
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  // ── Aksi Logout ─────────────────────────────────
  Future<void> logout() async {
    // Hapus data UID di lokal HP biar pas dibuka lagi dia minta login ulang
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefUid);
  }

  // ── Edit Profil (Nama & Nomor HP) ───────────
  Future<void> updateProfile(String uid, String name, String phone) async {
    // Update data dokumen user di Firestore bray
    await _db.collection('users').doc(uid).update({
      'name': name,
      'phone': phone,
    });
  }
}
