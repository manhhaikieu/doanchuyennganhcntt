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

const flights = [
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN210',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: new Date('2024-12-15T06:00:00'),
    arrivalTime: new Date('2024-12-15T07:20:00'),
    duration: '1h 20m',
    price: 1500000,
    availableSeats: 45,
    class: 'Economy',
    aircraftType: 'A321',
  },
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN211',
    origin: 'Đà Nẵng',
    destination: 'Hà Nội',
    departureTime: new Date('2024-12-15T18:30:00'),
    arrivalTime: new Date('2024-12-15T19:50:00'),
    duration: '1h 20m',
    price: 1500000,
    availableSeats: 38,
    class: 'Economy',
    aircraftType: 'A321',
  },
  {
    airline: 'VietJet Air',
    flightNumber: 'VJ476',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: new Date('2024-12-15T08:45:00'),
    arrivalTime: new Date('2024-12-15T10:05:00'),
    duration: '1h 20m',
    price: 1200000,
    availableSeats: 52,
    class: 'Economy',
    aircraftType: 'A320',
  },
  {
    airline: 'Bamboo Airways',
    flightNumber: 'QH1123',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: new Date('2024-12-15T10:30:00'),
    arrivalTime: new Date('2024-12-15T11:50:00'),
    duration: '1h 20m',
    price: 1400000,
    availableSeats: 40,
    class: 'Economy',
    aircraftType: 'A320neo',
  },
  {
    airline: 'Bamboo Airways',
    flightNumber: 'QH1124',
    origin: 'Đà Nẵng',
    destination: 'Hà Nội',
    departureTime: new Date('2024-12-15T15:00:00'),
    arrivalTime: new Date('2024-12-15T16:20:00'),
    duration: '1h 20m',
    price: 1400000,
    availableSeats: 35,
    class: 'Economy',
    aircraftType: 'A320neo',
  },
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN220',
    origin: 'Hà Nội',
    destination: 'TP Hồ Chí Minh',
    departureTime: new Date('2024-12-15T07:00:00'),
    arrivalTime: new Date('2024-12-15T09:10:00'),
    duration: '2h 10m',
    price: 2200000,
    availableSeats: 60,
    class: 'Economy',
    aircraftType: 'A350',
  },
  {
    airline: 'VietJet Air',
    flightNumber: 'VJ156',
    origin: 'Đà Nẵng',
    destination: 'TP Hồ Chí Minh',
    departureTime: new Date('2024-12-15T12:30:00'),
    arrivalTime: new Date('2024-12-15T13:55:00'),
    duration: '1h 25m',
    price: 1600000,
    availableSeats: 48,
    class: 'Economy',
    aircraftType: 'A321',
  },
  {
    airline: 'Bamboo Airways',
    flightNumber: 'QH1145',
    origin: 'Hà Nội',
    destination: 'TP Hồ Chí Minh',
    departureTime: new Date('2024-12-15T14:00:00'),
    arrivalTime: new Date('2024-12-15T16:10:00'),
    duration: '2h 10m',
    price: 2000000,
    availableSeats: 42,
    class: 'Economy',
    aircraftType: 'Boeing 787',
  },
  {
    airline: 'Jetstar Pacific',
    flightNumber: 'BL380',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: new Date('2024-12-15T13:15:00'),
    arrivalTime: new Date('2024-12-15T14:35:00'),
    duration: '1h 20m',
    price: 1100000,
    availableSeats: 55,
    class: 'Economy',
    aircraftType: 'A320',
  },
];

async function seedFlights() {
  console.log('Starting to seed flights...\n');

  // Delete old flights
  const oldFlights = await db.collection('flights').get();
  const deleteBatch = db.batch();
  oldFlights.docs.forEach((doc) => {
    deleteBatch.delete(doc.ref);
  });
  await deleteBatch.commit();
  console.log(`Deleted ${oldFlights.size} old flights\n`);

  // Add new flights
  console.log('Seeding flights...');
  for (const flight of flights) {
    const docId = `${flight.airline.toLowerCase().replace(/\s+/g, '-')}-${flight.flightNumber.toLowerCase()}-${flight.origin.toLowerCase().replace(/\s+/g, '-')}-${flight.destination.toLowerCase().replace(/\s+/g, '-')}`;
    await db.collection('flights').doc(docId).set({
      ...flight,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    console.log(`Adding flight: ${flight.airline} ${flight.flightNumber} - ${flight.origin} → ${flight.destination}`);
  }

  console.log(`\n✅ Successfully seeded ${flights.length} flights!`);
}

seedFlights()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
