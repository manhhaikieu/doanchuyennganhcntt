require('dotenv').config();
const admin = require('firebase-admin');

// Initialize Firebase Admin
const serviceAccount = require(process.env.GOOGLE_APPLICATION_CREDENTIALS);
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function deleteLodgingDeals() {
  try {
    console.log('Deleting all lodging deals...');
    
    const snapshot = await db.collection('lodging_deals').get();
    const batch = db.batch();
    
    snapshot.docs.forEach(doc => {
      batch.delete(doc.ref);
      console.log(`Deleting: ${doc.data().title}`);
    });
    
    await batch.commit();
    console.log(`\n✅ Successfully deleted ${snapshot.size} lodging deals!`);
    process.exit(0);
  } catch (error) {
    console.error('Error deleting lodging deals:', error);
    process.exit(1);
  }
}

deleteLodgingDeals();
