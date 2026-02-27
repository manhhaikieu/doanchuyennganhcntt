const express = require('express');
const router = express.Router();
const { getPool } = require('../sql_config');

// GET /api/baggage-options - Get all baggage options
router.get('/', async (req, res) => {
  try {
    const pool = await getPool();
    
    const result = await pool.request().query(`
      SELECT id, type, maxWeight, price, description
      FROM v_BaggageOptions_Firestore
      ORDER BY price ASC
    `);
    
    res.json(result.recordset);
  } catch (error) {
    console.error('Error fetching baggage options:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/baggage-options/:id - Get baggage option details
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT id, type, maxWeight, price, description
        FROM v_BaggageOptions_Firestore
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Baggage option not found' });
    }
    
    res.json(result.recordset[0]);
  } catch (error) {
    console.error('Error fetching baggage option:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
