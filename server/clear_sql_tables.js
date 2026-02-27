const sql = require('mssql');

const config = {
  server: 'PC\\SQLEXPRESS',
  port: 51433,
  database: 'smart_travel_db',
  user: 'smartapp',
  password: 'Strong_Passw0rd_123!',
  options: {
    encrypt: false,
    trustServerCertificate: true,
  },
};

async function clearAllTables() {
  try {
    const pool = await sql.connect(config);
    
    console.log('🗑️  Clearing all tables...\n');
    
    // Delete in order to respect foreign key constraints
    await pool.request().query('DELETE FROM Itineraries');
    console.log('✓ Cleared Itineraries');
    
    await pool.request().query('DELETE FROM BaggageOptions');
    console.log('✓ Cleared BaggageOptions');
    
    await pool.request().query('DELETE FROM LodgingDeals');
    console.log('✓ Cleared LodgingDeals');
    
    await pool.request().query('DELETE FROM Deals');
    console.log('✓ Cleared Deals');
    
    await pool.request().query('DELETE FROM Flights');
    console.log('✓ Cleared Flights');
    
    await pool.request().query('DELETE FROM Tours');
    console.log('✓ Cleared Tours');
    
    await pool.request().query('DELETE FROM Lodgings');
    console.log('✓ Cleared Lodgings');
    
    await pool.request().query('DELETE FROM Places');
    console.log('✓ Cleared Places');
    
    await pool.request().query('DELETE FROM Users');
    console.log('✓ Cleared Users');
    
    await pool.request().query('DELETE FROM Categories');
    console.log('✓ Cleared Categories');
    
    console.log('\n✅ All tables cleared successfully!');
    
    await pool.close();
  } catch (err) {
    console.error('❌ Error:', err.message);
  }
}

clearAllTables();
