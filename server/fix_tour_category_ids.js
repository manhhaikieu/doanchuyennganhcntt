require('dotenv').config();
const sql = require('mssql');
const admin = require('firebase-admin');
const serviceAccount = require('./firebase-service-account.json');

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();

const config = {
  server: 'PC\\SQLEXPRESS',
  port: 51433,
  database: process.env.SQL_DATABASE || 'smart_travel_db',
  user: process.env.SQL_USER || 'smartapp',
  password: process.env.SQL_PASSWORD || 'Strong_Passw0rd_123!',
  options: { encrypt: false, trustServerCertificate: true }
};

async function run() {
  const pool = await sql.connect(config);
  const snapshot = await db.collection('tours').get();
  let updated = 0, skipped = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const categoryId = data.categoryId || data.category || (Array.isArray(data.categories) ? data.categories[0] : null) || null;
    if (!categoryId) { skipped++; continue; }
    try {
      const res = await pool.request()
        .input('id', sql.NVarChar, doc.id)
        .input('categoryId', sql.NVarChar, categoryId)
        .query('UPDATE Tours SET categoryId = @categoryId WHERE id = @id');
      if (res.rowsAffected[0] > 0) updated++;
    } catch (e) {
      console.error(`Error updating ${doc.id}: ${e.message}`);
    }
  }

  console.log(`✅ Updated categoryId for ${updated} tours (${skipped} without category)`);
  await pool.close();
}

run().catch(err => { console.error(err); process.exit(1); });
