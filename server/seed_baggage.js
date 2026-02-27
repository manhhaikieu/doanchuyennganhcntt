// Script to seed baggage options into Firestore
// Run with: node server/seed_baggage.js

const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '.env') });
const fs = require('fs');
const admin = require('firebase-admin');

// Load service account explicitly
let serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (!serviceAccountPath) {
  console.error('GOOGLE_APPLICATION_CREDENTIALS env var missing. Aborting seed.');
  process.exit(1);
}
const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf-8'));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

const baggageOptions = [
  {
    name: 'Hành lý xách tay',
    description: 'Đã bao gồm trong giá vé',
    price: 0,
    type: 'cabin',
    maxWeight: 7,
  },
  {
    name: 'Hành lý ký gửi 15kg',
    description: 'Thêm hành lý ký gửi 15kg',
    price: 297891,
    type: 'checked',
    maxWeight: 15,
  },
  {
    name: 'Hành lý ký gửi 23kg',
    description: 'Thêm hành lý ký gửi 23kg',
    price: 457200,
    type: 'checked',
    maxWeight: 23,
  },
  {
    name: 'Hành lý ký gửi 32kg',
    description: 'Thêm hành lý ký gửi 32kg',
    price: 685000,
    type: 'checked',
    maxWeight: 32,
  },
];

async function seedBaggageOptions() {
  console.log('🧳 Seeding baggage options...');

  for (const baggage of baggageOptions) {
    try {
      await db.collection('baggage_options').add(baggage);
      console.log(`✅ Added: ${baggage.name}`);
    } catch (error) {
      console.error(`❌ Error adding ${baggage.name}:`, error);
    }
  }

  console.log('✨ Baggage seeding completed!');
  process.exit(0);
}

seedBaggageOptions();
