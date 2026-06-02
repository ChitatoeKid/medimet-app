/**
 * verify_firestore.js
 * 
 * Verifies that Firestore has been properly seeded with data.
 * Shows count of doctors, promos, and sample data.
 * 
 * HOW TO RUN:
 * node verify_firestore.js
 */

const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function verify() {
  try {
    console.log('🔍 Verifying Firestore...\n');

    // Check doctors
    const doctorsSnap = await db.collection('doctors').get();
    console.log(`📋 Doctors: ${doctorsSnap.size} found`);
    if (doctorsSnap.size > 0) {
      console.log('   Sample doctors:');
      let count = 0;
      doctorsSnap.forEach((doc) => {
        if (count < 3) {
          const data = doc.data();
          console.log(`   - ${data.name} (${data.specialty}) - ${data.price} (Rating: ${data.rating}⭐)`);
          count++;
        }
      });
    }

    console.log('');

    // Check promos
    const promosSnap = await db.collection('promos').get();
    console.log(`🎁 Promos: ${promosSnap.size} found`);
    if (promosSnap.size > 0) {
      console.log('   Sample promos:');
      let count = 0;
      promosSnap.forEach((doc) => {
        if (count < 3) {
          const data = doc.data();
          console.log(`   - ${data.title} (${data.status}) - ${data.subtitle}`);
          count++;
        }
      });
    }

    console.log('\n✅ Verification complete!');
    process.exit(0);
  } catch (err) {
    console.error('❌ Error:', err.message);
    process.exit(1);
  }
}

verify();
