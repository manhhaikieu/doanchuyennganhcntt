const { getPool } = require('./sql_config');

async function migrateToursToSQL() {
  try {
    const pool = await getPool();
    
    console.log('Fetching tours from Firestore view...');
    const result = await pool.request().query(`
      SELECT id, title, description, destination, duration, price,
        image, images, category, rating, reviewCount,
        inclusions, exclusions, itinerary, maxGroupSize,
        difficulty, languages, cancellationPolicy, createdAt
      FROM v_Tours_Firestore
    `);
    
    console.log(`Found ${result.recordset.length} tours`);
    
    // Check if Tours table exists, if not create it
    console.log('\nChecking Tours table...');
    await pool.request().query(`
      IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Tours' AND xtype='U')
      BEGIN
        CREATE TABLE Tours (
          id NVARCHAR(255) PRIMARY KEY,
          title NVARCHAR(500) NOT NULL,
          description NVARCHAR(MAX),
          destination NVARCHAR(255),
          duration NVARCHAR(100),
          price DECIMAL(18,2),
          image NVARCHAR(MAX),
          images NVARCHAR(MAX),
          category NVARCHAR(255),
          rating DECIMAL(3,2),
          reviewCount INT DEFAULT 0,
          inclusions NVARCHAR(MAX),
          exclusions NVARCHAR(MAX),
          itinerary NVARCHAR(MAX),
          maxGroupSize INT,
          difficulty NVARCHAR(100),
          languages NVARCHAR(MAX),
          cancellationPolicy NVARCHAR(MAX),
          createdAt DATETIME2 DEFAULT GETDATE(),
          updatedAt DATETIME2 DEFAULT GETDATE()
        )
      END
    `);
    
    console.log('Tours table ready');
    
    // Clear existing data
    console.log('\nClearing existing tours...');
    await pool.request().query('DELETE FROM Tours');
    
    // Insert tours
    console.log('\nInserting tours...');
    let inserted = 0;
    
    for (const tour of result.recordset) {
      await pool.request()
        .input('id', tour.id)
        .input('title', tour.title)
        .input('description', tour.description)
        .input('destination', tour.destination)
        .input('duration', tour.duration)
        .input('price', tour.price)
        .input('image', tour.image)
        .input('images', tour.images)
        .input('category', tour.category)
        .input('rating', tour.rating)
        .input('reviewCount', tour.reviewCount)
        .input('inclusions', tour.inclusions)
        .input('exclusions', tour.exclusions)
        .input('itinerary', tour.itinerary)
        .input('maxGroupSize', tour.maxGroupSize)
        .input('difficulty', tour.difficulty)
        .input('languages', tour.languages)
        .input('cancellationPolicy', tour.cancellationPolicy)
        .input('createdAt', tour.createdAt || new Date())
        .query(`
          INSERT INTO Tours (
            id, title, description, destination, duration, price,
            image, images, category, rating, reviewCount,
            inclusions, exclusions, itinerary, maxGroupSize,
            difficulty, languages, cancellationPolicy, createdAt
          ) VALUES (
            @id, @title, @description, @destination, @duration, @price,
            @image, @images, @category, @rating, @reviewCount,
            @inclusions, @exclusions, @itinerary, @maxGroupSize,
            @difficulty, @languages, @cancellationPolicy, @createdAt
          )
        `);
      
      inserted++;
      console.log(`✓ Inserted: ${tour.title}`);
    }
    
    console.log(`\n✅ Migration complete!`);
    console.log(`   Total tours: ${inserted}`);
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

migrateToursToSQL();
