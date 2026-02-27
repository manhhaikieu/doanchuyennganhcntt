const { getPool } = require('./sql_config');
const admin = require('firebase-admin');

// Initialize Firebase Admin
if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(require('./firebase-service-account.json'))
  });
}

async function seedTourCategories() {
  try {
    const pool = await getPool();
    
    // 1. Get all unique categories from Firestore Tours
    const toursSnapshot = await admin.firestore().collection('tours').get();
    const allCategories = new Set();
    
    toursSnapshot.docs.forEach(doc => {
      const categories = doc.data().categories || [];
      categories.forEach(cat => allCategories.add(cat));
    });
    
    console.log('Categories found in Firestore:', Array.from(allCategories));
    
    // 2. Insert categories into SQL Categories table
    const categoryMap = {};
    
    for (const categoryName of allCategories) {
      // Check if category exists
      const existing = await pool.request()
        .input('name', categoryName)
        .query('SELECT id FROM Categories WHERE name = @name');
      
      if (existing.recordset.length > 0) {
        categoryMap[categoryName] = existing.recordset[0].id;
        console.log(`Category "${categoryName}" already exists with ID: ${categoryMap[categoryName]}`);
      } else {
        // Generate a unique ID for the category
        const categoryId = `cat_${categoryName.replace(/[^a-z0-9]/gi, '_')}`;
        
        // Insert new category
        await pool.request()
          .input('id', categoryId)
          .input('name', categoryName)
          .input('description', `${categoryName} tours`)
          .query('INSERT INTO Categories (id, name, description) VALUES (@id, @name, @description)');
        
        categoryMap[categoryName] = categoryId;
        console.log(`Inserted category "${categoryName}" with ID: ${categoryId}`);
      }
    }
    
    // 3. Update Tours table with categoryId (use first category from array)
    let updatedCount = 0;
    
    for (const doc of toursSnapshot.docs) {
      const tourData = doc.data();
      const categories = tourData.categories || [];
      
      if (categories.length > 0) {
        const firstCategory = categories[0];
        const categoryId = categoryMap[firstCategory];
        
        if (categoryId) {
          await pool.request()
            .input('id', doc.id)
            .input('categoryId', categoryId)
            .query('UPDATE Tours SET categoryId = @categoryId WHERE id = @id');
          
          updatedCount++;
        }
      }
    }
    
    console.log(`\n✅ Updated ${updatedCount} tours with categoryId`);
    console.log('Category mapping:', categoryMap);
    
    process.exit(0);
  } catch (error) {
    console.error('Error seeding tour categories:', error);
    process.exit(1);
  }
}

seedTourCategories();
