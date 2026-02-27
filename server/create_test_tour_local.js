const { getPool } = require('./sql_config');

async function createTestTour() {
  try {
    const pool = await getPool();
    
    const tourId = `tour_test_${Date.now()}`;
    const itinerary = {
      day1: [
        {
          title: "Khởi hành - Golden Bridge",
          time: "08:00",
          image: "tours/file-1763488296049-195243357.jpg"
        },
        {
          title: "Tham quan Bà Nà Hills",
          time: "10:00",
          image: "tours/file-1763490551197-701140064.jpg"
        },
        {
          title: "Ăn trưa",
          time: "12:00",
          image: "tours/file-1763487120693-35821995.jpg"
        }
      ]
    };
    
    await pool.request()
      .input('id', tourId)
      .input('name', 'Test Tour - Ảnh Local từ wwwroot')
      .input('description', 'Tour test với ảnh lưu trong server/wwwroot/tours/')
      .input('destination', 'Đà Nẵng')
      .input('duration', '1 ngày')
      .input('price', 1200000)
      .input('imageUrl', 'tours/file-1763488296049-195243357.jpg')
      .input('images', JSON.stringify(['tours/file-1763488296049-195243357.jpg']))
      .input('categoryId', 'cat_day_tour')
      .input('rating', 4.8)
      .input('reviewCount', 15)
      .input('inclusions', JSON.stringify([]))
      .input('exclusions', JSON.stringify([]))
      .input('itinerary', JSON.stringify(itinerary))
      .input('maxGroupSize', 20)
      .input('difficulty', 'easy')
      .input('languages', JSON.stringify(['Tiếng Việt']))
      .input('cancellationPolicy', 'Hoàn tiền 100% nếu hủy trước 7 ngày')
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
    
    console.log('✅ Tour created successfully!');
    console.log('Tour ID:', tourId);
    console.log('Itinerary images:');
    itinerary.day1.forEach((act, i) => {
      console.log(`  [${i}] ${act.title}: ${act.image}`);
    });
    console.log('\nNow restart Flutter app and open this tour to see local images!');
    
  } catch (error) {
    console.error('Error:', error.message);
  }
  process.exit(0);
}

createTestTour();
