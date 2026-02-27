const express = require('express');
const router = express.Router();
const { getPool } = require('../sql_config');

// POST /api/lodging-bookings - Create new lodging booking
router.post('/', async (req, res) => {
  try {
    const {
      userId,
      lodgingId,
      lodgingTitle,
      lodgingImage,
      packageName,
      packageDesc,
      packagePrice,
      guestName,
      guestEmail,
      guestPhone,
      checkInDate,
      checkOutDate,
      numberOfGuests,
      numberOfRooms,
      totalPrice,
      status
    } = req.body;

    // Validate required fields
    if (!userId || !lodgingId || !guestName || !guestEmail || !checkInDate || !checkOutDate) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    const pool = await getPool();
    
    // Generate unique ID
    const bookingId = `lb_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    // Parse dates from ISO string to Date
    const checkIn = new Date(checkInDate);
    const checkOut = new Date(checkOutDate);
    
    // Calculate number of nights
    const numberOfNights = Math.ceil((checkOut - checkIn) / (1000 * 60 * 60 * 24));
    
    // Parse numeric fields (in case they come as strings)
    const parsedTotalPrice = typeof totalPrice === 'string' ? parseFloat(totalPrice.replace(/[^\d.]/g, '')) : totalPrice;
    const parsedPackagePrice = typeof packagePrice === 'string' ? parseFloat(packagePrice.replace(/[^\d.]/g, '')) : packagePrice;
    const parsedNumberOfGuests = typeof numberOfGuests === 'string' ? parseInt(numberOfGuests) : numberOfGuests;
    const parsedNumberOfRooms = typeof numberOfRooms === 'string' ? parseInt(numberOfRooms) : numberOfRooms;
    
    const guestDetails = JSON.stringify({
      name: guestName,
      email: guestEmail,
      phone: guestPhone,
      packageName,
      packageDesc,
      packagePrice: parsedPackagePrice,
      numberOfRooms: parsedNumberOfRooms
    });

    await pool.request()
      .input('id', bookingId)
      .input('userId', userId)
      .input('lodgingId', lodgingId)
      .input('checkInDate', checkIn)
      .input('checkOutDate', checkOut)
      .input('numberOfNights', numberOfNights)
      .input('numberOfGuests', parsedNumberOfGuests || 1)
      .input('roomType', packageName || null)
      .input('totalPrice', parsedTotalPrice)
      .input('status', status || 'confirmed')
      .input('paymentStatus', 'paid')
      .input('guestDetails', guestDetails)
      .input('createdAt', new Date())
      .query(`
        INSERT INTO LodgingBookings (
          id, userId, lodgingId, checkInDate, checkOutDate,
          numberOfNights, numberOfGuests, roomType, totalPrice,
          status, paymentStatus, guestDetails, createdAt
        )
        VALUES (
          @id, @userId, @lodgingId, @checkInDate, @checkOutDate,
          @numberOfNights, @numberOfGuests, @roomType, @totalPrice,
          @status, @paymentStatus, @guestDetails, @createdAt
        )
      `);

    res.status(201).json({
      id: bookingId,
      userId,
      lodgingId,
      lodgingTitle,
      lodgingImage,
      packageName,
      packageDesc,
      packagePrice,
      guestName,
      guestEmail,
      guestPhone,
      checkInDate,
      checkOutDate,
      numberOfGuests,
      numberOfRooms,
      totalPrice,
      status: status || 'confirmed',
      createdAt: new Date().toISOString()
    });
  } catch (error) {
    console.error('Error creating lodging booking:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/lodging-bookings/user/:userId - Get user's lodging bookings
router.get('/user/:userId', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('userId', req.params.userId)
      .query(`
        SELECT 
          lb.*,
          l.name as lodgingTitle,
          l.imageUrl as lodgingImage
        FROM LodgingBookings lb
        LEFT JOIN Lodgings l ON lb.lodgingId = l.id
        WHERE lb.userId = @userId
        ORDER BY lb.createdAt DESC
      `);

    const bookings = result.recordset.map(b => {
      let guest = {};
      try {
        guest = JSON.parse(b.guestDetails || '{}');
      } catch (e) {}

      return {
        id: b.id,
        userId: b.userId,
        lodgingId: b.lodgingId,
        lodgingTitle: b.lodgingTitle,
        lodgingImage: b.lodgingImage,
        packageName: guest.packageName,
        packageDesc: guest.packageDesc,
        packagePrice: guest.packagePrice,
        guestName: guest.name,
        guestEmail: guest.email,
        guestPhone: guest.phone,
        checkInDate: b.checkInDate,
        checkOutDate: b.checkOutDate,
        numberOfGuests: b.numberOfGuests,
        numberOfRooms: b.numberOfRooms,
        totalPrice: b.totalPrice,
        status: b.status,
        createdAt: b.createdAt
      };
    });

    res.json(bookings);
  } catch (error) {
    console.error('Error fetching lodging bookings:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
