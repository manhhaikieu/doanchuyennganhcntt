# Chuyển đổi từ Firestore sang SQL Server REST API

## Tổng quan

Flutter app đã được cấu hình để có thể chuyển đổi giữa 3 backend:
1. **Mock Data** - Dữ liệu giả trong code
2. **Firebase Firestore** - Backend gốc
3. **REST API (SQL Server)** - Backend mới

## Cấu trúc mới

### Backend (Node.js/Express)
```
server/
├── index.js              # Express server chính
├── sql_config.js         # Cấu hình SQL Server
├── routes/
│   ├── categories.js     # API /api/categories
│   ├── lodgings.js       # API /api/lodgings
│   ├── tours.js          # API /api/tours
│   ├── flights.js        # API /api/flights
│   └── deals.js          # API /api/deals
└── .env                  # Cấu hình SQL Server
```

### Flutter App
```
lib/
├── services/
│   ├── api_service.dart         # HTTP client service
│   └── service_locator.dart     # Dependency injection
└── repositories/
    ├── api_lodging_repository.dart
    ├── api_tour_repository.dart
    └── api_flight_repository.dart
```

## API Endpoints

### Categories
- `GET /api/categories` - Lấy tất cả categories
- `GET /api/categories/:id` - Lấy chi tiết category

### Lodgings (Khách sạn)
- `GET /api/lodgings?city={city}&limit={limit}` - Tìm kiếm khách sạn
- `GET /api/lodgings/:id` - Chi tiết khách sạn

### Tours
- `GET /api/tours?type=hot&limit={limit}` - Tours phổ biến
- `GET /api/tours?type=day&limit={limit}` - Tours trong ngày
- `GET /api/tours/:id` - Chi tiết tour

### Flights (Chuyến bay)
- `GET /api/flights?from={from}&to={to}&date={date}&limit={limit}` - Tìm chuyến bay
- `GET /api/flights/:id` - Chi tiết chuyến bay

### Deals (Ưu đãi)
- `GET /api/deals?featured=true&limit={limit}` - Lấy deals
- `GET /api/deals/:id` - Chi tiết deal
- `GET /api/deals/lodging/all?limit={limit}` - Deals khách sạn

## Cách sử dụng

### 1. Khởi động Backend

```bash
cd server
npm start
```

Server sẽ chạy tại `http://localhost:4000`

### 2. Chuyển đổi Backend trong Flutter

Mở file `lib/main.dart`, tìm phần `_initializeApp()`:

```dart
// Option 1: Dùng REST API (SQL Server)
Services.useApi();
debugPrint('[Services] Using REST API repositories (SQL Server)');

// Option 2: Dùng Firestore (backend gốc)
// Services.useFirestore(FirebaseFirestore.instance);
// debugPrint('[Services] Using Firestore repositories');
```

**Hiện tại đang dùng API (SQL Server)** - Để chuyển về Firestore, comment dòng `Services.useApi()` và uncomment dòng `Services.useFirestore()`.

### 3. Cấu hình URL cho thiết bị thật

Mở `lib/services/api_service.dart`:

```dart
// Cho emulator
static const String baseUrl = 'http://10.0.2.2:4000/api';

// Cho thiết bị thật (thay IP máy bạn)
static const String baseUrl = 'http://192.168.1.100:4000/api';
```

Để lấy IP máy Windows:
```cmd
ipconfig
```
Tìm "IPv4 Address" của WiFi adapter.

### 4. Chạy Flutter App

```bash
flutter run
```

## Test API bằng Browser/Postman

Mở trình duyệt và test:

```
http://localhost:4000/api/categories
http://localhost:4000/api/lodgings?city=Hanoi&limit=5
http://localhost:4000/api/tours?type=hot&limit=10
http://localhost:4000/api/deals?featured=true
```

## So sánh 3 Backend

| Feature | Mock | Firestore | SQL Server API |
|---------|------|-----------|----------------|
| Dữ liệu | Hardcoded | Firebase Cloud | SQL Server local |
| Tốc độ | Nhanh nhất | Nhanh | Trung bình |
| Offline | ✅ | ❌ | ❌ |
| Cần server | ❌ | ❌ | ✅ Cần Node.js |
| Cần internet | ❌ | ✅ | ✅ (local network OK) |
| Chi phí | Free | Pay as you go | Free (local) |

## Troubleshooting

### Lỗi: Cannot connect to API

**Nguyên nhân:** Server chưa chạy hoặc URL sai

**Giải pháp:**
1. Kiểm tra server đang chạy: `cd server && npm start`
2. Kiểm tra console có dòng: `Server listening on 4000`
3. Test API: `http://localhost:4000/api/categories`

### Lỗi: Network request failed (trên thiết bị thật)

**Nguyên nhân:** IP sai hoặc firewall chặn

**Giải pháp:**
1. Đảm bảo máy tính và điện thoại cùng WiFi
2. Tắt Windows Firewall hoặc thêm rule cho port 4000
3. Cập nhật `baseUrl` trong `api_service.dart` với IP đúng

### Lỗi: SQL Server connection failed

**Nguyên nhân:** SQL Server không chạy hoặc cấu hình `.env` sai

**Giải pháp:**
1. Kiểm tra SQL Server đang chạy
2. Kiểm tra `server/.env` có đúng cổng 51433
3. Test connection: `cd server && node test_connection.js`

## Dữ liệu hiện có trong SQL Server

Migration đã chuyển thành công:
- ✅ 8 categories
- ✅ 6 users
- ✅ 12 places
- ✅ 6 deals
- ✅ 9 lodging deals
- ✅ 4 baggage options

**Lưu ý:** Một số lodgings, tours, flights thiếu dữ liệu bắt buộc nên không được migrate (có thể fix dữ liệu trong Firestore sau).

## Mở rộng

### Thêm API endpoint mới

1. Tạo file route mới: `server/routes/your_entity.js`
2. Thêm vào `server/index.js`:
   ```javascript
   const yourRouter = require('./routes/your_entity');
   app.use('/api/your-entity', yourRouter);
   ```

### Thêm repository mới trong Flutter

1. Tạo `lib/repositories/api_your_repository.dart`
2. Implement abstract repository interface
3. Thêm vào `service_locator.dart`:
   ```dart
   static void useApi() {
     // ...
     yourEntity = ApiYourRepository(_apiService!);
   }
   ```

## Tóm tắt lệnh

```bash
# Backend
cd server
npm start                    # Khởi động API server
node test_connection.js      # Test SQL connection
npm run migrate              # Chạy lại migration

# Flutter
flutter run                  # Chạy app
flutter clean                # Xóa cache nếu lỗi
flutter pub get              # Cập nhật dependencies
```

## Kết luận

✅ REST API backend đã sẵn sàng  
✅ Flutter app có thể switch giữa Firestore và API  
✅ Dữ liệu đã được migrate sang SQL Server  
✅ App hoạt động bình thường với cả 2 backend  

Bây giờ bạn có toàn quyền kiểm soát dữ liệu trong SQL Server và có thể dễ dàng tạo reports, backup, hoặc tích hợp với hệ thống khác!
