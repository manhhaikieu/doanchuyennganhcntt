const { getPool } = require('./sql_config');

// Extract location from title
function extractLocation(title) {
  let location = title.replace(/^Tour\s+/i, '');
  const match = location.match(/^([^-–—]+)/);
  if (match) {
    location = match[1].trim();
  }
  return location;
}

// Calculate duration from itinerary
function calculateDuration(itineraryJson) {
  if (!itineraryJson) return null;
  
  try {
    const itinerary = JSON.parse(itineraryJson);
    const days = Object.keys(itinerary).filter(k => k.startsWith('day')).length;
    if (days === 0) return null;
    if (days === 1) return '1 ngày';
    const nights = days - 1;
    return `${days}N${nights}Đ`;
  } catch (e) {
    return null;
  }
}

async function updateToursLocationDuration() {
  try {
    const pool = await getPool();
    
    console.log('Fetching tours from SQL Server...');
    const result = await pool.request().query(`
      SELECT id, name, itinerary, destination, duration 
      FROM Tours
    `);
    
    console.log(`Found ${result.recordset.length} tours\n`);
    
    let updated = 0;
    
    for (const tour of result.recordset) {
      const updates = [];
      const params = [];
      
      // Update destination if NULL
      if (!tour.destination) {
        const location = extractLocation(tour.name || '');
        updates.push('destination = @destination');
        params.push({ name: 'destination', value: location });
        console.log(`  ${tour.id}: destination = "${location}"`);
      }
      
      // Update duration if NULL
      if (!tour.duration) {
        const duration = calculateDuration(tour.itinerary);
        if (duration) {
          updates.push('duration = @duration');
          params.push({ name: 'duration', value: duration });
          console.log(`  ${tour.id}: duration = "${duration}"`);
        }
      }
      
      if (updates.length > 0) {
        let query = `UPDATE Tours SET ${updates.join(', ')} WHERE id = @id`;
        
        const request = pool.request().input('id', tour.id);
        for (const param of params) {
          request.input(param.name, param.value);
        }
        
        await request.query(query);
        updated++;
        console.log(`✓ Updated: ${tour.name}\n`);
      }
    }
    
    console.log(`✅ Done! Updated ${updated} tours`);
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

updateToursLocationDuration();
