const express = require('express');
const router = express.Router();
const { getPool } = require('../sql_config');

// GET /api/flights - Search flights
router.get('/', async (req, res) => {
  try {
    const { from, to, date, limit = 20 } = req.query;
    console.log('[Flights API] Request params:', { from, to, date, limit });
    
    const pool = await getPool();
    
    let query = `
      SELECT TOP ${parseInt(limit)}
        id, airline, flightNumber, origin, destination,
        departureTime, arrivalTime, duration, price,
        availableSeats, class, aircraftType, createdAt
      FROM Flights
      WHERE 1=1
    `;
    
    if (from) {
      query += ` AND origin LIKE N'%${from}%'`;
    }
    if (to) {
      query += ` AND destination LIKE N'%${to}%'`;
    }
    if (date) {
      query += ` AND CAST(departureTime AS DATE) = '${date}'`;
    }
    
    query += ` ORDER BY departureTime`;
    
    console.log('[Flights API] Executing query:', query);
    const result = await pool.request().query(query);
    console.log('[Flights API] Found flights:', result.recordset.length);
    res.json(result.recordset);
  } catch (error) {
    console.error('Error fetching flights:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/flights/:id - Get flight details
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT id, airline, flightNumber, origin, destination,
          departureTime, arrivalTime, duration, price,
          availableSeats, class, aircraftType, createdAt
        FROM Flights
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Flight not found' });
    }
    
    res.json(result.recordset[0]);
  } catch (error) {
    console.error('Error fetching flight:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
