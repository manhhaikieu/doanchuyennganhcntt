const express = require('express');
const router = express.Router();
const { getPool } = require('../sql_config');

// GET /api/categories - Get all categories
router.get('/', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT id, name, description, imageUrl, createdAt
      FROM Categories
      ORDER BY name
    `);
    res.json(result.recordset);
  } catch (error) {
    console.error('Error fetching categories:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/categories/:id - Get category by ID
router.get('/:id', async (req, res) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', req.params.id)
      .query(`
        SELECT id, name, description, imageUrl, createdAt
        FROM Categories
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Category not found' });
    }
    
    res.json(result.recordset[0]);
  } catch (error) {
    console.error('Error fetching category:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
