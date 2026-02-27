const http = require('http');

const options = {
  hostname: 'localhost',
  port: 4000,
  path: '/api/tours?type=hot&limit=2',
  method: 'GET'
};

const req = http.request(options, (res) => {
  let data = '';
  
  res.on('data', (chunk) => {
    data += chunk;
  });
  
  res.on('end', () => {
    try {
      const tours = JSON.parse(data);
      console.log('✅ API Response:');
      console.log(JSON.stringify(tours, null, 2));
      
      if (tours.length > 0) {
        console.log('\n📊 First tour fields:');
        console.log('Keys:', Object.keys(tours[0]));
        console.log('\nSample data:');
        console.log('- name:', tours[0].name);
        console.log('- imageUrl:', tours[0].imageUrl);
        console.log('- price:', tours[0].price);
        console.log('- rating:', tours[0].rating);
        console.log('- images:', tours[0].images);
      }
    } catch (err) {
      console.error('❌ Parse error:', err.message);
      console.log('Raw response:', data);
    }
  });
});

req.on('error', (error) => {
  console.error('❌ Request error:', error.message);
});

req.end();
