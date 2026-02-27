-- SQL Views to match Firestore field names (CORRECTED)
-- Run this to create views that API will query from

-- View for BaggageOptions (map weight -> maxWeight)
IF OBJECT_ID('v_BaggageOptions_Firestore', 'V') IS NOT NULL
    DROP VIEW v_BaggageOptions_Firestore;
GO

CREATE VIEW v_BaggageOptions_Firestore AS
SELECT 
    id,
    type,
    weight AS maxWeight,
    dimensions,
    price,
    description,
    restrictions,
    createdAt
FROM BaggageOptions;
GO

-- View for Lodgings (map name -> title, imageUrl -> image, categoryId -> category)
IF OBJECT_ID('v_Lodgings_Firestore', 'V') IS NOT NULL
    DROP VIEW v_Lodgings_Firestore;
GO

CREATE VIEW v_Lodgings_Firestore AS
SELECT 
    id,
    name AS title,
    description,
    categoryId AS category,
    location,
    address,
    imageUrl AS image,
    images,
    rating,
    reviewCount,
    pricePerNight AS price,
    amenities,
    roomTypes,
    phone,
    email,
    website,
    checkInTime,
    checkOutTime,
    latitude,
    longitude,
    createdAt
FROM Lodgings;
GO

-- View for Tours (map name -> title, imageUrl -> image, categoryId -> category)
IF OBJECT_ID('v_Tours_Firestore', 'V') IS NOT NULL
    DROP VIEW v_Tours_Firestore;
GO

CREATE VIEW v_Tours_Firestore AS
SELECT 
    id,
    name AS title,
    description,
    destination,
    duration,
    price,
    imageUrl AS image,
    images,
    categoryId AS category,
    rating,
    reviewCount,
    inclusions,
    exclusions,
    itinerary,
    maxGroupSize,
    difficulty,
    languages,
    cancellationPolicy,
    createdAt
FROM Tours;
GO

-- View for Flights (no mapping needed, already matches)
IF OBJECT_ID('v_Flights_Firestore', 'V') IS NOT NULL
    DROP VIEW v_Flights_Firestore;
GO

CREATE VIEW v_Flights_Firestore AS
SELECT * FROM Flights;
GO

-- View for Deals (correct field names from actual schema)
IF OBJECT_ID('v_Deals_Firestore', 'V') IS NOT NULL
    DROP VIEW v_Deals_Firestore;
GO

CREATE VIEW v_Deals_Firestore AS
SELECT 
    id,
    title,
    description,
    type,
    originalPrice AS oldPrice,
    discountedPrice AS price,
    discount,
    imageUrl AS image,
    validFrom,
    validUntil AS validTo,
    destination,
    category,
    featured,
    termsAndConditions AS terms,
    createdAt
FROM Deals;
GO

-- View for LodgingDeals (correct field names)
IF OBJECT_ID('v_LodgingDeals_Firestore', 'V') IS NOT NULL
    DROP VIEW v_LodgingDeals_Firestore;
GO

CREATE VIEW v_LodgingDeals_Firestore AS
SELECT 
    id,
    lodgingId,
    title,
    description,
    originalPrice AS oldPrice,
    discountedPrice AS price,
    discount,
    validFrom,
    validUntil AS validTo,
    availability,
    minNights,
    maxNights,
    featured,
    createdAt
FROM LodgingDeals;
GO

PRINT 'All Firestore-compatible views created successfully!';
