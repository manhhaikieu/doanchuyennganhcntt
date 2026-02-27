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

// Sample lodgings with packages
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
    description: 'Homestay view hồ Tây tuyệt đẹp, yên tĩnh và thư giãn.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • View hồ',
        price: 'đ 520.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • View hồ • Ban công',
        price: 'đ 750.000'
      }
    ]
  },

  // Motels in Hà Nội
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
    description: 'Nhà nghỉ giá rẻ, sạch sẽ, phù hợp cho khách du lịch tiết kiệm.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Phòng tắm riêng',
        price: 'đ 250.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 350.000'
      }
    ]
  },
  {
    title: 'City Center Motel',
    image: 'https://images.unsplash.com/photo-1582719478181-c89e2224f283?w=800',
    rating: 4.3,
    booked: '450+',
    price: 'đ 300.000',
    oldPrice: 'đ 350.000',
    location: 'Trung tâm Hà Nội',
    city: 'Hà Nội',
    category: 'motel',
    description: 'Nhà nghỉ trung tâm, di chuyển thuận tiện đến mọi địa điểm.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Phòng tắm riêng',
        price: 'đ 300.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 400.000'
      },
      {
        name: 'Phòng gia đình',
        desc: '2 giường đơn • Phòng tắm riêng',
        price: 'đ 600.000'
      }
    ]
  },
  {
    title: 'Family Motel Hanoi',
    image: 'https://images.unsplash.com/photo-1551776235-dde6d4829808?w=800',
    rating: 4.4,
    booked: '500+',
    price: 'đ 280.000',
    oldPrice: null,
    location: 'Gần Bệnh viện Bạch Mai',
    city: 'Hà Nội',
    category: 'motel',
    description: 'Nhà nghỉ gia đình ấm áp, phù hợp cho cả gia đình.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Phòng tắm riêng',
        price: 'đ 280.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 380.000'
      },
      {
        name: 'Phòng gia đình',
        desc: '2 giường đôi • Phòng tắm riêng',
        price: 'đ 550.000'
      }
    ]
  },

  // Hotels in Đà Nẵng
  {
    title: 'Danang Beach Resort',
    image: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800',
    rating: 4.8,
    booked: '2K+',
    price: 'đ 1.500.000',
    oldPrice: 'đ 1.800.000',
    location: 'Mỹ Khê Beach',
    city: 'Đà Nẵng',
    category: 'hotel',
    description: 'Resort sang trọng bên bờ biển Mỹ Khê, view tuyệt đẹp.',
    packages: [
      {
        name: 'Phòng Standard',
        desc: '1 giường đôi • View thành phố',
        price: 'đ 1.500.000'
      },
      {
        name: 'Phòng Deluxe',
        desc: '1 giường đôi • View biển',
        price: 'đ 2.000.000'
      },
      {
        name: 'Suite',
        desc: '1 giường king • View biển • Ban công',
        price: 'đ 3.500.000'
      }
    ]
  },
  {
    title: 'Brilliant Hotel Danang',
    image: 'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800',
    rating: 4.6,
    booked: '1.5K+',
    price: 'đ 900.000',
    oldPrice: 'đ 1.100.000',
    location: 'Trung tâm Đà Nẵng',
    city: 'Đà Nẵng',
    category: 'hotel',
    description: 'Khách sạn hiện đại ngay trung tâm thành phố.',
    packages: [
      {
        name: 'Phòng Standard',
        desc: '1 giường đơn • Bữa sáng buffet',
        price: 'đ 900.000'
      },
      {
        name: 'Phòng Deluxe',
        desc: '1 giường đôi • Bữa sáng buffet',
        price: 'đ 1.200.000'
      },
      {
        name: 'Phòng Executive',
        desc: '1 giường king • Club lounge access',
        price: 'đ 1.800.000'
      }
    ]
  },

  // Homestay in Đà Nẵng
  {
    title: 'Danang Beachside Homestay',
    image: 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800',
    rating: 4.7,
    booked: '350+',
    price: 'đ 500.000',
    oldPrice: null,
    location: 'Gần biển Mỹ Khê',
    city: 'Đà Nẵng',
    category: 'homestay',
    description: 'Homestay gần biển, không gian thoáng mát và thân thiện.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Phòng tắm riêng',
        price: 'đ 500.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 700.000'
      },
      {
        name: 'Phòng gia đình',
        desc: '2 giường đôi • Phòng tắm riêng • Bếp nhỏ',
        price: 'đ 1.200.000'
      }
    ]
  },

  // Motel in Đà Nẵng
  {
    title: 'Danang Budget Inn',
    image: 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=800',
    rating: 4.1,
    booked: '400+',
    price: 'đ 300.000',
    oldPrice: null,
    location: 'Gần chợ Hàn',
    city: 'Đà Nẵng',
    category: 'motel',
    description: 'Nhà nghỉ tiện nghi, vị trí thuận tiện gần chợ và biển.',
    packages: [
      {
        name: 'Phòng đơn',
        desc: '1 giường đơn • Phòng tắm riêng',
        price: 'đ 300.000'
      },
      {
        name: 'Phòng đôi',
        desc: '1 giường đôi • Phòng tắm riêng',
        price: 'đ 450.000'
      }
    ]
  }
];

async function seedData() {
  try {
    console.log('Starting to seed categories and lodgings...\n');

    // Seed categories
    console.log('Seeding categories...');
    const categoryBatch = db.batch();
    categories.forEach((category) => {
      const docRef = db.collection('categories').doc(category.id);
      categoryBatch.set(docRef, category);
      console.log(`Adding category: ${category.name} (${category.id})`);
    });
    await categoryBatch.commit();
    console.log(`\n✅ Successfully seeded ${categories.length} categories!\n`);

    // Delete old lodgings first
    console.log('Deleting old lodgings...');
    const oldSnapshot = await db.collection('lodgings').get();
    if (!oldSnapshot.empty) {
      const deleteBatch = db.batch();
      oldSnapshot.docs.forEach(doc => {
        deleteBatch.delete(doc.ref);
      });
      await deleteBatch.commit();
      console.log(`Deleted ${oldSnapshot.size} old lodgings\n`);
    }

    // Seed lodgings
    console.log('Seeding lodgings...');
    const lodgingBatch = db.batch();
    lodgings.forEach((lodging) => {
      const docRef = db.collection('lodgings').doc();
      lodgingBatch.set(docRef, lodging);
      console.log(`Adding lodging: ${lodging.title} (${lodging.category}) - ${lodging.packages.length} packages`);
    });
    await lodgingBatch.commit();
    console.log(`\n✅ Successfully seeded ${lodgings.length} lodgings!`);
    
    process.exit(0);
  } catch (error) {
    console.error('Error seeding data:', error);
    process.exit(1);
  }
}

seedData();
