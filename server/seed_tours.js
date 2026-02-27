require('dotenv').config();
const admin = require('firebase-admin');

// Initialize Firebase Admin
const serviceAccount = require(process.env.GOOGLE_APPLICATION_CREDENTIALS);
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Sample tours data
const tours = [
  // Day tours
  {
    title: 'Tour ngày tham quan Vịnh Hạ Long',
    image: 'https://images.unsplash.com/photo-1528127269322-539801943592?w=800',
    price: 'đ 1.150.000',
    rating: 4.8,
    reviews: 256,
    locations: ['Hà Nội', 'Hạ Long'],
    days: 1,
    description: 'Khám phá di sản thiên nhiên thế giới Vịnh Hạ Long trong 1 ngày với tour thuyền cao cấp.',
    categories: ['day-tour', 'nature', 'unesco'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Khởi hành từ Hà Nội', time: '07:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
        { title: 'Du thuyền tham quan Hang Đầu Gỗ', time: '11:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1528127269322-539801943592?w=400' },
        { title: 'Hang Sửng Sốt & chèo kayak', time: '14:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400' },
      ],
    },
  },
  {
    title: 'Tour Ninh Bình - Tràng An',
    image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
    price: 'đ 1.000.000',
    rating: 4.7,
    reviews: 189,
    locations: ['Hà Nội', 'Ninh Bình', 'Tràng An'],
    days: 1,
    description: 'Tham quan quần thể danh thắng Tràng An, Hang Múa, Bái Đính trong ngày.',
    categories: ['day-tour', 'nature', 'culture'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Xuất phát từ Hà Nội', time: '07:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=400' },
        { title: 'Khu sinh thái Tràng An - đi thuyền', time: '10:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=400' },
        { title: 'Hang Múa - leo núi ngắm toàn cảnh', time: '14:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=400' },
      ],
    },
  },
  {
    title: 'Tour Sapa - Fansipan',
    image: 'https://images.unsplash.com/photo-1583066594465-ef2a07a5f314?w=800',
    price: 'đ 2.500.000',
    rating: 4.9,
    reviews: 342,
    locations: ['Hà Nội', 'Lào Cai', 'Sapa'],
    days: 2,
    description: 'Chinh phục đỉnh Fansipan - nóc nhà Đông Dương, tham quan bản Cát Cát.',
    categories: ['multi-day', 'trekking', 'mountain'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Khởi hành', time: '06:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
        { title: 'Bản Cát Cát', time: '14:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1583066594465-ef2a07a5f314?w=400' },
        { title: 'Check-in khách sạn', time: '18:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=400' },
      ],
      day2: [
        { title: 'Fansipan', time: '07:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1583066594465-ef2a07a5f314?w=400' },
        { title: 'Ăn trưa', time: '12:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400' },
        { title: 'Về Hà Nội', time: '14:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
      ],
    },
  },
  {
    title: 'Tour Phong Nha - Động Thiên Đường',
    image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
    price: 'đ 850.000',
    rating: 4.6,
    reviews: 145,
    locations: ['Đồng Hới', 'Phong Nha'],
    days: 1,
    description: 'Khám phá hang động đẹp nhất thế giới - Động Thiên Đường và Động Phong Nha.',
    categories: ['day-tour', 'cave', 'nature'],
    isHot: false,
    itinerary: {
      day1: [
        { title: 'Động Thiên Đường', time: '09:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1544989164-31dc3c645987?w=400' },
        { title: 'Khám phá Động Phong Nha bằng thuyền', time: '13:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=400' },
        { title: 'Thưởng thức đặc sản địa phương', time: '17:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1545194826-2f9b2580ec49?w=400' },
      ],
    },
  },
  {
    title: 'Tour Đà Nẵng - Hội An',
    image: 'https://images.unsplash.com/photo-1552465011-b4e21bf6e79a?w=800',
    price: 'đ 900.000',
    rating: 4.5,
    reviews: 234,
    locations: ['Đà Nẵng', 'Hội An'],
    days: 1,
    description: 'Tham quan phố cổ Hội An, chùa Cầu, làng gốm Thanh Hà.',
    categories: ['day-tour', 'culture', 'unesco'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Chùa Linh Ứng - Ngũ Hành Sơn', time: '08:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=400' },
        { title: 'Phố cổ Hội An - chùa Cầu', time: '13:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400' },
        { title: 'Thả đèn lồng sông Hoài', time: '19:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1498655663218-3f6b12e36523?w=400' },
      ],
    },
  },
  {
    title: 'Tour Bà Nà Hills',
    image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
    price: 'đ 1.200.000',
    rating: 4.7,
    reviews: 456,
    locations: ['Đà Nẵng', 'Bà Nà'],
    days: 1,
    description: 'Trải nghiệm Cầu Vàng nổi tiếng, Fantasy Park và làng Pháp tại Bà Nà Hills.',
    categories: ['day-tour', 'entertainment', 'mountain'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Cáp treo lên đỉnh Bà Nà', time: '08:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400' },
        { title: 'Check-in Cầu Vàng', time: '10:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1533555215642-5f9285cf1c4f?w=400' },
        { title: 'Fantasy Park & làng Pháp', time: '14:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1521295121783-8a321d551ad2?w=400' },
      ],
    },
  },
  {
    title: 'Tour Phú Quốc 3N2Đ',
    image: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800',
    price: 'đ 4.500.000',
    rating: 4.8,
    reviews: 567,
    locations: ['TP.HCM', 'Phú Quốc'],
    days: 3,
    description: 'Nghỉ dưỡng đảo ngọc Phú Quốc, tham quan VinWonders, Safari, câu cá.',
    categories: ['multi-day', 'beach', 'resort'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Bay đến Phú Quốc', time: '08:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=400' },
        { title: 'Check-in resort', time: '12:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=400' },
        { title: 'Bãi Sao', time: '15:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400' },
      ],
      day2: [
        { title: 'VinWonders', time: '09:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=400' },
        { title: 'Safari Phú Quốc', time: '14:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1459262838948-3e2de6c1ec80?w=400' },
        { title: 'Chợ đêm Phú Quốc', time: '19:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=400' },
      ],
      day3: [
        { title: 'Câu cá', time: '07:00 • Ngày 3', image: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=400' },
        { title: 'Mua sắm', time: '11:00 • Ngày 3', image: 'https://images.unsplash.com/photo-1555421689-d68471e189f2?w=400' },
        { title: 'Bay về TP.HCM', time: '15:00 • Ngày 3', image: 'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=400' },
      ],
    },
  },
  {
    title: 'Tour Nha Trang - Vinpearl',
    image: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
    price: 'đ 3.200.000',
    rating: 4.6,
    reviews: 389,
    locations: ['TP.HCM', 'Nha Trang'],
    days: 3,
    description: 'Du lịch biển Nha Trang, VinWonders, tắm bùn I-Resort, tham quan đảo.',
    categories: ['multi-day', 'beach', 'entertainment'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Khởi hành đến Nha Trang', time: '07:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=400' },
        { title: 'VinWonders Nha Trang', time: '13:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1533105079780-92b9be482077?w=400' },
        { title: 'Phố biển Trần Phú', time: '19:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1493558103817-58b2924bce98?w=400' },
      ],
      day2: [
        { title: 'Tour đảo Hòn Mun - Hòn Tằm', time: '08:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400' },
        { title: 'Ăn trưa hải sản', time: '12:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1545194826-2f9b2580ec49?w=400' },
        { title: 'Tắm bùn I-Resort', time: '16:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1531327431259-6c7ed3abb9fd?w=400' },
      ],
      day3: [
        { title: 'Chợ Đầm - mua sắm', time: '09:00 • Ngày 3', image: 'https://images.unsplash.com/photo-1521295121783-8a321d551ad2?w=400' },
        { title: 'Tháp Bà Ponagar', time: '10:30 • Ngày 3', image: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400' },
        { title: 'Trở về TP.HCM', time: '14:00 • Ngày 3', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
      ],
    },
  },
  {
    title: 'Tour Đà Lạt Lãng mạn',
    image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
    price: 'đ 2.800.000',
    rating: 4.7,
    reviews: 423,
    locations: ['TP.HCM', 'Đà Lạt'],
    days: 3,
    description: 'Thành phố ngàn hoa với thác Datanla, Quảng trường Lâm Viên, vườn hoa.',
    categories: ['multi-day', 'romance', 'nature'],
    isHot: true,
    itinerary: {
      day1: [
        { title: 'Khởi hành - Đèo Prenn', time: '07:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1544989164-31dc3c645987?w=400' },
        { title: 'Quảng trường Lâm Viên', time: '15:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1533555215642-5f9285cf1c4f?w=400' },
        { title: 'Hồ Xuân Hương - đạp vịt', time: '19:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=400' },
      ],
      day2: [
        { title: 'Thác Datanla - máng trượt', time: '09:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=400' },
        { title: 'Đồi chè Cầu Đất', time: '14:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400' },
        { title: 'Chợ Đà Lạt đêm', time: '19:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1498655663218-3f6b12e36523?w=400' },
      ],
        day3: [
        { title: 'Vườn hoa thành phố', time: '08:30 • Ngày 3', image: 'https://images.unsplash.com/photo-1465406325902-4d4ff20061f6?w=400' },
        { title: 'Nhà thờ Domaine de Marie', time: '10:30 • Ngày 3', image: 'https://images.unsplash.com/photo-1516632664305-eda5d3326b53?w=400' },
        { title: 'Mua đặc sản - trở về', time: '13:30 • Ngày 3', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
      ],
    },
  },
  {
    title: 'Tour Mũi Né - Phan Thiết',
    image: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
    price: 'đ 1.800.000',
    rating: 4.4,
    reviews: 178,
    locations: ['TP.HCM', 'Phan Thiết', 'Mũi Né'],
    days: 2,
    description: 'Tham quan đồi cát bay, suối tiên, làng chài, thưởng thức hải sản.',
    categories: ['multi-day', 'beach', 'nature'],
    isHot: false,
    itinerary: {
      day1: [
        { title: 'Đồi cát bay - trượt cát', time: '09:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400' },
        { title: 'Suối Tiên', time: '13:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400' },
        { title: 'Làng chài - hải sản tối', time: '19:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1545194826-2f9b2580ec49?w=400' },
      ],
      day2: [
        { title: 'Bãi biển Mũi Né', time: '07:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1493558103817-58b2924bce98?w=400' },
        { title: 'Tháp Pô Sah Inư', time: '10:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400' },
        { title: 'Trở về TP.HCM', time: '15:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
      ],
    },
  },
  {
    title: 'Tour Cần Thơ - Miệt vườn',
    image: 'https://images.unsplash.com/photo-1552465011-b4e21bf6e79a?w=800',
    price: 'đ 1.500.000',
    rating: 4.5,
    reviews: 234,
    locations: ['TP.HCM', 'Cần Thơ'],
    days: 2,
    description: 'Du lịch miền Tây, chợ nổi Cái Răng, vườn trái cây, làng nghề.',
    categories: ['multi-day', 'culture', 'river'],
    isHot: false,
    itinerary: {
      day1: [
        { title: 'Chợ nổi Cái Răng', time: '06:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1521295121783-8a321d551ad2?w=400' },
        { title: 'Vườn trái cây - thưởng thức đặc sản', time: '10:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1545194826-2f9b2580ec49?w=400' },
        { title: 'Làng nghề bánh tráng', time: '15:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=400' },
      ],
      day2: [
        { title: 'Thuyền dọc kênh rạch', time: '07:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400' },
        { title: 'Bến Ninh Kiều', time: '11:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1533555215642-5f9285cf1c4f?w=400' },
        { title: 'Trở về TP.HCM', time: '15:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
      ],
    },
  },
  {
    title: 'Tour Tây Bắc - Mộc Châu',
    image: 'https://images.unsplash.com/photo-1583066594465-ef2a07a5f314?w=800',
    price: 'đ 2.200.000',
    rating: 4.6,
    reviews: 198,
    locations: ['Hà Nội', 'Mộc Châu'],
    days: 2,
    description: 'Khám phá cao nguyên Mộc Châu, đồi chè Trái Tim, thác Dải Yếm.',
    categories: ['multi-day', 'nature', 'highland'],
    isHot: false,
    itinerary: {
      day1: [
        { title: 'Đồi chè Trái Tim', time: '09:30 • Ngày 1', image: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400' },
        { title: 'Thác Dải Yếm', time: '13:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=400' },
        { title: 'Chợ phiên - văn hóa dân tộc', time: '18:00 • Ngày 1', image: 'https://images.unsplash.com/photo-1521295121783-8a321d551ad2?w=400' },
      ],
      day2: [
        { title: 'Rừng thông bản Áng', time: '07:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1533555215642-5f9285cf1c4f?w=400' },
        { title: 'Ăn trưa đặc sản bò sữa', time: '12:00 • Ngày 2', image: 'https://images.unsplash.com/photo-1545194826-2f9b2580ec49?w=400' },
        { title: 'Trở về Hà Nội', time: '15:30 • Ngày 2', image: 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400' },
      ],
    },
  },
  // Places for "Không thể bỏ lỡ"
  {
    title: 'Hạ Long',
    image: 'https://images.unsplash.com/photo-1528127269322-539801943592?w=800',
    price: 'đ 1.150.000',
    rating: 4.8,
    reviews: 1256,
    locations: ['Hạ Long'],
    days: null,
    description: 'Di sản thiên nhiên thế giới với hàng nghìn đảo đá vôi.',
    categories: ['destination', 'unesco', 'nature'],
    isHot: false,
  },
  {
    title: 'Tràng An',
    image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
    price: 'đ 250.000',
    rating: 4.7,
    reviews: 892,
    locations: ['Ninh Bình'],
    days: null,
    description: 'Quần thể danh thắng Tràng An - Di sản văn hóa và thiên nhiên thế giới.',
    categories: ['destination', 'unesco', 'nature'],
    isHot: false,
  },
  {
    title: 'Sapa',
    image: 'https://images.unsplash.com/photo-1583066594465-ef2a07a5f314?w=800',
    price: 'đ 500.000',
    rating: 4.9,
    reviews: 1567,
    locations: ['Sapa'],
    days: null,
    description: 'Thị trấn cao nguyên với ruộng bậc thang và văn hóa dân tộc.',
    categories: ['destination', 'mountain', 'culture'],
    isHot: false,
  },
];

async function seedTours() {
  try {
    console.log('Starting to seed tours...\n');

    // Delete old tours
    console.log('Deleting old tours...');
    const oldSnapshot = await db.collection('tours').get();
    if (!oldSnapshot.empty) {
      const deleteBatch = db.batch();
      oldSnapshot.docs.forEach(doc => {
        deleteBatch.delete(doc.ref);
      });
      await deleteBatch.commit();
      console.log(`Deleted ${oldSnapshot.size} old tours\n`);
    }

    // Seed new tours
    console.log('Seeding tours...');
    const batch = db.batch();
    tours.forEach((tour) => {
      const docRef = db.collection('tours').doc();
      batch.set(docRef, tour);
      console.log(`Adding tour: ${tour.title} - ${tour.categories.join(', ')}`);
    });

    await batch.commit();
    console.log(`\n✅ Successfully seeded ${tours.length} tours!`);
    
    // Summary
    const dayTours = tours.filter(t => t.categories.includes('day-tour')).length;
    const multiDayTours = tours.filter(t => t.categories.includes('multi-day')).length;
    const destinations = tours.filter(t => t.categories.includes('destination')).length;
    const hotTours = tours.filter(t => t.isHot).length;
    
    console.log('\n📊 Summary:');
    console.log(`- Day tours: ${dayTours}`);
    console.log(`- Multi-day tours: ${multiDayTours}`);
    console.log(`- Destinations: ${destinations}`);
    console.log(`- Hot tours: ${hotTours}`);
    
    process.exit(0);
  } catch (error) {
    console.error('Error seeding tours:', error);
    process.exit(1);
  }
}

seedTours();
