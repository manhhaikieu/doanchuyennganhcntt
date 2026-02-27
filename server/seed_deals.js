const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '.env') });
const fs = require('fs');
const admin = require('firebase-admin');

// Load service account from .env
let serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (!serviceAccountPath) {
  console.error('❌ GOOGLE_APPLICATION_CREDENTIALS env var missing in .env file');
  process.exit(1);
}
if (!path.isAbsolute(serviceAccountPath)) {
  serviceAccountPath = path.resolve(__dirname, serviceAccountPath);
}
if (!fs.existsSync(serviceAccountPath)) {
  console.error('❌ Service account file not found at:', serviceAccountPath);
  process.exit(1);
}
let serviceAccountJson;
try {
  serviceAccountJson = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
} catch (e) {
  console.error('❌ Failed to parse service account JSON:', e.message);
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(serviceAccountJson),
  projectId: serviceAccountJson.project_id,
});
const db = admin.firestore();

const deals = [
  {
    title: 'Giảm đến 1.000.000đ (Giảm 20%)',
    description: 'Giảm 20% tối đa 1.000.000đ cho đơn từ 2.000.000đ. Áp dụng cho tất cả các chuyến đi và khách sạn trên nền tảng. Số lượng có hạn, áp dụng trong khoảng thời gian từ 15/6 - 20/6',
    imageUrl: 'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=800',
    type: 'discount',
    discountPercent: 20,
    minPurchase: 2000000,
    maxDiscount: 1000000,
    startDate: new Date('2024-06-15'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'all',
    priority: 100,
    termsAndConditions: `
Lưu ý:
- Không áp dụng đồng thời với các khuyến mại khác
- Áp dụng cho tất cả các chuyến đi nội địa và quốc tế
- Phải đặt khách sạn kèm theo chuyến bay
- Phải thanh toán trực tuyến

Điều kiện:
- Thời gian áp dụng: từ 15/6 - 20/6
- Giảm 20% tối đa 1.000.000đ
- Đơn hàng tối thiểu 2.000.000đ
`.trim(),
  },
  {
    title: 'Giảm đến 500.000đ (Giảm 30%)',
    description: 'Giảm 30% tối đa 500.000đ cho đơn từ 1.500.000đ. Ưu đãi đặc biệt cho khách hàng mới. Đặt ngay hôm nay để nhận ưu đãi!',
    imageUrl: 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=800',
    type: 'discount',
    discountPercent: 30,
    minPurchase: 1500000,
    maxDiscount: 500000,
    startDate: new Date('2024-01-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'flight',
    priority: 90,
    termsAndConditions: 'Áp dụng cho khách hàng mới. Không áp dụng đồng thời với khuyến mại khác.',
  },
  {
    title: 'Đặt tour siêu ưu đãi tại Đà Nẵng',
    description: 'Chi từ 4.999đ cho tour Đà Nẵng. Vé máy bay 4.479đ để HCM đến Huế với thời gian đặt ngay trước khi giá tăng. Áp dụng cho tour khách hạnh nghĩa 25/5. ĐẶT NGAY KẺO LỠ',
    imageUrl: 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=800',
    type: 'voucher',
    voucherCode: 'DANANG2024',
    discountAmount: 500000,
    minPurchase: 2000000,
    startDate: new Date('2024-05-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'tour',
    priority: 85,
    termsAndConditions: 'Áp dụng cho tour Đà Nẵng. Nhập mã DANANG2024 khi đặt tour.',
  },
  {
    title: 'Du thuyền Stellar of The Seas',
    description: 'Chi từ 16.999 | 2N1Đ » Xe đón sân bay Hà Nội » 4 bữa ăn. Trải nghiệm hơi trình Vinh Hạ Long. ĐẶT TẠI APP OKGO...',
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800',
    type: 'voucher',
    voucherCode: 'CRUISE2024',
    discountPercent: 15,
    minPurchase: 10000000,
    maxDiscount: 2000000,
    startDate: new Date('2024-01-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'tour',
    priority: 80,
    termsAndConditions: 'Áp dụng cho du thuyền Stellar of The Seas. Đặt trước 7 ngày.',
  },
  {
    title: 'Đón hè rực rỡ trên đảo Quan Lạn',
    description: 'Chi từ 4.799đ | 3N2Đ tại Angiana Quan Lạn Hạ Long. Gồm ba cơ sở lộc + thuật 24/mix. ĐẶ NGAY TẠI ĐÂY.',
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800',
    type: 'voucher',
    voucherCode: 'QUANLAN2024',
    discountAmount: 300000,
    minPurchase: 1500000,
    startDate: new Date('2024-06-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'hotel',
    priority: 75,
    termsAndConditions: 'Áp dụng cho khách sạn tại Quan Lạn. Đặt trước 3 ngày.',
  },
  {
    title: 'Phú Quốc xin chào!',
    description: 'Chuyến đi Phú Quốc-đảo thiên đường những điều thú vị nhất đang chờ. The giờn 10/06-06/06. Đón con 5 ngày để chuyển kì',
    imageUrl: 'https://images.unsplash.com/photo-1589394815804-964ed0be2eb5?w=800',
    type: 'voucher',
    voucherCode: 'PHUQUOC2024',
    discountPercent: 25,
    minPurchase: 3000000,
    maxDiscount: 1000000,
    startDate: new Date('2024-06-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'all',
    priority: 95,
    termsAndConditions: 'Áp dụng cho combo tour + khách sạn tại Phú Quốc.',
  },
  {
    title: 'Voucher Hà Long 2N1Đ',
    description: 'Trải nghiệm du thuyền sang trọng tại Vịnh Hạ Long. Giảm 40% cho đơn đặt trước. Bao gồm bữa ăn và các hoạt động.',
    imageUrl: 'https://images.unsplash.com/photo-1585068269711-0db41a20dd18?w=800',
    type: 'voucher',
    voucherCode: 'HALONG40',
    discountPercent: 40,
    minPurchase: 2500000,
    maxDiscount: 1200000,
    startDate: new Date('2024-01-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'tour',
    priority: 70,
    termsAndConditions: 'Áp dụng cho tour Hạ Long. Đặt trước 10 ngày.',
  },
  {
    title: 'Sẵn sàng săn bão giá',
    description: 'Flash sale mỗi ngày! Giảm giá sốc cho các tour trong nước và ngoài nước. Chỉ áp dụng hôm nay!',
    imageUrl: 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=800',
    type: 'discount',
    discountPercent: 50,
    minPurchase: 1000000,
    maxDiscount: 500000,
    startDate: new Date('2024-01-01'),
    endDate: new Date('2026-12-31'),
    isActive: true,
    targetService: 'all',
    priority: 60,
    termsAndConditions: 'Flash sale hàng ngày. Số lượng có hạn.',
  },
];

async function seedDeals() {
  console.log('🎁 Starting to seed deals...');

  try {
    const batch = db.batch();

    for (const deal of deals) {
      const docRef = db.collection('deals').doc();
      batch.set(docRef, deal);
      console.log(`✅ Added deal: ${deal.title}`);
    }

    await batch.commit();
    console.log(`\n🎉 Successfully seeded ${deals.length} deals!`);
  } catch (error) {
    console.error('❌ Error seeding deals:', error);
    process.exit(1);
  }
}

seedDeals()
  .then(() => {
    console.log('✨ Done!');
    process.exit(0);
  })
  .catch((error) => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
