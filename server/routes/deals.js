const express = require('express');
const router = express.Router();
const { getPool } = require('../sql_config');

// GET /api/deals - Get all deals
router.get('/', async (req, res) => {
  try {
    const { featured, limit = 20 } = req.query;
    const pool = await getPool();
    
    let query = `
      SELECT TOP ${parseInt(limit)}
        id, title, description, type, originalPrice,
        discountedPrice, discount, imageUrl, validFrom,
        validUntil, destination, category, featured,
        termsAndConditions, createdAt
      FROM Deals
      WHERE validUntil >= GETDATE()
    `;
    
    if (featured === 'true') {
      query += ` AND featured = 1`;
    }
    
    query += ` ORDER BY featured DESC, discount DESC, createdAt DESC`;
    
    const result = await pool.request().query(query);
    res.json(result.recordset);
  } catch (error) {
    console.error('Error fetching deals:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/deals/:id - Get deal details
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT id, title, description, type, originalPrice,
          discountedPrice, discount, imageUrl, validFrom,
          validUntil, destination, category, featured,
          termsAndConditions, createdAt
        FROM Deals
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Deal not found' });
    }
    
    res.json(result.recordset[0]);
  } catch (error) {
    console.error('Error fetching deal:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/deals/lodging - Get lodging deals
router.get('/lodging/all', async (req, res) => {
  try {
    const { limit = 20 } = req.query;
    const pool = await getPool();
    
    const result = await pool.request().query(`
      SELECT TOP ${parseInt(limit)}
        ld.id, ld.lodgingId, ld.title, ld.description,
        ld.originalPrice, ld.discountedPrice, ld.discount,
        ld.validFrom, ld.validUntil, ld.availability,
        ld.minNights, ld.maxNights, ld.featured, ld.createdAt,
        l.name as lodgingName, l.imageUrl as lodgingImage,
        l.location, l.rating
      FROM LodgingDeals ld
      LEFT JOIN Lodgings l ON ld.lodgingId = l.id
      WHERE ld.validUntil >= GETDATE()
      ORDER BY ld.featured DESC, ld.discount DESC
    `);
    
    res.json(result.recordset);
  } catch (error) {
    console.error('Error fetching lodging deals:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
