const express = require('express');
const router = express.Router();
const { getPool, parseJSON } = require('../sql_config');

// GET /api/lodgings - Search lodgings
router.get('/', async (req, res) => {
  try {
    const { city, location, limit = 20 } = req.query;
    const pool = await getPool();
    
    let query = `
      SELECT TOP ${parseInt(limit)}
        id, title, description, category, location, address,
        image, images, rating, reviewCount, price,
        amenities, roomTypes, phone, email, website,
        checkInTime, checkOutTime, latitude, longitude, createdAt
      FROM v_Lodgings_Firestore
      WHERE 1=1
    `;
    
    if (city) {
      query += ` AND location LIKE '%${city}%'`;
    }
    if (location) {
      query += ` AND location LIKE '%${location}%'`;
    }
    
    query += ` ORDER BY rating DESC, reviewCount DESC`;
    
    const result = await pool.request().query(query);
    
    // Parse JSON fields
    const lodgings = result.recordset.map(l => ({
      ...l,
      images: parseJSON(l.images),
      amenities: parseJSON(l.amenities),
      roomTypes: parseJSON(l.roomTypes)
    }));
    
    res.json(lodgings);
  } catch (error) {
    console.error('Error fetching lodgings:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/lodgings/:id - Get lodging details
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT id, title, description, category, location, address,
          image, images, rating, reviewCount, price,
          amenities, roomTypes, phone, email, website,
          checkInTime, checkOutTime, latitude, longitude, createdAt
        FROM v_Lodgings_Firestore
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Lodging not found' });
    }
    
    const lodging = result.recordset[0];
    lodging.images = parseJSON(lodging.images);
    lodging.amenities = parseJSON(lodging.amenities);
    lodging.roomTypes = parseJSON(lodging.roomTypes);
    
    res.json(lodging);
  } catch (error) {
    console.error('Error fetching lodging:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
