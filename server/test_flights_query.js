const { getPool } = require('./sql_config');

async function testQuery() {
  try {
    const pool = await getPool();
    
    // Test without N prefix
    console.log('\n=== Test 1: Without N prefix ===');
    const query1 = `SELECT * FROM Flights WHERE origin LIKE '%Hà Nội%' AND destination LIKE '%Đà Nẵng%'`;
    console.log('Query:', query1);
    const result1 = await pool.request().query(query1);
    console.log('Found:', result1.recordset.length);
    
    // Test with N prefix
    console.log('\n=== Test 2: With N prefix ===');
    const query2 = `SELECT * FROM Flights WHERE origin LIKE N'%Hà Nội%' AND destination LIKE N'%Đà Nẵng%'`;
    console.log('Query:', query2);
    const result2 = await pool.request().query(query2);
    console.log('Found:', result2.recordset.length);
    
    process.exit(0);
  } catch (error) {
    console.error('Error:', error);
    process.exit(1);
  }
}

testQuery();
