const axios = require('axios');

async function testTourAPI() {
  try {
    // Test list endpoint
    console.log('Testing GET /api/tours...');
    const listRes = await axios.get('http://localhost:4000/api/tours?limit=1');
    console.log('\nFirst tour:');
    console.log(JSON.stringify(listRes.data[0], null, 2));
    
    if (listRes.data[0]?.itinerary) {
      console.log('\nItinerary structure:');
      const itin = listRes.data[0].itinerary;
      Object.keys(itin).forEach(dayKey => {
        console.log(`\n${dayKey}:`);
        itin[dayKey].forEach((act, idx) => {
          console.log(`  [${idx}] ${act.title}`);
          console.log(`      time: ${act.time}`);
          console.log(`      image: ${act.image || 'null'}`);
        });
      });
    }
    
    // Test detail endpoint if we have an ID
    if (listRes.data[0]?.id) {
      const id = listRes.data[0].id;
      console.log(`\n\nTesting GET /api/tours/${id}...`);
      const detailRes = await axios.get(`http://localhost:4000/api/tours/${id}`);
      console.log('\nDetail itinerary:');
      if (detailRes.data.itinerary) {
        const itin = detailRes.data.itinerary;
        Object.keys(itin).forEach(dayKey => {
          console.log(`\n${dayKey}:`);
          itin[dayKey].forEach((act, idx) => {
            console.log(`  [${idx}] ${act.title}`);
            console.log(`      image: ${act.image || 'null'}`);
          });
        });
      }
    }
  } catch (error) {
    console.error('Error:', error.message);
    if (error.response) {
      console.error('Response:', error.response.data);
    }
  }
}

testTourAPI();
