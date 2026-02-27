require('dotenv').config();
// Load environment variables from .env before anything else
const express = require('express');
const cors = require('cors');
const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');
const multer = require('multer');
const cloudinary = require('cloudinary').v2;
const axios = require('axios');

// Robust Firebase Admin initialization supporting explicit service account
function initFirebaseAdmin() {
  let cred;
  let projectId;
  const svcPathEnv = process.env.GOOGLE_APPLICATION_CREDENTIALS;
  if (svcPathEnv) {
    let svcPath = svcPathEnv;
    if (!path.isAbsolute(svcPath)) {
      svcPath = path.resolve(__dirname, svcPath);
    }
    if (fs.existsSync(svcPath)) {
      try {
        const json = JSON.parse(fs.readFileSync(svcPath, 'utf8'));
        cred = admin.credential.cert(json);
        projectId = json.project_id;
        console.log('[firebase-admin] Initialized with service account cert');
      } catch (e) {
        console.warn('[firebase-admin] Failed parsing service account, falling back to applicationDefault:', e.message);
      }
    } else {
      console.warn('[firebase-admin] Service account file not found at', svcPath, '→ fallback applicationDefault');
    }
  }
  if (!cred) {
    cred = admin.credential.applicationDefault();
  }
  admin.initializeApp(projectId ? { credential: cred, projectId } : { credential: cred });
}

try {
  initFirebaseAdmin();
} catch (e) {
  console.error('[firebase-admin] Fatal init error:', e.message);
}

const db = admin.firestore();
const app = express();
app.use(cors());
app.use(express.json());

// Serve static files from wwwroot
app.use('/uploads', express.static(path.join(__dirname, 'wwwroot')));

// Configure Cloudinary (optional; only used if envs are set)
cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET,
  secure: true,
});

// Configure multer for local file storage
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    const type = req.body.type || 'tours';
    const uploadPath = path.join(__dirname, 'wwwroot', type);
    cb(null, uploadPath);
  },
  filename: function (req, file, cb) {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const ext = path.extname(file.originalname);
    cb(null, file.fieldname + '-' + uniqueSuffix + ext);
  }
});

const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
  fileFilter: function (req, file, cb) {
    const allowedTypes = /jpeg|jpg|png|gif|webp/;
    const extname = allowedTypes.test(path.extname(file.originalname).toLowerCase());
    const mimetype = allowedTypes.test(file.mimetype);
    if (mimetype && extname) {
      return cb(null, true);
    } else {
      cb(new Error('Chỉ chấp nhận file ảnh (jpeg, jpg, png, gif, webp)'));
    }
  }
});

// Proxy endpoints for LocationIQ to avoid exposing the API key to clients.
// Requires env var LOCATIONIQ_API_KEY to be set on the server.
const LOCATIONIQ_KEY = process.env.LOCATIONIQ_API_KEY;

if (!LOCATIONIQ_KEY) {
  console.warn('Warning: LOCATIONIQ_API_KEY not set. Proxy endpoints will fail without it.');
}

app.get('/health', (req, res) => res.json({ status: 'ok' }));

app.get('/places', async (req, res) => {
  try {
    const snapshot = await db.collection('places').get();
    const items = snapshot.docs.map(d => ({ id: d.id, ...d.data() }));
    res.json(items);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'failed' });
  }
});

// List categories
app.get('/categories', async (req, res) => {
  try {
    const snapshot = await db.collection('categories').get();
    const items = snapshot.docs.map(d => ({ id: d.id, ...d.data() }));
    res.json(items);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'failed' });
  }
});

// List users (sample docs only - not auth users)
app.get('/users', async (req, res) => {
  try {
    const snapshot = await db.collection('users').get();
    const items = snapshot.docs.map(d => ({ id: d.id, ...d.data() }));
    res.json(items);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'failed' });
  }
});

app.post('/places', async (req, res) => {
  try {
    const data = req.body;
    const ref = await db.collection('places').add(data);
    res.json({ id: ref.id });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'failed' });
  }
});

app.post('/itineraries', async (req, res) => {
  try {
    const data = req.body;
    const ref = await db.collection('itineraries').add(data);
    res.json({ id: ref.id });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'failed' });
  }
});

// Simple seed endpoint (not recommended for prod)
app.get('/seed', async (req, res) => {
  try {
    const places = [
      { name: 'Central Park', lat: 40.785091, lng: -73.968285, category: 'park' },
      { name: 'Metropolitan Museum', lat: 40.779437, lng: -73.963244, category: 'museum' },
    ];
    const batch = db.batch();
    places.forEach((p, i) => {
      const ref = db.collection('places').doc();
      batch.set(ref, p);
    });
    await batch.commit();
    res.json({ seeded: places.length });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'seed failed' });
  }
});

// Proxy search (forward geocoding)
app.get('/proxy/location/search', async (req, res) => {
  if (!LOCATIONIQ_KEY) return res.status(500).json({ error: 'LOCATIONIQ_API_KEY not set' });
  const q = req.query.q || '';
  const limit = req.query.limit || 10;
  try {
    const url = `https://us1.locationiq.com/v1/search.php`;
    const r = await axios.get(url, { params: { key: LOCATIONIQ_KEY, q, format: 'json', limit } });
    res.json(r.data);
  } catch (err) {
    console.error('LocationIQ search error', err?.response?.data || err.message);
    res.status(500).json({ error: 'locationiq search failed' });
  }
});

// Proxy autocomplete
app.get('/proxy/location/autocomplete', async (req, res) => {
  if (!LOCATIONIQ_KEY) return res.status(500).json({ error: 'LOCATIONIQ_API_KEY not set' });
  const q = req.query.q || '';
  const limit = req.query.limit || 5;
  try {
    const url = `https://us1.locationiq.com/v1/autocomplete.php`;
    const r = await axios.get(url, { params: { key: LOCATIONIQ_KEY, q, format: 'json', limit } });
    res.json(r.data);
  } catch (err) {
    console.error('LocationIQ autocomplete error', err?.response?.data || err.message);
    res.status(500).json({ error: 'locationiq autocomplete failed' });
  }
});

// Proxy reverse geocoding
app.get('/proxy/location/reverse', async (req, res) => {
  if (!LOCATIONIQ_KEY) return res.status(500).json({ error: 'LOCATIONIQ_API_KEY not set' });
  const lat = req.query.lat;
  const lon = req.query.lon;
  if (!lat || !lon) return res.status(400).json({ error: 'lat and lon required' });
  try {
    const url = `https://us1.locationiq.com/v1/reverse.php`;
    const r = await axios.get(url, { params: { key: LOCATIONIQ_KEY, lat, lon, format: 'json' } });
    res.json(r.data);
  } catch (err) {
    console.error('LocationIQ reverse error', err?.response?.data || err.message);
    res.status(500).json({ error: 'locationiq reverse failed' });
  }
});

// SQL Server API Routes
const categoriesRouter = require('./routes/categories');
const lodgingsRouter = require('./routes/lodgings');
const toursRouter = require('./routes/tours');
const flightsRouter = require('./routes/flights');
const dealsRouter = require('./routes/deals');
const baggageRouter = require('./routes/baggage');
const tourBookingsRouter = require('./routes/tour_bookings');
const lodgingBookingsRouter = require('./routes/lodging_bookings');

app.use('/api/categories', categoriesRouter);
app.use('/api/lodgings', lodgingsRouter);
app.use('/api/tours', toursRouter);
app.use('/api/flights', flightsRouter);
app.use('/api/deals', dealsRouter);
app.use('/api/baggage-options', baggageRouter);
app.use('/api/tour-bookings', tourBookingsRouter);
app.use('/api/lodging-bookings', lodgingBookingsRouter);

// Serve admin dashboard
app.use('/admin', express.static(path.join(__dirname, '../admin')));

const PORT = process.env.PORT || 4000;
app.listen(PORT, () => console.log(`Server listening on ${PORT}`));

// Media upload to local wwwroot folder
// POST /media/upload  (multipart/form-data with field "file" and "type")
app.post('/media/upload', upload.single('file'), async (req, res) => {
  try {
    if (!req.file) return res.status(400).json({ error: 'file_required' });
    
    const type = req.body.type || 'tours';
    const relativePath = `${type}/${req.file.filename}`;
    const proto = req.headers['x-forwarded-proto'] || req.protocol || 'http';
    const host = req.headers['x-forwarded-host'] || req.headers.host || 'localhost:4000';
    const url = `${proto}://${host}/uploads/${relativePath}`;
    
    const payload = {
      url: url,
      path: relativePath,
      filename: req.file.filename,
      originalname: req.file.originalname,
      size: req.file.size,
      mimetype: req.file.mimetype
    };
    
    console.log('[Upload] File saved:', relativePath);
    return res.json(payload);
  } catch (e) {
    console.error('[Upload] Error:', e);
    res.status(500).json({ error: 'server_error', message: e.message });
  }
});
