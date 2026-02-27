const sql = require('mssql');

const config = {
  server: 'PC\\SQLEXPRESS',
  port: 51433,
  database: 'smart_travel_db',
  user: 'smartapp',
  password: 'Strong_Passw0rd_123!',
  options: {
    encrypt: false,
    trustServerCertificate: true,
  },
};

async function createBookingTables() {
  try {
    const pool = await sql.connect(config);
    
    console.log('📦 Creating booking tables...\n');
    
    // Create Bookings table
    await pool.request().query(`
      CREATE TABLE Bookings (
        id NVARCHAR(255) PRIMARY KEY,
        userId NVARCHAR(255) NOT NULL,
        flightId NVARCHAR(255),
        bookingDate DATETIME2 NOT NULL,
        departureDate DATETIME2,
        passengerCount INT DEFAULT 1,
        totalPrice DECIMAL(18,2),
        status NVARCHAR(50) DEFAULT 'pending',
        paymentStatus NVARCHAR(50) DEFAULT 'unpaid',
        passengers NVARCHAR(MAX),
        baggageOptions NVARCHAR(MAX),
        seatSelections NVARCHAR(MAX),
        contactInfo NVARCHAR(MAX),
        bookingReference NVARCHAR(50),
        createdAt DATETIME2,
        updatedAt DATETIME2,
        FOREIGN KEY (userId) REFERENCES Users(id),
        FOREIGN KEY (flightId) REFERENCES Flights(id)
      );
    `);
    console.log('✓ Created Bookings table');
    
    // Create LodgingBookings table
    await pool.request().query(`
      CREATE TABLE LodgingBookings (
        id NVARCHAR(255) PRIMARY KEY,
        userId NVARCHAR(255) NOT NULL,
        lodgingId NVARCHAR(255),
        checkInDate DATETIME2 NOT NULL,
        checkOutDate DATETIME2 NOT NULL,
        numberOfNights INT,
        numberOfGuests INT DEFAULT 1,
        roomType NVARCHAR(255),
        totalPrice DECIMAL(18,2),
        status NVARCHAR(50) DEFAULT 'pending',
        paymentStatus NVARCHAR(50) DEFAULT 'unpaid',
        guestDetails NVARCHAR(MAX),
        specialRequests NVARCHAR(MAX),
        bookingReference NVARCHAR(50),
        createdAt DATETIME2,
        updatedAt DATETIME2,
        FOREIGN KEY (userId) REFERENCES Users(id),
        FOREIGN KEY (lodgingId) REFERENCES Lodgings(id)
      );
    `);
    console.log('✓ Created LodgingBookings table');
    
    // Create TourBookings table
    await pool.request().query(`
      CREATE TABLE TourBookings (
        id NVARCHAR(255) PRIMARY KEY,
        userId NVARCHAR(255) NOT NULL,
        tourId NVARCHAR(255),
        bookingDate DATETIME2 NOT NULL,
        tourDate DATETIME2 NOT NULL,
        numberOfPeople INT DEFAULT 1,
        totalPrice DECIMAL(18,2),
        status NVARCHAR(50) DEFAULT 'pending',
        paymentStatus NVARCHAR(50) DEFAULT 'unpaid',
        participantDetails NVARCHAR(MAX),
        pickupLocation NVARCHAR(500),
        specialRequests NVARCHAR(MAX),
        bookingReference NVARCHAR(50),
        createdAt DATETIME2,
        updatedAt DATETIME2,
        FOREIGN KEY (userId) REFERENCES Users(id),
        FOREIGN KEY (tourId) REFERENCES Tours(id)
      );
    `);
    console.log('✓ Created TourBookings table');
    
    // Create indexes
    console.log('\n📊 Creating indexes...');
    await pool.request().query(`
      CREATE INDEX idx_bookings_user ON Bookings(userId);
      CREATE INDEX idx_bookings_flight ON Bookings(flightId);
      CREATE INDEX idx_bookings_status ON Bookings(status);
      CREATE INDEX idx_lodging_bookings_user ON LodgingBookings(userId);
      CREATE INDEX idx_lodging_bookings_lodging ON LodgingBookings(lodgingId);
      CREATE INDEX idx_lodging_bookings_dates ON LodgingBookings(checkInDate, checkOutDate);
      CREATE INDEX idx_tour_bookings_user ON TourBookings(userId);
      CREATE INDEX idx_tour_bookings_tour ON TourBookings(tourId);
      CREATE INDEX idx_tour_bookings_date ON TourBookings(tourDate);
    `);
    console.log('✓ Created all indexes');
    
    console.log('\n✅ All booking tables created successfully!');
    
    await pool.close();
  } catch (err) {
    console.error('❌ Error:', err.message);
  }
}

createBookingTables();
