const express = require('express');
const router = express.Router();
const { getPool, parseJSON } = require('../sql_config');

// GET /api/tours - Get tours
router.get('/', async (req, res) => {
  try {
    const { type, limit = 20 } = req.query;
    const pool = await getPool();
    
    let query = `
      SELECT TOP ${parseInt(limit)}
        id, title, description, destination, duration, price,
        image, images, category, rating, reviewCount,
        inclusions, exclusions, itinerary, maxGroupSize,
        difficulty, languages, cancellationPolicy, createdAt
      FROM v_Tours_Firestore
      WHERE 1=1
    `;
    
    if (type === 'hot') {
      query += ` ORDER BY rating DESC, reviewCount DESC`;
    } else if (type === 'day') {
      query += ` AND duration LIKE '%1 ng_y%' OR duration LIKE '%day%'`;
      query += ` ORDER BY rating DESC`;
    } else {
      query += ` ORDER BY createdAt DESC`;
    }
    
    const result = await pool.request().query(query);
    
    // Parse JSON fields
    const tours = result.recordset.map(t => ({
      ...t,
      images: parseJSON(t.images),
      inclusions: parseJSON(t.inclusions),
      exclusions: parseJSON(t.exclusions),
      itinerary: parseJSON(t.itinerary),
      languages: parseJSON(t.languages)
    }));
    
    res.json(tours);
  } catch (error) {
    console.error('Error fetching tours:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/tours/:id - Get tour details
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT id, title, description, destination, duration, price,
          image, images, category, rating, reviewCount,
          inclusions, exclusions, itinerary, maxGroupSize,
          difficulty, languages, cancellationPolicy, createdAt
        FROM v_Tours_Firestore
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Tour not found' });
    }
    
    const tour = result.recordset[0];
    tour.images = parseJSON(tour.images);
    tour.inclusions = parseJSON(tour.inclusions);
    tour.exclusions = parseJSON(tour.exclusions);
    tour.itinerary = parseJSON(tour.itinerary);
    tour.languages = parseJSON(tour.languages);
    
    res.json(tour);
  } catch (error) {
    console.error('Error fetching tour:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
