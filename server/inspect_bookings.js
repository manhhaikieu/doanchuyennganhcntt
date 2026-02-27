const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '.env') });
const fs = require('fs');
const admin = require('firebase-admin');

let serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (!path.isAbsolute(serviceAccountPath)) {
  serviceAccountPath = path.resolve(__dirname, serviceAccountPath);
}
const serviceAccountJson = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccountJson),
  projectId: serviceAccountJson.project_id,
});
const db = admin.firestore();

async function inspectBookings() {
  console.log('🔍 Inspecting bookings structure...\n');

  // Check one booking
  const bookingSnapshot = await db.collection('bookings').limit(1).get();
  if (!bookingSnapshot.empty) {
    console.log('✈️  Sample Booking:');
    const doc = bookingSnapshot.docs[0];
    console.log(JSON.stringify(doc.data(), null, 2));
  }

  // Check one lodging booking
  const lodgingSnapshot = await db.collection('lodging_bookings').limit(1).get();
  if (!lodgingSnapshot.empty) {
    console.log('\n🏨 Sample Lodging Booking:');
    const doc = lodgingSnapshot.docs[0];
    console.log(JSON.stringify(doc.data(), null, 2));
  }

  // Check one tour booking
  const tourSnapshot = await db.collection('tour_bookings').limit(1).get();
  if (!tourSnapshot.empty) {
    console.log('\n🎫 Sample Tour Booking:');
    const doc = tourSnapshot.docs[0];
    console.log(JSON.stringify(doc.data(), null, 2));
  }
}

inspectBookings()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
