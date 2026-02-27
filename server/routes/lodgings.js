const express = require('express');
const router = express.Router();
const { getPool, parseJSON } = require('../sql_config');

// GET /api/lodgings - Search lodgings
router.get('/', async (req, res) => {
  try {
    const { city, location, category, limit = 20 } = req.query;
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
    
    // Do not push raw city filter into SQL (addresses include full street + Unicode).
    // We'll filter in-memory with a derived city.
    if (location) {
      query += ` AND location LIKE '%${location}%'`;
    }
    if (category) {
      query += ` AND category = '${category}'`;
    }
    
    query += ` ORDER BY rating DESC, reviewCount DESC`;
    
    const result = await pool.request().query(query);
    
    // Helper to derive city name from location string
    const deriveCity = loc => {
      if (!loc) return '';
      const lower = loc.toLowerCase();
      if (lower.includes('hà n') || lower.includes('ha n') ) return 'Hà Nội';
      if (lower.includes('đà n') || lower.includes('da n')) return 'Đà Nẵng';
      return ''; // Unknown / other
    };

    // Parse JSON + add city field
    let lodgings = result.recordset.map(l => ({
      ...l,
      images: parseJSON(l.images),
      amenities: parseJSON(l.amenities),
      roomTypes: parseJSON(l.roomTypes),
      city: deriveCity(l.location)
    }));

    // Apply city filter in-memory if provided
    if (city) {
      lodgings = lodgings.filter(l => l.city === city);
    }
    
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
