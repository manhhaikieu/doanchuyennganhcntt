require('dotenv').config();
const admin = require('firebase-admin');

// Initialize Firebase Admin
const serviceAccount = require(process.env.GOOGLE_APPLICATION_CREDENTIALS);
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

const lodgingDeals = [
  // Hotel deals
  {
    imageUrl: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=1200',
    category: 'hotel',
    title: 'Khách sạn sang trọng giảm 30%',
    description: 'Ưu đãi đặc biệt cho khách sạn 4-5 sao',
    isActive: true,
    priority: 3
  },
  {
    imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1200',
    category: 'hotel',
    title: 'Combo khách sạn + spa',
    description: 'Giảm giá khi đặt phòng kèm dịch vụ spa',
    isActive: true,
    priority: 2
  },
  {
    imageUrl: 'https://images.unsplash.com/photo-1600566752359-35792bedcfea?w=1200',
    category: 'hotel',
    title: 'Khách sạn view biển',
    description: 'Khuyến mãi đặc biệt mùa hè',
    isActive: true,
    priority: 1
  },

  // Homestay deals
  {
    imageUrl: 'https://images.unsplash.com/photo-1560448205-37995677975e?w=1200',
    category: 'homestay',
    title: 'Homestay ấm cúng giảm 25%',
    description: 'Trải nghiệm không gian như ở nhà',
    isActive: true,
    priority: 3
  },
  {
    imageUrl: 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?w=1200',
    category: 'homestay',
    title: 'Homestay vùng cao',
    description: 'Không gian yên bình giữa núi rừng',
    isActive: true,
    priority: 2
  },
  {
    imageUrl: 'https://images.unsplash.com/photo-1600047509840-a98f7f9e6ec4?w=1200',
    category: 'homestay',
    title: 'Homestay gần biển',
    description: 'Nghỉ dưỡng bên bờ biển xanh',
    isActive: true,
    priority: 1
  },

  // Motel deals
  {
    imageUrl: 'https://images.unsplash.com/photo-1590490359683-17227b026c97?w=1200',
    category: 'motel',
    title: 'Nhà nghỉ tiện nghi giá rẻ',
    description: 'Tiết kiệm chi phí mà vẫn thoải mái',
    isActive: true,
    priority: 3
  },
  {
    imageUrl: 'https://images.unsplash.com/photo-1582719478181-c89e2224f283?w=1200',
    category: 'motel',
    title: 'Nhà nghỉ trung tâm thành phố',
    description: 'Vị trí đắc địa, di chuyển thuận tiện',
    isActive: true,
    priority: 2
  },
  {
    imageUrl: 'https://images.unsplash.com/photo-1551776235-dde6d4829808?w=1200',
    category: 'motel',
    title: 'Nhà nghỉ gia đình',
    description: 'Không gian ấm áp cho cả gia đình',
    isActive: true,
    priority: 1
  }
];

async function seedLodgingDeals() {
  try {
    console.log('Starting to seed lodging deals...');
    
    const batch = db.batch();
    const collectionRef = db.collection('lodging_deals');

    lodgingDeals.forEach((deal) => {
      const docRef = collectionRef.doc();
      batch.set(docRef, deal);
      console.log(`Adding deal: ${deal.title} (${deal.category})`);
    });

    await batch.commit();
    console.log(`\n✅ Successfully seeded ${lodgingDeals.length} lodging deals!`);
    process.exit(0);
  } catch (error) {
    console.error('Error seeding lodging deals:', error);
    process.exit(1);
  }
}

seedLodgingDeals();
