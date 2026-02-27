const admin = require('firebase-admin');
const sql = require('mssql');
require('dotenv').config();

// Khởi tạo Firebase Admin
const serviceAccount = require('./firebase-service-account.json');
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Cấu hình SQL Server
const isWindowsAuth = (process.env.SQL_AUTH || '').toLowerCase() === 'windows';
const rawServer = process.env.SQL_SERVER || 'localhost';
const portEnv = process.env.SQL_PORT ? parseInt(process.env.SQL_PORT, 10) : undefined;
const hasInstance = rawServer.includes('\\');
const [serverHost, instanceName] = hasInstance ? rawServer.split('\\') : [rawServer, undefined];

const sqlConfig = isWindowsAuth
  ? {
      server: serverHost,
      database: process.env.SQL_DATABASE,
      driver: 'msnodesqlv8',
      options: {
        trustedConnection: true,
        trustServerCertificate: process.env.SQL_TRUST_SERVER_CERTIFICATE === 'true',
        ...(instanceName ? { instanceName } : {})
      }
    }
  : {
      user: process.env.SQL_USER,
      password: process.env.SQL_PASSWORD,
      server: serverHost,
      database: process.env.SQL_DATABASE,
      options: {
        encrypt: process.env.SQL_ENCRYPT === 'true',
        trustServerCertificate: process.env.SQL_TRUST_SERVER_CERTIFICATE === 'true',
        ...(portEnv ? { port: portEnv } : {}),
        ...(!portEnv && instanceName ? { instanceName } : {})
      }
    };

// Helper function để convert Firestore Timestamp sang Date
function convertTimestamp(timestamp) {
  if (!timestamp) return null;
  if (timestamp._seconds) {
    return new Date(timestamp._seconds * 1000);
  }
  if (timestamp.toDate) {
    return timestamp.toDate();
  }
  return timestamp;
}

// Helper function để convert array thành JSON string
function toJSON(data) {
  return data ? JSON.stringify(data) : null;
}

async function migrateCategories() {
  console.log('Migrating categories...');
  const snapshot = await db.collection('categories').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO Categories (id, name, description, imageUrl, createdAt)
        VALUES (
          ${doc.id},
          ${data.name || null},
          ${data.description || null},
          ${data.imageUrl || null},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating category ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} categories`);
}

async function migrateUsers() {
  console.log('Migrating users...');
  const snapshot = await db.collection('users').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO Users (
          id, email, displayName, photoURL, phoneNumber, 
          bio, preferences, createdAt, updatedAt
        )
        VALUES (
          ${doc.id},
          ${data.email || null},
          ${data.displayName || null},
          ${data.photoURL || null},
          ${data.phoneNumber || null},
          ${data.bio || null},
          ${toJSON(data.preferences)},
          ${convertTimestamp(data.createdAt)},
          ${convertTimestamp(data.updatedAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating user ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} users`);
}

async function migratePlaces() {
  console.log('Migrating places...');
  const snapshot = await db.collection('places').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO Places (
          id, name, description, categoryId, location, 
          address, imageUrl, rating, reviewCount, price,
          openingHours, website, phone, tags, createdAt
        )
        VALUES (
            ${(data.categoryId || data.category) || null},
          ${data.name || null},
          ${data.description || null},
          ${data.categoryId || null},
          ${data.location || null},
          ${data.address || null},
          ${data.imageUrl || null},
          ${data.rating || null},
          ${data.reviewCount || 0},
          ${data.price || null},
          ${data.openingHours || null},
          ${data.website || null},
          ${data.phone || null},
          ${toJSON(data.tags)},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating place ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} places`);
}

async function migrateLodgings() {
  console.log('Migrating lodgings...');
  const snapshot = await db.collection('lodgings').get();
  let count = 0;
  let skipped = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    
    // Map Firestore 'title' field to SQL 'name' field
    const name = data.name || data.title;
    
    // Skip if missing required name field
    if (!name) {
      console.log(`Skipping lodging ${doc.id}: missing required name field`);
      skipped++;
      continue;
    }
    
    try {
      await sql.query`
        INSERT INTO Lodgings (
          id, name, description, categoryId, location,
          address, imageUrl, images, rating, reviewCount,
          pricePerNight, amenities, roomTypes, phone,
          email, website, checkInTime, checkOutTime,
          latitude, longitude, createdAt
        )
        VALUES (
          ${doc.id},
          ${name},
          ${data.description || null},
          ${(data.categoryId || data.category || (Array.isArray(data.categories) ? data.categories[0] : null)) || null},
          ${data.location || null},
          ${data.address || null},
          ${data.imageUrl || data.image || null},
          ${toJSON(data.images)},
          ${data.rating || null},
          ${data.reviewCount || 0},
          ${data.pricePerNight || null},
          ${toJSON(data.amenities)},
          ${toJSON(data.roomTypes || data.packages)},
          ${data.phone || null},
          ${data.email || null},
          ${data.website || null},
          ${data.checkInTime || null},
          ${data.checkOutTime || null},
          ${data.latitude || null},
          ${data.longitude || null},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating lodging ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} lodgings${skipped > 0 ? ` (skipped ${skipped} with missing data)` : ''}`);
}

async function migrateTours() {
  console.log('Migrating tours...');
  const snapshot = await db.collection('tours').get();
  let count = 0;
  let skipped = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    
    // Map Firestore 'title' field to SQL 'name' field
    const name = data.name || data.title;
    
    // Skip if missing required name field
    if (!name) {
      console.log(`Skipping tour ${doc.id}: missing required name field`);
      skipped++;
      continue;
    }
    
    // Parse price from string format (e.g., "đ 1.150.000") to numeric
    let priceNumeric = null;
    if (data.price) {
      if (typeof data.price === 'number') {
        priceNumeric = data.price;
      } else if (typeof data.price === 'string') {
        // Extract numbers from price string
        const priceStr = data.price.replace(/[^\d]/g, '');
        priceNumeric = priceStr ? parseInt(priceStr) : null;
      }
    }
    
    try {
      await sql.query`
        INSERT INTO Tours (
          id, name, description, destination, duration,
          price, imageUrl, images, categoryId, rating,
          reviewCount, inclusions, exclusions, itinerary,
          maxGroupSize, difficulty, languages, cancellationPolicy,
          createdAt
        )
        VALUES (
          ${doc.id},
          ${name},
          ${data.description || null},
          ${data.destination || null},
          ${data.duration || null},
          ${priceNumeric},
          ${data.imageUrl || data.image || null},
          ${toJSON(data.images)},
          ${data.categoryId || null},
          ${data.rating || null},
          ${data.reviewCount || 0},
          ${toJSON(data.inclusions)},
          ${toJSON(data.exclusions)},
          ${toJSON(data.itinerary)},
          ${data.maxGroupSize || null},
          ${data.difficulty || null},
          ${toJSON(data.languages)},
          ${data.cancellationPolicy || null},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating tour ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} tours${skipped > 0 ? ` (skipped ${skipped} with missing data)` : ''}`);
}

async function migrateFlights() {
  console.log('Migrating flights...');
  const snapshot = await db.collection('flights').get();
  let count = 0;
  let skipped = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    
    // Skip if missing required fields
    if (!data.origin || !data.destination) {
      console.log(`Skipping flight ${doc.id}: missing required origin/destination`);
      skipped++;
      continue;
    }
    
    try {
      await sql.query`
        INSERT INTO Flights (
          id, airline, flightNumber, origin, destination,
          departureTime, arrivalTime, duration, price,
          availableSeats, class, aircraftType, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.airline || null},
          ${data.flightNumber || null},
          ${data.origin},
          ${data.destination},
          ${convertTimestamp(data.departureTime)},
          ${convertTimestamp(data.arrivalTime)},
          ${data.duration || null},
          ${data.price || null},
          ${data.availableSeats || 0},
          ${data.class || null},
          ${data.aircraftType || null},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating flight ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} flights${skipped > 0 ? ` (skipped ${skipped} with missing data)` : ''}`);
}

async function migrateDeals() {
  console.log('Migrating deals...');
  const snapshot = await db.collection('deals').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO Deals (
          id, title, description, type, originalPrice,
          discountedPrice, discount, imageUrl, validFrom,
          validUntil, destination, category, featured,
          termsAndConditions, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.title || null},
          ${data.description || null},
          ${data.type || null},
          ${data.originalPrice || null},
          ${data.discountedPrice || null},
          ${data.discount || null},
          ${data.imageUrl || data.image || null},
          ${convertTimestamp(data.validFrom)},
          ${convertTimestamp(data.validUntil)},
          ${data.destination || null},
          ${data.category || null},
          ${data.featured || false},
          ${data.termsAndConditions || null},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating deal ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} deals`);
}

async function migrateLodgingDeals() {
  console.log('Migrating lodging deals...');
  const snapshot = await db.collection('lodging_deals').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO LodgingDeals (
          id, lodgingId, title, description, originalPrice,
          discountedPrice, discount, validFrom, validUntil,
          availability, minNights, maxNights, featured, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.lodgingId || null},
          ${data.title || null},
          ${data.description || null},
          ${data.originalPrice || null},
          ${data.discountedPrice || null},
          ${data.discount || null},
          ${convertTimestamp(data.validFrom)},
          ${convertTimestamp(data.validUntil)},
          ${data.availability || null},
          ${data.minNights || null},
          ${data.maxNights || null},
          ${data.featured || false},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating lodging deal ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} lodging deals`);
}

async function migrateBaggageOptions() {
  console.log('Migrating baggage options...');
  const snapshot = await db.collection('baggage_options').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO BaggageOptions (
          id, type, weight, dimensions, price,
          description, restrictions, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.type || null},
          ${(data.weight || data.maxWeight) || null},
          ${data.dimensions || null},
          ${data.price || null},
          ${data.description || null},
          ${toJSON(data.restrictions)},
          ${convertTimestamp(data.createdAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating baggage option ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} baggage options`);
}

async function migrateItineraries() {
  console.log('Migrating itineraries...');
  const snapshot = await db.collection('itineraries').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      await sql.query`
        INSERT INTO Itineraries (
          id, userId, title, description, startDate,
          endDate, destination, activities, budget,
          status, createdAt, updatedAt
        )
        VALUES (
          ${doc.id},
          ${data.userId || null},
          ${data.title || null},
          ${data.description || null},
          ${convertTimestamp(data.startDate)},
          ${convertTimestamp(data.endDate)},
          ${data.destination || null},
          ${toJSON(data.activities)},
          ${data.budget || null},
          ${data.status || null},
          ${convertTimestamp(data.createdAt)},
          ${convertTimestamp(data.updatedAt)}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating itinerary ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} itineraries`);
}

async function migrateBookings() {
  console.log('Migrating bookings (flights)...');
  const snapshot = await db.collection('bookings').get();
  let count = 0;
  let skipped = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      // Check if flightId exists in Flights table
      if (data.flightId) {
        const checkFlight = await sql.query`SELECT id FROM Flights WHERE id = ${data.flightId}`;
        if (checkFlight.recordset.length === 0) {
          console.log(`  Skipping booking ${doc.id}: flightId ${data.flightId} not found`);
          skipped++;
          continue;
        }
      }
      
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
      console.error(`Error migrating booking ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} flight bookings (${skipped} skipped)`);
  console.log(`✓ Migrated ${count} flight bookings`);
}

async function migrateLodgingBookings() {
  console.log('Migrating lodging bookings...');
  const snapshot = await db.collection('lodging_bookings').get();
  let count = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      // Parse price string "đ 4,800,000" -> 4800000
      let price = data.totalPrice;
      if (typeof price === 'string') {
        price = parseInt(price.replace(/[^0-9]/g, '')) || 0;
      }
      
      // Calculate nights
      const checkIn = convertTimestamp(data.checkInDate);
      const checkOut = convertTimestamp(data.checkOutDate);
      const nights = checkIn && checkOut ? Math.ceil((checkOut - checkIn) / (1000 * 60 * 60 * 24)) : 1;
      
      await sql.query`
        INSERT INTO LodgingBookings (
          id, userId, lodgingId, checkInDate, checkOutDate,
          numberOfNights, numberOfGuests, roomType, totalPrice,
          status, paymentStatus, guestDetails, specialRequests, createdAt
        )
        VALUES (
          ${doc.id},
          ${data.userId || null},
          ${data.lodgingId || null},
          ${checkIn},
          ${checkOut},
          ${nights},
          ${data.numberOfGuests || data.numberOfRooms || 1},
          ${data.packageName || null},
          ${price},
          ${data.status || null},
          ${data.paymentId ? 'paid' : 'pending'},
          ${toJSON({ name: data.guestName, email: data.guestEmail, phone: data.guestPhone })},
          ${data.specialRequests || null},
          ${convertTimestamp(data.createdAt) || new Date()}
        )
      `;
      count++;
    } catch (error) {
      console.error(`Error migrating lodging booking ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} lodging bookings`);
}

async function migrateTourBookings() {
  console.log('Migrating tour bookings...');
  const snapshot = await db.collection('tour_bookings').get();
  let count = 0;
  let skipped = 0;
  
  for (const doc of snapshot.docs) {
    const data = doc.data();
    try {
      // Check if tourId exists in Tours table
      if (data.tourId) {
        const checkTour = await sql.query`SELECT id FROM Tours WHERE id = ${data.tourId}`;
        if (checkTour.recordset.length === 0) {
          console.log(`  Skipping tour booking ${doc.id}: tourId ${data.tourId} not found`);
          skipped++;
          continue;
        }
      }
      
      // Parse tourDate from string "12/11/2025" to Date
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
      console.error(`Error migrating tour booking ${doc.id}:`, error.message);
    }
  }
  console.log(`✓ Migrated ${count} tour bookings (${skipped} skipped)`);
}

async function migrateData() {
  try {
    console.log('='.repeat(50));
    console.log('Starting Firestore to SQL Server Migration');
    console.log('='.repeat(50));
    
    // Kết nối SQL Server
    console.log('\nConnecting to SQL Server...');
    await sql.connect(sqlConfig);
    console.log('✓ Connected to SQL Server\n');

    // Migration theo thứ tự (để đảm bảo foreign keys)
    await migrateCategories();
    await migrateUsers();
    await migratePlaces();
    await migrateLodgings();
    await migrateTours();
    await migrateFlights();
    await migrateDeals();
    await migrateLodgingDeals();
    await migrateBaggageOptions();
    await migrateItineraries();
    await migrateBookings();
    await migrateLodgingBookings();
    await migrateTourBookings();

    console.log('\n' + '='.repeat(50));
    console.log('✓ Migration completed successfully!');
    console.log('='.repeat(50));
  } catch (error) {
    console.error('\n✗ Migration error:', error);
  } finally {
    await sql.close();
    console.log('\nSQL Server connection closed.');
    process.exit(0);
  }
}

// Chạy migration
migrateData();
