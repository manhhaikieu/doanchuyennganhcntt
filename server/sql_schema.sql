-- Smart Travel App - SQL Server Schema
-- Tạo database
CREATE DATABASE smart_travel_db;
GO

USE smart_travel_db;
GO

-- Table: Categories
CREATE TABLE Categories (
    id NVARCHAR(255) PRIMARY KEY,
    name NVARCHAR(255) NOT NULL,
    description NVARCHAR(MAX),
    imageUrl NVARCHAR(1000),
    createdAt DATETIME2
);

-- Table: Users
CREATE TABLE Users (
    id NVARCHAR(255) PRIMARY KEY,
    email NVARCHAR(255) NOT NULL UNIQUE,
    displayName NVARCHAR(255),
    photoURL NVARCHAR(1000),
    phoneNumber NVARCHAR(50),
    bio NVARCHAR(MAX),
    preferences NVARCHAR(MAX), -- JSON string
    createdAt DATETIME2,
    updatedAt DATETIME2
);

-- Table: Places
CREATE TABLE Places (
    id NVARCHAR(255) PRIMARY KEY,
    name NVARCHAR(500) NOT NULL,
    description NVARCHAR(MAX),
    categoryId NVARCHAR(255),
    location NVARCHAR(500),
    address NVARCHAR(1000),
    imageUrl NVARCHAR(1000),
    rating DECIMAL(3,2),
    reviewCount INT DEFAULT 0,
    price DECIMAL(18,2),
    openingHours NVARCHAR(500),
    website NVARCHAR(1000),
    phone NVARCHAR(50),
    tags NVARCHAR(MAX), -- JSON array
    createdAt DATETIME2,
    FOREIGN KEY (categoryId) REFERENCES Categories(id)
);

-- Table: Lodgings
CREATE TABLE Lodgings (
    id NVARCHAR(255) PRIMARY KEY,
    name NVARCHAR(500) NOT NULL,
    description NVARCHAR(MAX),
    categoryId NVARCHAR(255),
    location NVARCHAR(500),
    address NVARCHAR(1000),
    imageUrl NVARCHAR(1000),
    images NVARCHAR(MAX), -- JSON array
    rating DECIMAL(3,2),
    reviewCount INT DEFAULT 0,
    pricePerNight DECIMAL(18,2),
    amenities NVARCHAR(MAX), -- JSON array
    roomTypes NVARCHAR(MAX), -- JSON array
    phone NVARCHAR(50),
    email NVARCHAR(255),
    website NVARCHAR(1000),
    checkInTime NVARCHAR(50),
    checkOutTime NVARCHAR(50),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    createdAt DATETIME2,
    FOREIGN KEY (categoryId) REFERENCES Categories(id)
);

-- Table: Tours
CREATE TABLE Tours (
    id NVARCHAR(255) PRIMARY KEY,
    name NVARCHAR(500) NOT NULL,
    description NVARCHAR(MAX),
    destination NVARCHAR(500),
    duration NVARCHAR(100),
    price DECIMAL(18,2),
    imageUrl NVARCHAR(1000),
    images NVARCHAR(MAX), -- JSON array
    categoryId NVARCHAR(255),
    rating DECIMAL(3,2),
    reviewCount INT DEFAULT 0,
    inclusions NVARCHAR(MAX), -- JSON array
    exclusions NVARCHAR(MAX), -- JSON array
    itinerary NVARCHAR(MAX), -- JSON array
    maxGroupSize INT,
    difficulty NVARCHAR(50),
    languages NVARCHAR(MAX), -- JSON array
    cancellationPolicy NVARCHAR(MAX),
    createdAt DATETIME2,
    FOREIGN KEY (categoryId) REFERENCES Categories(id)
);

-- Table: Flights
CREATE TABLE Flights (
    id NVARCHAR(255) PRIMARY KEY,
    airline NVARCHAR(255) NOT NULL,
    flightNumber NVARCHAR(50) NOT NULL,
    origin NVARCHAR(255) NOT NULL,
    destination NVARCHAR(255) NOT NULL,
    departureTime DATETIME2,
    arrivalTime DATETIME2,
    duration NVARCHAR(50),
    price DECIMAL(18,2),
    availableSeats INT DEFAULT 0,
    class NVARCHAR(50),
    aircraftType NVARCHAR(100),
    createdAt DATETIME2
);

-- Table: Deals
CREATE TABLE Deals (
    id NVARCHAR(255) PRIMARY KEY,
    title NVARCHAR(500) NOT NULL,
    description NVARCHAR(MAX),
    type NVARCHAR(100),
    originalPrice DECIMAL(18,2),
    discountedPrice DECIMAL(18,2),
    discount INT,
    imageUrl NVARCHAR(1000),
    validFrom DATETIME2,
    validUntil DATETIME2,
    destination NVARCHAR(500),
    category NVARCHAR(255),
    featured BIT DEFAULT 0,
    termsAndConditions NVARCHAR(MAX),
    createdAt DATETIME2
);

-- Table: LodgingDeals
CREATE TABLE LodgingDeals (
    id NVARCHAR(255) PRIMARY KEY,
    lodgingId NVARCHAR(255),
    title NVARCHAR(500) NOT NULL,
    description NVARCHAR(MAX),
    originalPrice DECIMAL(18,2),
    discountedPrice DECIMAL(18,2),
    discount INT,
    validFrom DATETIME2,
    validUntil DATETIME2,
    availability NVARCHAR(100),
    minNights INT,
    maxNights INT,
    featured BIT DEFAULT 0,
    createdAt DATETIME2,
    FOREIGN KEY (lodgingId) REFERENCES Lodgings(id)
);

-- Table: BaggageOptions
CREATE TABLE BaggageOptions (
    id NVARCHAR(255) PRIMARY KEY,
    type NVARCHAR(100) NOT NULL,
    weight DECIMAL(10,2),
    dimensions NVARCHAR(100),
    price DECIMAL(18,2),
    description NVARCHAR(MAX),
    restrictions NVARCHAR(MAX), -- JSON array
    createdAt DATETIME2
);

-- Table: Itineraries
CREATE TABLE Itineraries (
    id NVARCHAR(255) PRIMARY KEY,
    userId NVARCHAR(255),
    title NVARCHAR(500) NOT NULL,
    description NVARCHAR(MAX),
    startDate DATETIME2,
    endDate DATETIME2,
    destination NVARCHAR(500),
    activities NVARCHAR(MAX), -- JSON array
    budget DECIMAL(18,2),
    status NVARCHAR(50),
    createdAt DATETIME2,
    updatedAt DATETIME2,
    FOREIGN KEY (userId) REFERENCES Users(id)
);

-- Table: Bookings (Flight bookings)
CREATE TABLE Bookings (
    id NVARCHAR(255) PRIMARY KEY,
    userId NVARCHAR(255) NOT NULL,
    flightId NVARCHAR(255),
    bookingDate DATETIME2 NOT NULL,
    departureDate DATETIME2,
    passengerCount INT DEFAULT 1,
    totalPrice DECIMAL(18,2),
    status NVARCHAR(50) DEFAULT 'pending', -- pending, confirmed, cancelled
    paymentStatus NVARCHAR(50) DEFAULT 'unpaid', -- unpaid, paid, refunded
    passengers NVARCHAR(MAX), -- JSON array of passenger details
    baggageOptions NVARCHAR(MAX), -- JSON array
    seatSelections NVARCHAR(MAX), -- JSON array
    contactInfo NVARCHAR(MAX), -- JSON object
    bookingReference NVARCHAR(50),
    createdAt DATETIME2,
    updatedAt DATETIME2,
    FOREIGN KEY (userId) REFERENCES Users(id),
    FOREIGN KEY (flightId) REFERENCES Flights(id)
);

-- Table: LodgingBookings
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
    guestDetails NVARCHAR(MAX), -- JSON object
    specialRequests NVARCHAR(MAX),
    bookingReference NVARCHAR(50),
    createdAt DATETIME2,
    updatedAt DATETIME2,
    FOREIGN KEY (userId) REFERENCES Users(id),
    FOREIGN KEY (lodgingId) REFERENCES Lodgings(id)
);

-- Table: TourBookings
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
    participantDetails NVARCHAR(MAX), -- JSON array
    pickupLocation NVARCHAR(500),
    specialRequests NVARCHAR(MAX),
    bookingReference NVARCHAR(50),
    createdAt DATETIME2,
    updatedAt DATETIME2,
    FOREIGN KEY (userId) REFERENCES Users(id),
    FOREIGN KEY (tourId) REFERENCES Tours(id)
);

-- Indexes để tối ưu performance
CREATE INDEX idx_places_category ON Places(categoryId);
CREATE INDEX idx_places_location ON Places(location);
CREATE INDEX idx_lodgings_category ON Lodgings(categoryId);
CREATE INDEX idx_lodgings_location ON Lodgings(location);
CREATE INDEX idx_tours_category ON Tours(categoryId);
CREATE INDEX idx_tours_destination ON Tours(destination);
CREATE INDEX idx_deals_validUntil ON Deals(validUntil);
CREATE INDEX idx_deals_featured ON Deals(featured);
CREATE INDEX idx_lodging_deals_lodging ON LodgingDeals(lodgingId);
CREATE INDEX idx_itineraries_user ON Itineraries(userId);
CREATE INDEX idx_flights_departure ON Flights(departureTime);
CREATE INDEX idx_flights_route ON Flights(origin, destination);
CREATE INDEX idx_bookings_user ON Bookings(userId);
CREATE INDEX idx_bookings_flight ON Bookings(flightId);
CREATE INDEX idx_bookings_status ON Bookings(status);
CREATE INDEX idx_lodging_bookings_user ON LodgingBookings(userId);
CREATE INDEX idx_lodging_bookings_lodging ON LodgingBookings(lodgingId);
CREATE INDEX idx_lodging_bookings_dates ON LodgingBookings(checkInDate, checkOutDate);
CREATE INDEX idx_tour_bookings_user ON TourBookings(userId);
CREATE INDEX idx_tour_bookings_tour ON TourBookings(tourId);
CREATE INDEX idx_tour_bookings_date ON TourBookings(tourDate);

GO
