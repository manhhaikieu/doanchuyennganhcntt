const admin = require('firebase-admin');
const path = require('path');
require('dotenv').config();

// Initialize Firebase Admin
const serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS || './firebase-service-account.json';
const serviceAccount = require(path.resolve(__dirname, serviceAccountPath));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Extract location from title
function extractLocation(title) {
  let location = title.replace(/^Tour\s+/i, '');
  const match = location.match(/^([^-–—]+)/);
  if (match) {
    location = match[1].trim();
  }
  return location;
}

// Calculate duration from itinerary
function calculateDuration(itinerary) {
  if (!itinerary) return null;
  const days = Object.keys(itinerary).filter(k => k.startsWith('day')).length;
  if (days === 0) return null;
  if (days === 1) return '1 ngày';
  const nights = days - 1;
  return `${days} ngày ${nights} đêm`;
}

async function updateToursWithLocationAndDuration() {
  try {
    console.log('Fetching tours...');
    const snapshot = await db.collection('tours').get();
    
    console.log(`Found ${snapshot.size} tours`);
    
    let updated = 0;
    let skipped = 0;
    
    for (const doc of snapshot.docs) {
      const data = doc.data();
      const updates = {};
      
      // Update location if not exists or empty
      if (!data.destination || data.destination === '') {
        const location = extractLocation(data.title || '');
        updates.destination = location;
        console.log(`  ${doc.id}: destination = "${location}"`);
      }
      
      // Update duration if not exists or empty
      if (!data.duration || data.duration === '') {
        const duration = calculateDuration(data.itinerary);
        if (duration) {
          updates.duration = duration;
          console.log(`  ${doc.id}: duration = "${duration}"`);
        }
      }
      
      if (Object.keys(updates).length > 0) {
        await doc.ref.update(updates);
        updated++;
        console.log(`✓ Updated ${doc.id}: ${data.title}`);
      } else {
        skipped++;
      }
    }
    
    console.log(`\n✅ Done!`);
    console.log(`   Updated: ${updated}`);
    console.log(`   Skipped: ${skipped}`);
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

updateToursWithLocationAndDuration();
