# Smart Travel App — Ứng dụng Du lịch Thông minh

Ứng dụng du lịch thông minh xây dựng bằng Flutter (frontend), Node.js/Express (backend), Firebase (Firestore, Auth, Storage) và LocationIQ (địa điểm & bản đồ).

## 📋 Mục lục

- [Tính năng](#-tính-năng)
- [Kiến trúc](#-kiến-trúc)
- [Yêu cầu hệ thống](#-yêu-cầu-hệ-thống)
- [Cài đặt](#-cài-đặt)
- [Cấu hình Firebase](#-cấu-hình-firebase)
- [Cấu hình LocationIQ](#-cấu-hình-locationiq)
- [Chạy ứng dụng](#-chạy-ứng-dụng)
- [Cấu trúc thư mục](#-cấu-trúc-thư-mục)
- [API Endpoints](#-api-endpoints)
- [Khắc phục sự cố](#-khắc-phục-sự-cố)

## ✨ Tính năng

- 🔐 **Xác thực người dùng**: Đăng ký, đăng nhập, quản lý profile (Firebase Auth)
- 🗺️ **Bản đồ tương tác**: Hiển thị địa điểm, tìm kiếm, marker (Google Maps + LocationIQ)
- 📍 **Tìm kiếm địa điểm**: Forward/reverse geocoding, autocomplete
- 💾 **Lưu trữ dữ liệu**: Places, itineraries, reviews (Firestore)
- 🖼️ **Upload ảnh**: Firebase Storage
- 🌐 **Backend API**: Node.js/Express server với proxy LocationIQ
- 🔒 **Bảo mật**: API key proxy, Firebase security rules

## 🏗️ Kiến trúc

```
┌─────────────────┐
│  Flutter App    │ ← Giao diện người dùng (Android/iOS/Web)
│  (lib/)         │
└────────┬────────┘
         │
         ├──────────────────┐
         │                  │
    ┌────▼──────┐    ┌─────▼─────────┐
    │ Firebase  │    │  Node.js      │
    │ Services  │    │  Server       │
    │           │    │  (server/)    │
    ├───────────┤    ├───────────────┤
    │• Auth     │    │• REST API     │
    │• Firestore│    │• LocationIQ   │
    │• Storage  │    │  Proxy        │
    └───────────┘    └───────────────┘
```

## 🔧 Yêu cầu hệ thống

- **Flutter SDK**: ≥ 3.9.2
- **Dart SDK**: ≥ 3.9.2
- **Node.js**: ≥ 16.x
- **Android Studio** (để chạy Android emulator)
- **Firebase Project** (tạo miễn phí tại [console.firebase.google.com](https://console.firebase.google.com))
- **LocationIQ API Key** (đăng ký miễn phí tại [locationiq.com](https://locationiq.com))

## 📦 Cài đặt

### 1. Clone repository

```bash
git clone <repository-url>
cd smart-travel-app
```

### 2. Cài đặt dependencies Flutter

```bash
flutter pub get
```

### 3. Cài đặt dependencies Server

```bash
cd server
npm install
cd ..
```

## 🔥 Cấu hình Firebase

### Bước 1: Tạo Firebase Project

1. Truy cập [Firebase Console](https://console.firebase.google.com)
2. Click **"Add project"** hoặc chọn project có sẵn
3. Đặt tên project (ví dụ: `smart-travel-app`)
4. Làm theo hướng dẫn để hoàn tất

### Bước 2: Bật các dịch vụ Firebase

#### Authentication
1. Firebase Console → **Authentication** → **Get Started**
2. Tab **Sign-in method** → bật **Email/Password**

#### Firestore Database
1. Firebase Console → **Firestore Database** → **Create database**
2. Chọn **Start in test mode** (có thể thay đổi rules sau)
3. Chọn region gần nhất

#### Storage
1. Firebase Console → **Storage** → **Get Started**
2. Chọn **Start in test mode**

### Bước 3: Cấu hình Android

1. Firebase Console → Project Settings → **Add app** → chọn **Android**
2. Điền thông tin:
   - **Android package name**: `com.example.smart_travel_app` (hoặc package của bạn)
   - **App nickname**: `Smart Travel App`
3. Tải file `google-services.json`
4. Copy vào thư mục:
   ```
   android/app/google-services.json
   ```
5. Đảm bảo `android/build.gradle.kts` có plugin:
   ```kotlin
   classpath("com.google.gms:google-services:4.3.15")
   ```
6. Đảm bảo `android/app/build.gradle.kts` có:
   ```kotlin
   plugins {
       id("com.google.gms.google-services")
   }
   ```

### Bước 4: Cấu hình iOS (nếu cần)

1. Firebase Console → Project Settings → **Add app** → chọn **iOS**
2. Điền **iOS bundle ID**: `com.example.smartTravelApp`
3. Tải file `GoogleService-Info.plist`
4. Mở Xcode → kéo file vào `ios/Runner/`
5. Đảm bảo file được thêm vào target `Runner`

### Bước 5: Tạo Service Account (cho server)

1. Firebase Console → Project Settings → **Service accounts**
2. Click **Generate new private key**
3. Lưu file JSON vào thư mục an toàn (ví dụ: `server/service-account.json`)
4. **KHÔNG commit file này vào Git!**

### Bước 6: Set biến môi trường (server)

Windows PowerShell:
```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\path\to\service-account.json"
```

Hoặc tạo file `.env` trong thư mục `server/`:
```
GOOGLE_APPLICATION_CREDENTIALS=./service-account.json
LOCATIONIQ_API_KEY=your_locationiq_key
PORT=4000
```

## 📍 Cấu hình LocationIQ

### Bước 1: Đăng ký API Key

1. Truy cập [locationiq.com](https://locationiq.com)
2. Đăng ký tài khoản miễn phí
3. Vào **Dashboard** → **Access Tokens** → copy API key

### Bước 2: Cấu hình Flutter app

1. Copy file mẫu:
   ```bash
   cp .env.example .env
   ```

2. Mở file `.env` và điền key:
   ```
   LOCATIONIQ_API_KEY=pk.xxxxxxxxxxxxxxxxxxxxxxx
   ```

3. Thêm `.env` vào `pubspec.yaml` (đã có sẵn):
   ```yaml
   flutter:
     assets:
       - .env
   ```

### Bước 3: Cấu hình Server (proxy)

Thêm `LOCATIONIQ_API_KEY` vào biến môi trường server (xem Bước 6 Firebase ở trên).

## 🚀 Chạy ứng dụng

### Chạy Server (Node.js)

Terminal 1:
```bash
cd server
npm run dev
```

Server sẽ chạy tại `http://localhost:4000`

### Chạy Flutter App

Terminal 2:
```bash
# Liệt kê thiết bị/emulator
flutter devices

# Chạy app
flutter run

# Hoặc chạy ở chế độ release
flutter run --release
```

### Seed dữ liệu mẫu (tùy chọn)

```bash
cd server
npm run seed
# Hoặc
node seed.js
```

Hoặc gọi endpoint seed:
```bash
curl http://localhost:4000/seed
```

## 📁 Cấu trúc thư mục

```
smart-travel-app/
├── lib/                          # Flutter app source code
│   ├── main.dart                 # Entry point, Firebase init
│   ├── screens/                  # UI screens
│   │   ├── login.dart            # Màn hình đăng nhập
│   │   ├── register.dart         # Màn hình đăng ký
│   │   ├── profile.dart          # Màn hình profile
│   │   ├── home_screen.dart      # Màn hình chính
│   │   └── map_screen.dart       # Màn hình bản đồ
│   ├── services/                 # Business logic & API
│   │   ├── auth_service.dart     # Firebase Auth wrapper
│   │   ├── firestore_service.dart # Firestore CRUD
│   │   ├── storage_service.dart  # Firebase Storage
│   │   └── location_service.dart # LocationIQ API
│   └── widgets/                  # Reusable widgets
│       └── autocomplete_search.dart # Widget tìm kiếm
├── server/                       # Node.js backend
│   ├── index.js                  # Express server, routes
│   ├── seed.js                   # Script seed dữ liệu
│   ├── package.json              # Dependencies
│   └── README.md                 # Server docs
├── android/                      # Android config
│   └── app/
│       └── google-services.json  # Firebase config (thêm vào)
├── ios/                          # iOS config
│   └── Runner/
│       └── GoogleService-Info.plist # Firebase config (thêm vào)
├── .env                          # API keys (local, git-ignored)
├── .env.example                  # Template cho .env
├── pubspec.yaml                  # Flutter dependencies
└── README.md                     # File này
```

## 🌐 API Endpoints

### Server (Node.js) - `http://localhost:4000`

#### Health check
```
GET /health
```

#### Places
```
GET  /places              # Lấy danh sách địa điểm
POST /places              # Thêm địa điểm mới
Body: { name, lat, lng, category, ... }
```

#### Itineraries
```
POST /itineraries         # Tạo lộ trình mới
Body: { userId, places[], date, ... }
```

#### LocationIQ Proxy
```
GET /proxy/location/search?q={query}&limit={n}
GET /proxy/location/autocomplete?q={query}&limit={n}
GET /proxy/location/reverse?lat={lat}&lon={lon}
```

#### Seed
```
GET /seed                 # Seed dữ liệu mẫu (dev only)
```

## 🐛 Khắc phục sự cố

### Lỗi: "Frame time is in the future" (Choreographer warning)

**Nguyên nhân**: Timing issue của Android emulator, không phải lỗi code.

**Giải pháp**:
1. Cold boot emulator: AVD Manager → dropdown → **Cold Boot Now**
2. Đổi Graphics: AVD Manager → Edit → Graphics → **Hardware - GLES 2.0**
3. Xem hướng dẫn chi tiết: `fix_emulator_vsync.md`

### Lỗi: Firebase not initialized

**Giải pháp**:
- Đảm bảo đã thêm `google-services.json` (Android) hoặc `GoogleService-Info.plist` (iOS)
- Kiểm tra `android/app/build.gradle.kts` có plugin `google-services`
- Clean và rebuild:
  ```bash
  flutter clean
  flutter pub get
  flutter run
  ```

### Lỗi: LocationIQ API key not found

**Giải pháp**:
- Đảm bảo file `.env` tồn tại ở thư mục gốc project
- Kiểm tra key trong `.env`: `LOCATIONIQ_API_KEY=pk.xxx...`
- Restart app sau khi thêm `.env`

### Lỗi: Server không kết nối Firestore

**Giải pháp**:
- Đảm bảo biến môi trường `GOOGLE_APPLICATION_CREDENTIALS` đã set
- Kiểm tra đường dẫn file service account JSON
- Restart server sau khi set biến môi trường

### Google Maps không hiển thị

**Giải pháp**:
- Cần API key cho Google Maps Android/iOS SDK
- Thêm key vào `android/app/src/main/AndroidManifest.xml`:
  ```xml
  <meta-data
      android:name="com.google.android.geo.API_KEY"
      android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
  ```

## 📚 Tài liệu tham khảo

- [Flutter Documentation](https://docs.flutter.dev)
- [Firebase Documentation](https://firebase.google.com/docs)
- [LocationIQ Documentation](https://locationiq.com/docs)
- [Express.js Guide](https://expressjs.com/en/guide/routing.html)

## 📝 Ghi chú bảo mật

- **KHÔNG** commit các file sau:
  - `.env` (chứa API keys)
  - `google-services.json`
  - `GoogleService-Info.plist`
  - `service-account.json`
- Dùng Firebase Security Rules cho Firestore/Storage
- Dùng server proxy cho LocationIQ thay vì expose key trên client
- Bật rate limiting cho production server

## 🤝 Đóng góp

Mọi đóng góp đều được hoan nghênh! Vui lòng tạo issue hoặc pull request.

## 📄 License

MIT License - xem file LICENSE để biết thêm chi tiết.

---

**Phát triển bởi**: Smart Travel Team  
**Cập nhật lần cuối**: 10/11/2025

