-- Create a test tour with local images for itinerary
INSERT INTO Tours (
  id, name, description, destination, duration, price,
  imageUrl, images, categoryId, rating, reviewCount,
  inclusions, exclusions, itinerary, maxGroupSize,
  difficulty, languages, cancellationPolicy, createdAt
)
VALUES (
  'tour_test_local_images',
  'Test Tour - Local Images',
  'Tour test với ảnh local từ wwwroot',
  'Bà Nà Hills',
  '1 ngày',
  1200000,
  'tours/file-1763479707095-971280023.jpg',
  '["tours/file-1763479707095-971280023.jpg"]',
  'cat_day_tour',
  4.7,
  0,
  '[]',
  '[]',
  '{
    "day1": [
      {
        "title": "Khởi hành",
        "time": "07:00",
        "image": "tours/file-1763479707095-971280023.jpg"
      },
      {
        "title": "Đến nơi",
        "time": "10:00",
        "image": "tours/file-1763488296049-195243357.jpg"
      }
    ]
  }',
  20,
  'easy',
  '["Tiếng Việt"]',
  'Hoàn tiền 100% nếu hủy trước 7 ngày',
  GETDATE()
);
