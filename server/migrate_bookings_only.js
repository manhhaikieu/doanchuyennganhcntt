const sql = require('mssql');
require('dotenv').config();

const config = {
  server: 'PC\\SQLEXPRESS',
  port: 51433,
  database: 'smart_travel_db',
  user: 'smartapp',
  password: 'Strong_Passw0rd_123!',
  options: {
    encrypt: false,
    trustServerCertificate: true
  }
};

const admin = require('firebase-admin');
const serviceAccount = require('./firebase-service-account.json');
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});
const db = admin.firestore();

function convertTimestamp(timestamp) {
  if (!timestamp) return null;
  if (timestamp._seconds) {
    return new Date(timestamp._seconds * 1000);
  }
  if (timestamp.toDate) {
    return timestamp.toDate();
  }
  if (typeof timestamp === 'string') {
    return new Date(timestamp);
  }
  return timestamp;
}

function toJSON(obj) {
  return obj ? JSON.stringify(obj) : null;
}

async function migrateBookingsOnly() {
  await sql.connect(config);
  
  console.log('🔄 Migrating flight bookings...');
  const bookings = await db.collection('bookings').get();
  
  // Disable FK constraint
  await sql.query`ALTER TABLE Bookings NOCHECK CONSTRAINT ALL`;
  
  let count = 0;
  for (const doc of bookings.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO Bookings (
          id, userId, flightId, bookingDate, passengerCount,
          totalPrice, status, paymentStatus, passengers,
          baggageOptions, seatSelections, contactInfo, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.userId || null},
          ${data.flightId || null},
          ${convertTimestamp(data.bookingDate)},
          ${data.passengers ? data.passengers.length : 0},
          ${data.totalPrice || null},
          ${data.status || null},
          ${data.paymentId ? 'paid' : 'pending'},
          ${toJSON(data.passengers)},
          ${toJSON(data.selectedBaggage)},
          ${toJSON(data.seats)},
          ${toJSON({ email: data.email, phone: data.phone, address: data.address })},
          ${convertTimestamp(data.createdAt) || new Date()}
        )
      `;
      count++;
    } catch (error) {
      console.error(`  Error: ${doc.id} - ${error.message}`);
    }
  }
  
  // Re-enable FK constraint
  await sql.query`ALTER TABLE Bookings CHECK CONSTRAINT ALL`;
  console.log(`✅ Migrated ${count} flight bookings`);
  
  console.log('\n🔄 Migrating tour bookings...');
  const tourBookings = await db.collection('tour_bookings').get();
  
  // Disable FK constraint
  await sql.query`ALTER TABLE TourBookings NOCHECK CONSTRAINT ALL`;
  
  count = 0;
  for (const doc of tourBookings.docs) {
    const data = doc.data();
    try {
      let tourDate = null;
      if (data.startDate) {
        const parts = data.startDate.split('/');
        if (parts.length === 3) {
          tourDate = new Date(parts[2], parts[1] - 1, parts[0]);
        }
      }
      
      await sql.query`
        INSERT INTO TourBookings (
          id, userId, tourId, bookingDate, tourDate,
          numberOfPeople, totalPrice, status, paymentStatus,
          participantDetails, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.userId || null},
          ${data.tourId || null},
          ${convertTimestamp(data.createdAt) || new Date()},
          ${tourDate},
          ${data.numberOfGuests || 1},
          ${data.totalPrice || null},
          ${data.status || null},
          ${data.paymentId ? 'paid' : 'pending'},
          ${toJSON({ name: data.guestName, email: data.guestEmail, phone: data.guestPhone })},
          ${convertTimestamp(data.createdAt) || new Date()}
        )
      `;
      count++;
    } catch (error) {
      console.error(`  Error: ${doc.id} - ${error.message}`);
    }
  }
  
  // Re-enable FK constraint
  await sql.query`ALTER TABLE TourBookings CHECK CONSTRAINT ALL`;
  console.log(`✅ Migrated ${count} tour bookings`);
  
  await sql.close();
}

migrateBookingsOnly()
  .then(() => {
    console.log('\n✅ Done!');
    process.exit(0);
  })
  .catch(err => {
    console.error('❌ Error:', err);
    process.exit(1);
  });
