const express = require('express');
const router = express.Router();
const { getPool, parseJSON } = require('../sql_config');

// Helper function to convert relative path to full URL
function toFullImageUrl(path, req) {
  if (!path) return '';
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return path; // Already full URL
  }
  // Build absolute URL based on the incoming request host
  // Works for both admin on localhost and Android emulator (10.0.2.2)
  const forwardedProto = req?.headers?.['x-forwarded-proto'];
  const protocol = forwardedProto || req?.protocol || 'http';
  const host = (req?.headers?.['x-forwarded-host'] || req?.headers?.host || 'localhost:4000');
  const cleanPath = String(path).replace(/^\/?uploads\/?/i, '');
  return `${protocol}://${host}/uploads/${cleanPath}`;
}

// Normalize itinerary: convert each activity.image to full URL if relative
function normalizeItinerary(rawItinerary, req) {
  if (!rawItinerary || typeof rawItinerary !== 'object') return rawItinerary;
  const out = {};
  Object.keys(rawItinerary).forEach(dayKey => {
    const acts = rawItinerary[dayKey];
    if (Array.isArray(acts)) {
      out[dayKey] = acts.map(a => {
        if (!a || typeof a !== 'object') return a;
        const img = a.image ? toFullImageUrl(a.image, req) : null;
        return { ...a, image: img };
      });
    } else {
      out[dayKey] = acts;
    }
  });
  return out;
}

// GET /api/tours - Get tours
router.get('/', async (req, res) => {
  try {
    const { type, limit = 20 } = req.query;
    const pool = await getPool();
    
    let query = `
      SELECT TOP ${parseInt(limit)}
        id, name as title, description, destination, duration, price,
        imageUrl as image, images, categoryId as category, rating, reviewCount,
        inclusions, exclusions, itinerary, maxGroupSize,
        difficulty, languages, cancellationPolicy, createdAt
      FROM Tours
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
    
    // Parse JSON fields and convert image paths to full URLs
    const tours = result.recordset.map(t => {
      const imageArray = parseJSON(t.images) || [];
      return {
        ...t,
        image: imageArray.length > 0 ? toFullImageUrl(imageArray[0], req) : toFullImageUrl(t.image, req), // Prioritize images array
        images: imageArray.map(img => toFullImageUrl(img, req)),
        inclusions: parseJSON(t.inclusions),
        exclusions: parseJSON(t.exclusions),
        itinerary: normalizeItinerary(parseJSON(t.itinerary), req),
        languages: parseJSON(t.languages)
      };
    });
    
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
        SELECT id, name as title, description, destination, duration, price,
          imageUrl as image, images, categoryId as category, rating, reviewCount,
          inclusions, exclusions, itinerary, maxGroupSize,
          difficulty, languages, cancellationPolicy, createdAt
        FROM Tours
        WHERE id = @id
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Tour not found' });
    }
    
    const tour = result.recordset[0];
    const imageArray = parseJSON(tour.images) || [];
    
    tour.image = toFullImageUrl(tour.image || imageArray[0], req);
    tour.images = imageArray.map(img => toFullImageUrl(img, req));
    tour.inclusions = parseJSON(tour.inclusions);
    tour.exclusions = parseJSON(tour.exclusions);
    tour.itinerary = normalizeItinerary(parseJSON(tour.itinerary), req);
    tour.languages = parseJSON(tour.languages);
    
    res.json(tour);
  } catch (error) {
    console.error('Error fetching tour:', error);
    res.status(500).json({ error: error.message });
  }
});

// POST /api/tours - Create new tour
router.post('/', async (req, res) => {
  try {
    const {
      name,
      description,
      destination,
      duration,
      price,
      categoryId,
      imageUrl,
      images,
      inclusions,
      exclusions,
      itinerary,
      maxGroupSize,
      difficulty,
      languages,
      cancellationPolicy,
      rating,
      reviewCount
    } = req.body;

    // Generate ID
    const id = `tour_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;

    // Debug logging to verify itinerary day image paths coming from client
    try {
      console.log('[Tours POST] Received itinerary raw:', JSON.stringify(itinerary));
      if (itinerary && typeof itinerary === 'object') {
        Object.keys(itinerary).forEach(dayKey => {
          const dayEntries = itinerary[dayKey];
          if (Array.isArray(dayEntries)) {
            dayEntries.forEach((entry, idx) => {
              console.log(`[Tours POST] ${dayKey}[${idx}] title=${entry.title} time=${entry.time} image=${entry.image}`);
            });
          }
        });
      }
    } catch (e) {
      console.warn('[Tours POST] Failed to log itinerary:', e.message);
    }

    const pool = await getPool();
    
    // Insert tour
    await pool.request()
      .input('id', id)
      .input('name', name)
      .input('description', description || '')
      .input('destination', destination || '')
      .input('duration', duration || '')
      .input('price', price)
      .input('imageUrl', imageUrl || '')
      .input('images', JSON.stringify(images || []))
      .input('categoryId', categoryId || 'cat_day_tour')
      .input('rating', rating || 4.5)
      .input('reviewCount', reviewCount || 0)
      .input('inclusions', JSON.stringify(inclusions || []))
      .input('exclusions', JSON.stringify(exclusions || []))
      .input('itinerary', JSON.stringify(itinerary || {}))
      .input('maxGroupSize', maxGroupSize || 20)
      .input('difficulty', difficulty || 'easy')
      .input('languages', JSON.stringify(languages || ['Tiếng Việt']))
      .input('cancellationPolicy', cancellationPolicy || 'Hoàn tiền 100% nếu hủy trước 7 ngày')
      .query(`
        INSERT INTO Tours (
          id, name, description, destination, duration, price,
          imageUrl, images, categoryId, rating, reviewCount,
          inclusions, exclusions, itinerary, maxGroupSize,
          difficulty, languages, cancellationPolicy, createdAt
        ) VALUES (
          @id, @name, @description, @destination, @duration, @price,
          @imageUrl, @images, @categoryId, @rating, @reviewCount,
          @inclusions, @exclusions, @itinerary, @maxGroupSize,
          @difficulty, @languages, @cancellationPolicy, GETDATE()
        )
      `);

    res.status(201).json({ 
      id,
      message: 'Tour created successfully'
    });

  } catch (error) {
    console.error('Error creating tour:', error);
    res.status(500).json({ error: error.message });
  }
});

// PUT /api/tours/:id - Update tour
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const {
      name,
      description,
      destination,
      duration,
      price,
      categoryId,
      imageUrl,
      images,
      inclusions,
      exclusions,
      itinerary,
      maxGroupSize,
      difficulty,
      languages,
      cancellationPolicy,
      rating,
      reviewCount
    } = req.body;

    const pool = await getPool();
    
    await pool.request()
      .input('id', id)
      .input('name', name)
      .input('description', description)
      .input('destination', destination)
      .input('duration', duration)
      .input('price', price)
      .input('imageUrl', imageUrl)
      .input('images', JSON.stringify(images || []))
      .input('categoryId', categoryId)
      .input('rating', rating)
      .input('reviewCount', reviewCount)
      .input('inclusions', JSON.stringify(inclusions || []))
      .input('exclusions', JSON.stringify(exclusions || []))
      .input('itinerary', JSON.stringify(itinerary || {}))
      .input('maxGroupSize', maxGroupSize)
      .input('difficulty', difficulty)
      .input('languages', JSON.stringify(languages || []))
      .input('cancellationPolicy', cancellationPolicy)
      .query(`
        UPDATE Tours SET
          name = @name,
          description = @description,
          destination = @destination,
          duration = @duration,
          price = @price,
          imageUrl = @imageUrl,
          images = @images,
          categoryId = @categoryId,
          rating = @rating,
          reviewCount = @reviewCount,
          inclusions = @inclusions,
          exclusions = @exclusions,
          itinerary = @itinerary,
          maxGroupSize = @maxGroupSize,
          difficulty = @difficulty,
          languages = @languages,
          cancellationPolicy = @cancellationPolicy
        WHERE id = @id
      `);

    res.json({ message: 'Tour updated successfully' });

  } catch (error) {
    console.error('Error updating tour:', error);
    res.status(500).json({ error: error.message });
  }
});

// DELETE /api/tours/:id - Delete tour
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const pool = await getPool();
    
    await pool.request()
      .input('id', id)
      .query('DELETE FROM Tours WHERE id = @id');

    res.json({ message: 'Tour deleted successfully' });

  } catch (error) {
    console.error('Error deleting tour:', error);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
