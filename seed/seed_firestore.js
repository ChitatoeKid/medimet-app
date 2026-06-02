/**
 * seed_firestore.js
 * 
 * Seeds Firestore with real doctors and promo data for Medimet.
 * 
 * HOW TO RUN:
 * 1. npm install firebase-admin
 * 2. Download your Firebase service account key:
 *    Firebase Console → Project Settings → Service Accounts → Generate new private key
 *    Save as serviceAccountKey.json in the same folder as this script
 * 3. node seed_firestore.js
 */

const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

// ─────────────────────────────────────────────
// DOCTORS
// specialty must match the category keys in dashboard_screen.dart exactly
// ─────────────────────────────────────────────
const doctors = [
  // General Physician
  {
    name: 'Dr. Ahmad Fauzi',
    specialty: 'general physician',
    availableTime: '08:00 - 14:00',
    rating: 4.8,
    price: 150,
    photoAsset: null,
  },
  {
    name: 'Dr. Siti Rahayu',
    specialty: 'general physician',
    availableTime: '13:00 - 20:00',
    rating: 4.6,
    price: 120,
    photoAsset: null,
  },

  // Cardiology
  {
    name: 'Dr. Tyrone Santoso',
    specialty: 'cardiology',
    availableTime: '09:00 - 15:00',
    rating: 4.9,
    price: 350,
    photoAsset: 'assets/doctors/dr_tyrone.png', // put your asset here
  },
  {
    name: 'Dr. Dewi Kurniawan',
    specialty: 'cardiology',
    availableTime: '14:00 - 20:00',
    rating: 4.7,
    price: 300,
    photoAsset: null,
  },

  // Dentist
  {
    name: 'drg. Rizky Pratama',
    specialty: 'dentist',
    availableTime: '09:00 - 17:00',
    rating: 4.8,
    price: 200,
    photoAsset: null,
  },
  {
    name: 'drg. Nadia Putri',
    specialty: 'dentist',
    availableTime: '10:00 - 18:00',
    rating: 4.5,
    price: 180,
    photoAsset: null,
  },

  // Pediatric
  {
    name: 'Dr. Budi Hartono',
    specialty: 'pediatric',
    availableTime: '08:00 - 13:00',
    rating: 4.9,
    price: 250,
    photoAsset: null,
  },
  {
    name: 'Dr. Lestari Wulandari',
    specialty: 'pediatric',
    availableTime: '13:00 - 19:00',
    rating: 4.7,
    price: 220,
    photoAsset: null,
  },

  // Orthopedic
  {
    name: 'Dr. Hendra Wijaya',
    specialty: 'orthopedic',
    availableTime: '10:00 - 16:00',
    rating: 4.6,
    price: 400,
    photoAsset: null,
  },

  // Eye Care
  {
    name: 'Dr. Maya Indah',
    specialty: 'eye care',
    availableTime: '09:00 - 15:00',
    rating: 4.8,
    price: 280,
    photoAsset: null,
  },

  // Neurology
  {
    name: 'Dr. Fajar Nugroho',
    specialty: 'neurology',
    availableTime: '11:00 - 17:00',
    rating: 4.7,
    price: 450,
    photoAsset: null,
  },

  // Oncology
  {
    name: 'Dr. Ratna Dewi',
    specialty: 'oncology',
    availableTime: '08:00 - 14:00',
    rating: 4.9,
    price: 500,
    photoAsset: null,
  },
];

// ─────────────────────────────────────────────
// PROMOS
// status: "active" | "ended" | "coming_soon"
// imageAsset: path to asset in Flutter project (or null for placeholder)
// targetRoute: "/category/<specialtyKey>" to go to that category page
// ─────────────────────────────────────────────
const promos = [
  {
    title: '50% OFF',
    subtitle: 'Cardiology Services',
    description: 'With Dr. Tyrone',
    status: 'active',                          // change to "ended" to test StatusPage
    imageAsset: 'assets/promos/cardio_banner.png', // replace with your own file
    targetRoute: '/category/cardiology',
    patientCount: 30000,
  },
  {
    title: '30% OFF',
    subtitle: 'General Check-Up',
    description: 'All General Physicians',
    status: 'active',
    imageAsset: 'assets/promos/checkup_banner.png',
    targetRoute: '/category/general physician',
    patientCount: 15000,
  },
  {
    title: 'FREE Konsultasi',
    subtitle: 'Pediatric Week',
    description: 'Khusus anak 0–12 tahun',
    status: 'ended',                           // tapping this → StatusPage.promoEnded
    imageAsset: null,
    targetRoute: '/category/pediatric',
    patientCount: 8000,
  },
];

// ─────────────────────────────────────────────
// SEED
// ─────────────────────────────────────────────
async function seed() {
  console.log('🌱 Seeding Firestore...\n');

  // --- doctors ---
  const doctorsBatch = db.batch();
  for (const doc of doctors) {
    const ref = db.collection('doctors').doc();
    doctorsBatch.set(ref, doc);
  }
  await doctorsBatch.commit();
  console.log(`✅ ${doctors.length} doctors written`);

  // --- promos ---
  const promosBatch = db.batch();
  for (const promo of promos) {
    const ref = db.collection('promos').doc();
    promosBatch.set(ref, promo);
  }
  await promosBatch.commit();
  console.log(`✅ ${promos.length} promos written`);

  console.log('\n🎉 Seeding complete! Run your Flutter app.');
  process.exit(0);
}

seed().catch((err) => {
  console.error('❌ Error seeding:', err);
  process.exit(1);
});