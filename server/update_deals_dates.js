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

async function updateDealsDates() {
  console.log('🔄 Updating all deals endDate to 2026-12-31...\n');

  try {
    const snapshot = await db.collection('deals').get();
    
    if (snapshot.empty) {
      console.log('❌ No deals found!');
      return;
    }

    const batch = db.batch();
    const newEndDate = new Date('2026-12-31');

    snapshot.forEach((doc) => {
      batch.update(doc.ref, { endDate: newEndDate });
      console.log(`✅ Updated: ${doc.data().title}`);
    });

    await batch.commit();
    console.log(`\n🎉 Updated ${snapshot.size} deals successfully!`);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

updateDealsDates()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
