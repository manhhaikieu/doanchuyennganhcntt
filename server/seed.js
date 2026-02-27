const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '.env') });
const fs = require('fs');
const admin = require('firebase-admin');

// Load service account explicitly instead of applicationDefault to avoid Project Id detection issues.
let serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (!serviceAccountPath) {
  console.error('GOOGLE_APPLICATION_CREDENTIALS env var missing. Aborting seed.');
  process.exit(1);
}
if (!path.isAbsolute(serviceAccountPath)) {
  serviceAccountPath = path.resolve(__dirname, serviceAccountPath);
}
if (!fs.existsSync(serviceAccountPath)) {
  console.error('Service account file not found at:', serviceAccountPath);
  process.exit(1);
}
let serviceAccountJson;
try {
  serviceAccountJson = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
} catch (e) {
  console.error('Failed to parse service account JSON:', e.message);
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(serviceAccountJson),
  projectId: serviceAccountJson.project_id,
});
const db = admin.firestore();

const toId = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/(^-|-$)/g, '');

async function seed() {
  // Seed categories
  // Categories in Vietnamese (keep stable English slugs for referencing)
  const categories = [
    { name: 'Công viên', slug: 'park', icon: '🌳' },
    { name: 'Bảo tàng', slug: 'museum', icon: '🏛️' },
    { name: 'Nhà hàng', slug: 'restaurant', icon: '🍽️' },
    { name: 'Danh lam', slug: 'landmark', icon: '📍' },
    { name: 'Khách sạn', slug: 'hotel', icon: '🏨' },
    { name: 'Quán cà phê', slug: 'cafe', icon: '☕' },
  ];

  const batch1 = db.batch();
  categories.forEach((c) => {
    const id = c.slug || toId(c.name);
    const ref = db.collection('categories').doc(id);
    batch1.set(ref, { name: c.name, slug: id, icon: c.icon }, { merge: true });
  });
  await batch1.commit();
  console.log('Seeded', categories.length, 'categories');

  // Seed places (reference category slug)
  // Places localized to Vietnamese names (examples). Keep category slug stable.
  const places = [
    { name: 'Công viên Trung tâm (Central Park)', lat: 40.785091, lng: -73.968285, category: 'park' },
    { name: 'Bảo tàng Nghệ thuật Metropolitan', lat: 40.779437, lng: -73.963244, category: 'museum' },
    { name: 'Pizza Joe\'s', lat: 40.73061, lng: -73.935242, category: 'restaurant' },
    { name: 'Tượng Nữ thần Tự do', lat: 40.689247, lng: -74.044502, category: 'landmark' },
    { name: 'Khách sạn The Plaza', lat: 40.764487, lng: -73.974152, category: 'hotel' },
    { name: 'Cà phê Blue Bottle', lat: 40.739, lng: -73.99, category: 'cafe' },
  ];
  const batch2 = db.batch();
  places.forEach((p) => {
    const id = toId(p.name);
    const ref = db.collection('places').doc(id);
    batch2.set(ref, p, { merge: true });
  });
  await batch2.commit();
  console.log('Seeded/updated', places.length, 'places');

  // Seed sample users (Firestore docs only; not Auth)
  const users = [
    { email: 'alice@example.com', displayName: 'Alice', role: 'user' },
    { email: 'bob@example.com', displayName: 'Bob', role: 'user' },
    { email: 'admin@example.com', displayName: 'Quản trị', role: 'admin' },
  ];
  const batch3 = db.batch();
  users.forEach((u) => {
    const id = toId(u.email);
    const ref = db.collection('users').doc(id);
    batch3.set(ref, u, { merge: true });
  });
  await batch3.commit();
  console.log('Seeded/updated', users.length, 'users');

  // Seed flights with dates in November 2025
  const today = new Date('2025-11-11');
  const formatDate = (date) => date.toISOString().split('T')[0];
  
  const flights = [
    {
      airline: 'Vietnam Airlines',
      flightNumber: 'VN210',
      logo: 'https://www.vietnamairlines.com/~/media/Images/Discovery/Logo_Slogan/logo_vna.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '07:00',
      arrivalTime: '09:00',
      duration: '2h',
      price: 1250000,
      departureDate: formatDate(today),
      availableSeats: 50,
      amenities: ['Wifi', 'Bữa ăn'],
    },
    {
      airline: 'Bamboo Airways',
      flightNumber: 'QH1123',
      logo: 'https://www.bambooairways.com/documents/20181/146886/BAV_Logo_2020_Eng.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '17:30',
      arrivalTime: '19:30',
      duration: '2h',
      price: 1550000,
      departureDate: formatDate(today),
      availableSeats: 30,
      amenities: ['Wifi', 'Giải trí'],
    },
    {
      airline: 'VietJet Air',
      flightNumber: 'VJ476',
      logo: 'https://www.vietjetair.com/static/media/logo.adbfe4e1.svg',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '13:05',
      arrivalTime: '15:04',
      duration: '2h',
      price: 1530000,
      departureDate: formatDate(today),
      availableSeats: 40,
      amenities: ['Wifi'],
    },
    {
      airline: 'Jetstar Pacific',
      flightNumber: 'BL380',
      logo: 'https://www.pacificairlines.com.vn/media/1xabg50i/logo-horizontal.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '15:40',
      arrivalTime: '17:40',
      duration: '2h',
      price: 1530000,
      departureDate: formatDate(today),
      availableSeats: 30,
      amenities: ['Wifi'],
    },
    // Tomorrow flights
    {
      airline: 'Vietnam Airlines',
      flightNumber: 'VN211',
      logo: 'https://www.vietnamairlines.com/~/media/Images/Discovery/Logo_Slogan/logo_vna.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '08:30',
      arrivalTime: '10:30',
      duration: '2h',
      price: 1300000,
      departureDate: formatDate(new Date(today.getTime() + 86400000)),
      availableSeats: 55,
      amenities: ['Wifi', 'Bữa ăn'],
    },
    {
      airline: 'Bamboo Airways',
      flightNumber: 'QH1124',
      logo: 'https://www.bambooairways.com/documents/20181/146886/BAV_Logo_2020_Eng.png',
      from: 'Hà Nội',
      to: 'Đà Nẵng',
      departureTime: '11:15',
      arrivalTime: '13:15',
      duration: '2h',
      price: 1450000,
      departureDate: formatDate(new Date(today.getTime() + 86400000)),
      availableSeats: 35,
      amenities: ['Wifi', 'Giải trí'],
    },
    {
      airline: 'Vietnam Airlines',
      flightNumber: 'VN220',
      logo: 'https://www.vietnamairlines.com/~/media/Images/Discovery/Logo_Slogan/logo_vna.png',
      from: 'Hà Nội',
      to: 'TP. Hồ Chí Minh',
      departureTime: '08:00',
      arrivalTime: '10:15',
      duration: '2h 15m',
      price: 1850000,
      departureDate: formatDate(today),
      availableSeats: 60,
      amenities: ['Wifi', 'Bữa ăn', 'Giải trí'],
    },
    {
      airline: 'Bamboo Airways',
      flightNumber: 'QH1145',
      logo: 'https://www.bambooairways.com/documents/20181/146886/BAV_Logo_2020_Eng.png',
      from: 'Hà Nội',
      to: 'TP. Hồ Chí Minh',
      departureTime: '14:30',
      arrivalTime: '16:45',
      duration: '2h 15m',
      price: 1950000,
      departureDate: formatDate(today),
      availableSeats: 45,
      amenities: ['Wifi', 'Bữa ăn'],
    },
    {
      airline: 'VietJet Air',
      flightNumber: 'VJ156',
      logo: 'https://www.vietjetair.com/static/media/logo.adbfe4e1.svg',
      from: 'Đà Nẵng',
      to: 'TP. Hồ Chí Minh',
      departureTime: '09:30',
      arrivalTime: '10:45',
      duration: '1h 15m',
      price: 980000,
      departureDate: formatDate(new Date(today.getTime() + 2*86400000)),
      availableSeats: 35,
      amenities: ['Wifi'],
    },
  ];
  
  const batch4 = db.batch();
  flights.forEach((f) => {
    const id = toId(`${f.airline}-${f.flightNumber}-${f.from}-${f.to}`);
    const ref = db.collection('flights').doc(id);
    batch4.set(ref, f, { merge: true });
  });
  await batch4.commit();
  console.log('Seeded/updated', flights.length, 'flights');

  // Seed tours data
  const tours = [
    {
      title: 'Tour ngày tham quan Vịnh Hạ Long',
      image: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
      type: 'day',
      priceText: 'đ 1.150.000',
      rating: 4.8,
      reviews: 245,
      duration: '1 ngày',
      description: 'Khám phá vẻ đẹp hùng vĩ của Vịnh Hạ Long',
      popularity: 95,
    },
    {
      title: 'Tour Ninh Bình - Tràng An',
      image: 'https://images.unsplash.com/photo-1542038784456-1ea8e935640e?w=800',
      type: 'day',
      priceText: 'đ 1.000.000',
      rating: 4.7,
      reviews: 189,
      duration: '1 ngày',
      description: 'Khám phá vẻ đẹp thiên nhiên Ninh Bình',
      popularity: 88,
    },
    {
      title: 'Tour Sapa 2 ngày 1 đêm',
      image: 'https://images.unsplash.com/photo-1526481280693-3bfa7568e0f3?w=800',
      type: 'hot',
      priceText: 'đ 2.500.000',
      rating: 4.9,
      reviews: 456,
      duration: '2 ngày 1 đêm',
      description: 'Chinh phục đỉnh Fansipan và khám phá văn hóa vùng cao',
      popularity: 98,
    },
    {
      title: 'Tour Phú Quốc 3 ngày 2 đêm',
      image: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800',
      type: 'hot',
      priceText: 'đ 3.800.000',
      rating: 4.8,
      reviews: 332,
      duration: '3 ngày 2 đêm',
      description: 'Nghỉ dưỡng tại đảo ngọc Phú Quốc',
      popularity: 92,
    },
  ];

  const batch5 = db.batch();
  tours.forEach((t) => {
    const id = toId(t.title);
    const ref = db.collection('tours').doc(id);
    batch5.set(ref, t, { merge: true });
  });
  await batch5.commit();
  console.log('Seeded/updated', tours.length, 'tours');

  // Seed lodgings data
  const lodgings = [
    {
      title: 'Khách sạn Delica Hà Nội',
      image: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800',
      rating: 4.5,
      booked: '1K+',
      price: 'đ 772.775',
      oldPrice: 'đ 880.429',
      location: 'Trung tâm thành phố',
      city: 'Hà Nội',
      description: 'Khách sạn Delica Hà Nội ở Phố Cổ, Hà Nội, cách Chợ Đêm Phố Cổ Hà Nội 4 phút đi bộ.',
    },
    {
      title: 'SOJO Hotel Ga Hanoi',
      image: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      rating: 4.7,
      booked: '800+',
      price: 'đ 1.114.397',
      oldPrice: 'đ 1.300.000',
      location: 'Phòng gia đình',
      city: 'Hà Nội',
      description: 'SOJO Hotel Ga Hanoi hiện đại với dịch vụ thân thiện.',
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
      description: 'Hanoi La Vision Hotel tiện nghi và gần Hồ Hoàn Kiếm.',
    },
  ];

  const batch6 = db.batch();
  lodgings.forEach((l) => {
    const id = toId(l.title);
    const ref = db.collection('lodgings').doc(id);
    batch6.set(ref, l, { merge: true });
  });
  await batch6.commit();
  console.log('Seeded/updated', lodgings.length, 'lodgings');
}

seed().catch(err => { console.error(err); process.exit(1); });
