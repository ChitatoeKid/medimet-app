// ─────────────────────────────────────────────
// Model: Promo
// Represents a document from Firestore: promos/
// ─────────────────────────────────────────────

class Promo {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String status;       // "active" | "ended" | "coming_soon"
  final String? imageAsset;  // e.g. "assets/promos/cardio_banner.png"
  final String? targetRoute; // e.g. "/category/cardiology"
  final int patientCount;

  Promo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.status,
    this.imageAsset,
    this.targetRoute,
    this.patientCount = 0,
  });

  bool get isActive => status == 'active';

  factory Promo.fromMap(String id, Map<String, dynamic> data) {
    return Promo(
      id: id,
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      description: data['description'] ?? '',
      status: data['status'] ?? 'ended',
      imageAsset: data['imageAsset'],
      targetRoute: data['targetRoute'],
      patientCount: (data['patientCount'] ?? 0).toInt(),
    );
  }

  static Promo demo() => Promo(
        id: 'demo',
        title: '50% OFF',
        subtitle: 'Cardiology Services',
        description: 'With Dr. Tyrone',
        status: 'active',
        imageAsset: null,
        targetRoute: '/category/cardiology',
        patientCount: 30000,
      );
}
