require('dotenv').config();
const admin = require('firebase-admin');

// Initialize Firebase Admin
const serviceAccount = require(process.env.GOOGLE_APPLICATION_CREDENTIALS);
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Categories for lodging types
const categories = [
  {
    id: 'hotel',
    name: 'Khách sạn',
    slug: 'hotel',
    icon: '🏨'
  },
  {
    id: 'homestay',
    name: 'Homestay',
    slug: 'homestay',
    icon: '🏡'
  },
  {
    id: 'motel',
    name: 'Nhà nghỉ',
    slug: 'motel',
    icon: '🏠'
  }
];

// Sample lodgings with category links
const lodgings = [
  // Hotels in Hà Nội
  {
    title: 'Khách sạn Delica Hà Nội',
    image: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800',
    rating: 4.5,
    booked: '1K+',
    price: 'đ 772.775',
    oldPrice: 'đ 880.429',
    location: 'Trung tâm thành phố',
    city: 'Hà Nội',
    category: 'hotel',
    description: 'Khách sạn Delica Hà Nội ở Phố Cổ, cách Nhà hát Lớn Hà Nội 4 phút đi bộ và Bảo tàng Lịch sử Quốc gia 700 m.',
    packages: [
      {
        name: 'Phòng tiêu chuẩn',
        desc: '1 giường đơn • Bữa sáng miễn phí',
        price: 'đ 772.775'
      },
      {
        name: 'Phòng Deluxe',
        desc: '1 giường đôi hoặc 2 giường đơn • Bữa sáng miễn phí',
        price: 'đ 1.200.593'
      },
      {
        name: 'Phòng gia đình',
        desc: 'Loại giường được sắp xếp lúc nhận phòng',
        price: 'đ 2.702.288'
      }
    ]
  },
  {
    title: 'SOJO Hotel Ga Hanoi',
    image: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
    rating: 4.7,
    booked: '800+',
    price: 'đ 1.114.397',
    oldPrice: 'đ 1.300.000',
    location: '41 Hàng Quạt, Hoàn Kiếm',
    city: 'Hà Nội',
    category: 'hotel',
    description: 'SOJO Hotel Ga Hanoi hiện đại và tiện nghi, gần ga Hà Nội.',
    packages: [
      {
        name: 'Phòng tiêu chuẩn',
        desc: '1 giường đơn • Bữa sáng miễn phí',
        price: 'đ 772.775'
      },
      {
        name: 'Phòng Deluxe',
        desc: '1 giường đôi hoặc 2 giường đơn • Bữa sáng miễn phí',
        price: 'đ 1.200.593'
      },
      {
        name: 'Phòng gia đình',
        desc: 'Loại giường được sắp xếp lúc nhận phòng',
        price: 'đ 2.702.288'
      }
    ]
  },
  {
    title: 'Hanoi La Vision Hotel',
    image: 'https://images.unsplash.com/photo-1600566752359-35792bedcfea?w=800',
    rating: 4.6,
    booked: '5K+',
    price: 'đ 653.714',
    oldPrice: 'đ 720.000',
    location: 'Trung tâm thành phố',
    city: 'Hà Nội',
    category: 'hotel',
    description: 'Hanoi La Vision Hotel tiện nghị và gần Hồ Hoàn Kiếm.',
    packages: [
      {
        name: 'Phòng tiêu chuẩn',
        desc: '1 giường đơn • Bữa sáng miễn phí',
        price: 'đ 653.714'
      },
      {
        name: 'Phòng Deluxe',
        desc: '1 giường đôi hoặc 2 giường đơn • Bữa sáng miễn phí',
        price: 'đ 950.000'
      },
      {
        name: 'Phòng gia đình',
        desc: 'Loại giường được sắp xếp lúc nhận phòng',
        price: 'đ 1.800.000'
      }
    ]
  },

  // Homestays in Hà Nội
  {
    title: 'Hanoi Cozy Homestay',
    image: 'https://images.unsplash.com/photo-1560448205-37995677975e?w=800',
    rating: 4.8,
    booked: '300+',
    price: 'đ 450.000',
    oldPrice: 'đ 550.000',
    location: 'Phố cổ Hà Nội',
    city: 'Hà Nội',
    category: 'homestay',
    description: 'Homestay ấm cúng với không gian truyền thống Việt Nam, gần các điểm tham quan.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Chia sẻ phòng tắm',
        price: 'đ 450.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 650.000'
      }
    ]
  },
  {
    title: 'Old Quarter Family Homestay',
    image: 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?w=800',
    rating: 4.9,
    booked: '250+',
    price: 'đ 380.000',
    oldPrice: null,
    location: 'Phố cổ',
    city: 'Hà Nội',
    category: 'homestay',
    description: 'Trải nghiệm sống như người địa phương tại trung tâm phố cổ.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Chia sẻ phòng tắm',
        price: 'đ 380.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 550.000'
      },
      {
        name: 'Phòng gia đình',
        desc: '2 giường đôi • Phòng tắm riêng',
        price: 'đ 900.000'
      }
    ]
  },
  {
    title: 'West Lake View Homestay',
    image: 'https://images.unsplash.com/photo-1600047509840-a98f7f9e6ec4?w=800',
    rating: 4.7,
    booked: '400+',
    price: 'đ 520.000',
    oldPrice: 'đ 600.000',
    location: 'Bờ Hồ Tây',
    city: 'Hà Nội',
    category: 'homestay',
    description: 'Homestay view hồ Tây tuyệt đẹp, yên tĩnh và thư giãn.'
  },

  // Motels (Nhà nghỉ) in Hà Nội
  {
    title: 'Hanoi Budget Motel',
    image: 'https://images.unsplash.com/photo-1590490359683-17227b026c97?w=800',
    rating: 4.2,
    booked: '600+',
    price: 'đ 250.000',
    oldPrice: null,
    location: 'Gần bến xe Giáp Bát',
    city: 'Hà Nội',
    category: 'motel',
    description: 'Nhà nghỉ giá rẻ, sạch sẽ, phù hợp cho du khách tiết kiệm.'
  },
  {
    title: 'City Center Motel',
    image: 'https://images.unsplash.com/photo-1582719478181-c89e2224f283?w=800',
    rating: 4.4,
    booked: '450+',
    price: 'đ 320.000',
    oldPrice: 'đ 380.000',
    location: 'Trung tâm thành phố',
    city: 'Hà Nội',
    category: 'motel',
    description: 'Nhà nghỉ tiện lợi ngay trung tâm, di chuyển dễ dàng.'
  },
  {
    title: 'Express Inn Hanoi',
    image: 'https://images.unsplash.com/photo-1551776235-dde6d4829808?w=800',
    rating: 4.3,
    booked: '700+',
    price: 'đ 280.000',
    oldPrice: null,
    location: 'Khu vực ga Hà Nội',
    city: 'Hà Nội',
    category: 'motel',
    description: 'Nhà nghỉ gần ga tàu, thuận tiện cho du khách đi tàu.'
  },

  // Hotels in Đà Nẵng
  {
    title: 'Danang Luxury Beach Resort',
    image: 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800',
    rating: 4.9,
    booked: '2K+',
    price: 'đ 1.850.000',
    oldPrice: 'đ 2.200.000',
    location: 'Bãi biển Mỹ Khê',
    city: 'Đà Nẵng',
    category: 'hotel',
    description: 'Resort cao cấp bên bờ biển Mỹ Khê nổi tiếng.'
  },
  {
    title: 'Fusion Suites Da Nang Beach',
    image: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800',
    rating: 4.8,
    booked: '1.5K+',
    price: 'đ 1.420.000',
    oldPrice: null,
    location: 'Bãi biển Mỹ Khê',
    city: 'Đà Nẵng',
    category: 'hotel',
    description: 'Khách sạn hiện đại với dịch vụ spa miễn phí và ẩm thực tuyệt vời.'
  },

  // Homestays in Đà Nẵng
  {
    title: 'Beachside Homestay Danang',
    image: 'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800',
    rating: 4.6,
    booked: '380+',
    price: 'đ 480.000',
    oldPrice: 'đ 550.000',
    location: 'Gần biển Mỹ Khê',
    city: 'Đà Nẵng',
    category: 'homestay',
    description: 'Homestay gần biển, không gian thoáng mát và thân thiện.'
  },

  // Motels in Đà Nẵng
  {
    title: 'Danang Express Motel',
    image: 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=800',
    rating: 4.1,
    booked: '500+',
    price: 'đ 300.000',
    oldPrice: null,
    location: 'Trung tâm Đà Nẵng',
    city: 'Đà Nẵng',
    category: 'motel',
    description: 'Nhà nghỉ tiện lợi gần chợ Hàn và sông Hàn.'
  }
];

async function seedData() {
  try {
    console.log('Starting to seed categories and lodgings...\n');

    // Seed categories
    console.log('📂 Seeding categories...');
    const categoriesBatch = db.batch();
    categories.forEach(cat => {
      const catRef = db.collection('categories').doc(cat.id);
      categoriesBatch.set(catRef, {
        name: cat.name,
        slug: cat.slug,
        icon: cat.icon
      });
      console.log(`  ✓ ${cat.name} (${cat.slug})`);
    });
    await categoriesBatch.commit();
    console.log(`✅ Successfully seeded ${categories.length} categories!\n`);

    // Seed lodgings
    console.log('🏨 Seeding lodgings...');
    const lodgingsBatch = db.batch();
    lodgings.forEach(lodging => {
      const lodgingRef = db.collection('lodgings').doc();
      const data = { ...lodging };
      if (!data.oldPrice) delete data.oldPrice;
      lodgingsBatch.set(lodgingRef, data);
      console.log(`  ✓ ${lodging.title} (${lodging.category}) - ${lodging.city}`);
    });
    await lodgingsBatch.commit();
    console.log(`\n✅ Successfully seeded ${lodgings.length} lodgings!`);

    console.log('\n🎉 All data seeded successfully!');
    console.log('\nSummary:');
    console.log(`  • Categories: ${categories.length}`);
    console.log(`  • Lodgings: ${lodgings.length}`);
    console.log(`    - Hotels: ${lodgings.filter(l => l.category === 'hotel').length}`);
    console.log(`    - Homestays: ${lodgings.filter(l => l.category === 'homestay').length}`);
    console.log(`    - Motels: ${lodgings.filter(l => l.category === 'motel').length}`);

    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding data:', error);
    process.exit(1);
  }
}

seedData();
