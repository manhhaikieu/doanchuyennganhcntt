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

async function deleteAllDeals() {
  console.log('🗑️  Deleting all deals...\n');

  try {
    const snapshot = await db.collection('deals').get();
    
    if (snapshot.empty) {
      console.log('✅ No deals to delete');
      return;
    }

    const batch = db.batch();
    snapshot.docs.forEach((doc) => {
      batch.delete(doc.ref);
      console.log(`❌ Deleting: ${doc.data().title}`);
    });

    await batch.commit();
    console.log(`\n🎉 Deleted ${snapshot.size} deals!`);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

deleteAllDeals()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
