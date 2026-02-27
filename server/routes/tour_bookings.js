const express = require('express');
const router = express.Router();
const { getPool } = require('../sql_config');

// GET /api/tour-bookings - List all tour bookings (admin)
router.get('/', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT 
        tb.id,
        tb.userId,
        tb.tourId,
        tb.tourDate AS startDate,
        tb.numberOfPeople AS numberOfGuests,
        tb.totalPrice,
        tb.status,
        tb.paymentStatus,
        tb.participantDetails,
        tb.createdAt,
        t.name AS tourTitle,
        t.imageUrl AS tourImage
      FROM TourBookings tb
      LEFT JOIN Tours t ON tb.tourId = t.id
      ORDER BY tb.createdAt DESC
    `);

    const bookings = result.recordset.map(b => {
      let participant = {};
      try { participant = JSON.parse(b.participantDetails || '{}'); } catch(e) {}

      let formattedDate = '';
      if (b.startDate) {
        const d = new Date(b.startDate);
        formattedDate = `${String(d.getDate()).padStart(2,'0')}/${String(d.getMonth()+1).padStart(2,'0')}/${d.getFullYear()}`;
      }

      return {
        id: b.id,
        userId: b.userId,
        tourId: b.tourId,
        tourTitle: b.tourTitle,
        tourImage: b.tourImage,
        startDate: formattedDate,
        numberOfGuests: b.numberOfGuests,
        guestName: participant.name,
        guestEmail: participant.email,
        guestPhone: participant.phone,
        totalPrice: b.totalPrice,
        status: b.status,
        paymentStatus: b.paymentStatus,
        createdAt: b.createdAt
      };
    });

    res.json(bookings);
  } catch (error) {
    console.error('Error listing tour bookings:', error);
    res.status(500).json({ error: error.message });
  }
});

// POST /api/tour-bookings - Create new tour booking
router.post('/', async (req, res) => {
  try {
    const {
      userId,
      tourId,
      tourTitle,
      tourImage,
      startDate,
      numberOfGuests,
      guestName,
      guestEmail,
      guestPhone,
      totalPrice,
      status,
      paymentStatus
    } = req.body;

    // Validate required fields
    if (!userId || !tourId || !startDate || !guestName || !guestEmail) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    const pool = await getPool();
    
    // Generate unique ID
    const bookingId = `tb_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    // Parse startDate from dd/MM/yyyy to Date
    let tourDate = new Date();
    if (startDate) {
      const parts = startDate.split('/');
      if (parts.length === 3) {
        tourDate = new Date(parts[2], parts[1] - 1, parts[0]);
      }
    }
    
    const participantDetails = JSON.stringify({
      name: guestName,
      email: guestEmail,
      phone: guestPhone
    });

    const result = await pool.request()
      .input('id', bookingId)
      .input('userId', userId)
      .input('tourId', tourId)
      .input('bookingDate', new Date())
      .input('tourDate', tourDate)
      .input('numberOfPeople', numberOfGuests || 1)
      .input('totalPrice', totalPrice)
      .input('status', status || 'pending')
      .input('paymentStatus', 'unpaid')
      .input('participantDetails', participantDetails)
      .input('createdAt', new Date())
      .query(`
        INSERT INTO TourBookings (
          id, userId, tourId, bookingDate, tourDate,
          numberOfPeople, totalPrice, status, paymentStatus,
          participantDetails, createdAt
        )
        VALUES (
          @id, @userId, @tourId, @bookingDate, @tourDate,
          @numberOfPeople, @totalPrice, @status, @paymentStatus,
          @participantDetails, @createdAt
        )
      `);

    res.status(201).json({
      id: bookingId,
      userId,
      tourId,
      tourTitle,
      tourImage,
      startDate,
      numberOfGuests,
      guestName,
      guestEmail,
      guestPhone,
      totalPrice,
      status: status || 'pending',
      paymentStatus,
      createdAt: new Date().toISOString()
    });
  } catch (error) {
    console.error('Error creating tour booking:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/tour-bookings/user/:userId - Get user's tour bookings
// Simplified: always show bookings; paymentStatus no longer used for filtering
router.get('/user/:userId', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('userId', req.params.userId)
      .query(`
        SELECT 
          tb.id,
          tb.userId,
          tb.tourId,
          tb.tourDate as startDate,
          tb.numberOfPeople as numberOfGuests,
          tb.totalPrice,
          tb.status,
          tb.paymentStatus,
          tb.paymentStatus,
          tb.participantDetails,
          tb.createdAt,
          t.name as tourTitle,
          t.imageUrl as tourImage
        FROM TourBookings tb
        LEFT JOIN Tours t ON tb.tourId = t.id
        WHERE tb.userId = @userId
          -- no pending filter
        ORDER BY tb.createdAt DESC
      `);

    const bookings = result.recordset.map(b => {
      let participant = {};
      try {
        participant = JSON.parse(b.participantDetails || '{}');
      } catch (e) {}

      // Format startDate back to dd/MM/yyyy
      let formattedDate = '';
      if (b.startDate) {
        const d = new Date(b.startDate);
        formattedDate = `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}/${d.getFullYear()}`;
      }

      return {
        id: b.id,
        userId: b.userId,
        tourId: b.tourId,
        tourTitle: b.tourTitle,
        tourImage: b.tourImage,
        startDate: formattedDate,
        numberOfGuests: b.numberOfGuests,
        guestName: participant.name,
        guestEmail: participant.email,
        guestPhone: participant.phone,
        totalPrice: b.totalPrice,
        status: b.status,
        paymentStatus: b.paymentStatus, // retained for compatibility
        paymentStatus: b.paymentStatus,
        createdAt: b.createdAt
      };
    });

    res.json(bookings);
  } catch (error) {
    console.error('Error fetching tour bookings:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/tour-bookings/:id - Get booking details
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT 
          tb.*,
          t.name as tourTitle,
          t.imageUrl as tourImage
        FROM TourBookings tb
        LEFT JOIN Tours t ON tb.tourId = t.id
        WHERE tb.id = @id
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Booking not found' });
    }

    const b = result.recordset[0];
    let participant = {};
    try {
      participant = JSON.parse(b.participantDetails || '{}');
    } catch (e) {}

    // Format startDate back to dd/MM/yyyy
    let formattedDate = '';
    if (b.tourDate) {
      const d = new Date(b.tourDate);
      formattedDate = `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}/${d.getFullYear()}`;
    }

    const booking = {
      id: b.id,
      userId: b.userId,
      tourId: b.tourId,
      tourTitle: b.tourTitle,
      tourImage: b.tourImage,
      startDate: formattedDate,
      numberOfGuests: b.numberOfPeople,
      guestName: participant.name,
      guestEmail: participant.email,
      guestPhone: participant.phone,
      totalPrice: b.totalPrice,
      status: b.status,
      paymentStatus: b.paymentStatus,
      paymentStatus: b.paymentStatus,
      createdAt: b.createdAt
    };

    res.json(booking);
  } catch (error) {
    console.error('Error fetching booking:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
