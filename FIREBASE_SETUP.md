# 🔥 Hướng dẫn Cấu hình Firebase Chi tiết

Hướng dẫn từng bước để cấu hình Firebase cho Smart Travel App.

---

## 📋 Mục lục

1. [Tạo Firebase Project](#1-tạo-firebase-project)
2. [Bật Firebase Services](#2-bật-firebase-services)
3. [Cấu hình Android App](#3-cấu-hình-android-app)
4. [Cấu hình iOS App](#4-cấu-hình-ios-app-tùy-chọn)
5. [Tạo Service Account cho Server](#5-tạo-service-account-cho-server)
6. [Cấu hình biến môi trường](#6-cấu-hình-biến-môi-trường)
7. [Kiểm tra cấu hình](#7-kiểm-tra-cấu-hình)

---

## 1. Tạo Firebase Project

### Bước 1.1: Truy cập Firebase Console

1. Mở trình duyệt và truy cập: **https://console.firebase.google.com**
2. Đăng nhập bằng tài khoản Google của bạn

### Bước 1.2: Tạo Project mới

1. Click nút **"Add project"** (hoặc **"Thêm dự án"**)
2. Nhập tên project: `smart-travel-app` (hoặc tên bạn muốn)
3. Click **"Continue"**
4. **Google Analytics**: Bật hoặc tắt tùy ý (khuyến nghị: **bật**)
   - Nếu bật: chọn hoặc tạo Analytics account
5. Click **"Create project"**
6. Đợi Firebase tạo project (khoảng 30 giây - 1 phút)
7. Click **"Continue"** khi hoàn tất

✅ **Hoàn thành**: Bạn đã có Firebase project!

---

## 2. Bật Firebase Services

### 2.1: Bật Authentication (Xác thực)

1. Trong Firebase Console, click menu bên trái → **"Authentication"**
2. Click nút **"Get started"**
3. Chọn tab **"Sign-in method"**
4. Tìm **"Email/Password"** trong danh sách
5. Click vào **"Email/Password"**
6. Bật toggle **"Enable"**
7. Click **"Save"**

✅ **Hoàn thành**: Đã bật Email/Password authentication!

**Tùy chọn thêm**: Bạn có thể bật thêm Google, Facebook, Phone nếu muốn.

---

### 2.2: Tạo Firestore Database

1. Menu bên trái → **"Firestore Database"**
2. Click **"Create database"**
3. **Security rules**: Chọn **"Start in test mode"** (để phát triển)
   - ⚠️ **Lưu ý**: Test mode cho phép đọc/ghi tự do. Sẽ cấu hình rules an toàn sau.
4. Click **"Next"**
5. **Location**: Chọn region gần nhất với người dùng
   - Khuyến nghị: `asia-southeast1` (Singapore) cho Việt Nam
6. Click **"Enable"**
7. Đợi Firestore khởi tạo (khoảng 1-2 phút)

✅ **Hoàn thành**: Firestore Database đã sẵn sàng!

---

### 2.3: Bật Firebase Storage

1. Menu bên trái → **"Storage"**
2. Click **"Get started"**
3. **Security rules**: Chọn **"Start in test mode"**
4. Click **"Next"**
5. **Location**: Chọn cùng region với Firestore
6. Click **"Done"**

✅ **Hoàn thành**: Firebase Storage đã sẵn sàng!

---

## 3. Cấu hình Android App

### Bước 3.1: Thêm Android App vào Firebase

1. Trong Firebase Console, click biểu tượng **Android** (hoặc **"Add app"** → Android)
2. Điền thông tin:

   **Android package name**: 
   ```
   com.example.smart_travel_app
   ```
   
   > 💡 **Cách tìm package name của bạn**:
   > - Mở file: `android/app/build.gradle.kts`
   > - Tìm dòng: `namespace = "com.example.smart_travel_app"`
   > - Copy package name đó

   **App nickname** (tùy chọn):
   ```
   Smart Travel App
   ```

   **Debug signing certificate SHA-1** (tùy chọn - bỏ qua nếu chỉ test):
   - Để trống nếu chưa cần (có thể thêm sau cho Google Sign-In)

3. Click **"Register app"**

---

### Bước 3.2: Tải và cấu hình google-services.json

1. Firebase sẽ hiển thị nút **"Download google-services.json"**
2. Click để tải file
3. **Copy file vào project**:

   **Windows (PowerShell)**:
   ```powershell
   # Giả sử file tải về nằm ở Downloads
   Copy-Item "$env:USERPROFILE\Downloads\google-services.json" "C:\Users\ASUS\smart-travel-app\android\app\"
   ```

   **Hoặc copy thủ công**:
   - Mở thư mục Downloads
   - Copy file `google-services.json`
   - Paste vào: `C:\Users\ASUS\smart-travel-app\android\app\`

4. **Xác nhận vị trí file**:
   ```
   smart-travel-app/
   └── android/
       └── app/
           └── google-services.json  ← File phải ở đây!
   ```

---

### Bước 3.3: Thêm Firebase SDK vào Gradle

> 💡 **Quan trọng**: Bạn cần thêm plugin Google Services và Firebase SDK vào file Gradle để ứng dụng có thể đọc `google-services.json`.

#### File 1: `android/build.gradle.kts` (Cấp dự án)

Mở file:
```powershell
code android/build.gradle.kts
```

**Thêm plugin Google Services vào block `plugins`** (ở đầu file):

```kotlin
plugins {
    // ... các plugin có sẵn
    
    // Thêm plugin Google Services (áp dụng = false để không apply ở cấp root)
    id("com.google.gms.google-services") version "4.4.4" apply false
}
```

**Ví dụ file hoàn chỉnh**:
```kotlin
plugins {
    id("com.android.application") version "8.1.0" apply false
    id("org.jetbrains.kotlin.android") version "1.9.0" apply false
    id("com.google.gms.google-services") version "4.4.4" apply false  // ← Thêm dòng này
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
```

> 📝 **Giải thích**: `apply false` có nghĩa là plugin được khai báo ở đây nhưng sẽ được áp dụng trong file `app/build.gradle.kts` sau.

---

#### File 2: `android/app/build.gradle.kts` (Cấp ứng dụng)

Mở file:
```powershell
code android/app/build.gradle.kts
```

**Bước 2a: Thêm plugin vào block `plugins`** (ở đầu file):

```kotlin
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    
    // Thêm plugin Google Services
    id("com.google.gms.google-services")  // ← Thêm dòng này
}
```

**Bước 2b: Thêm Firebase dependencies** (trong block `dependencies`):

```kotlin
dependencies {
    // ... dependencies có sẵn của Flutter
    
    // Nhập Firebase BoM (Bill of Materials) - quản lý phiên bản tự động
    implementation(platform("com.google.firebase:firebase-bom:34.5.0"))
    
    // Firebase Analytics (tùy chọn nhưng khuyến nghị)
    implementation("com.google.firebase:firebase-analytics")
    
    // Các Firebase services khác sẽ được thêm tự động bởi FlutterFire plugins
    // Không cần thêm thủ công vì Flutter đã quản lý qua pubspec.yaml
}
```

**Ví dụ file app/build.gradle.kts hoàn chỉnh**:
```kotlin
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // ← Plugin Google Services
}

android {
    namespace = "com.example.smart_travel_app"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.example.smart_travel_app"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:34.5.0"))
    implementation("com.google.firebase:firebase-analytics")
}
```

---

#### Bước 3.4: Đồng bộ Gradle

Sau khi chỉnh sửa, đồng bộ hóa Gradle:

**Cách 1: Từ Android Studio**
1. Mở Android Studio
2. File → Open → chọn thư mục `android/`
3. Click **"Sync Now"** (thanh vàng ở trên)
4. Đợi Gradle sync xong

**Cách 2: Từ terminal**
```powershell
cd android
.\gradlew build
```

**Cách 3: Từ Flutter (clean build)**
```powershell
flutter clean
flutter pub get
flutter build apk --debug
```

> ⚠️ **Lưu ý**: Nếu gặp lỗi "Plugin not found" hoặc "Sync failed", hãy:
> 1. Kiểm tra lại syntax Kotlin trong file `.kts`
> 2. Đảm bảo `google-services.json` đã copy vào `android/app/`
> 3. Chạy `flutter clean` và thử lại

---

### Bước 3.4: Quay lại Firebase Console

1. Click **"Next"** trong Firebase Console
2. Click **"Next"** lần nữa (bỏ qua phần SDK)
3. Click **"Continue to console"**

✅ **Hoàn thành**: Android app đã được cấu hình!

---

## 4. Cấu hình iOS App (Tùy chọn)

> ⚠️ **Chỉ làm nếu bạn muốn build cho iOS**

### Bước 4.1: Thêm iOS App vào Firebase

1. Firebase Console → Click biểu tượng **iOS** (hoặc **"Add app"** → iOS)
2. Điền thông tin:

   **iOS bundle ID**:
   ```
   com.example.smartTravelApp
   ```
   
   > 💡 **Cách tìm bundle ID**:
   > - Mở `ios/Runner.xcodeproj` trong Xcode
   > - Chọn Runner → General → Bundle Identifier
   > - Hoặc xem trong `ios/Runner/Info.plist`

   **App nickname**: `Smart Travel App`

3. Click **"Register app"**

---

### Bước 4.2: Tải và cấu hình GoogleService-Info.plist

1. Click **"Download GoogleService-Info.plist"**
2. Copy file vào project:

   **Cách 1: Dùng Xcode (Khuyến nghị)**:
   - Mở `ios/Runner.xcworkspace` trong Xcode
   - Kéo file `GoogleService-Info.plist` vào folder `Runner/` trong Xcode
   - ✅ Check: **"Copy items if needed"**
   - ✅ Check: **Target "Runner"**
   - Click **"Finish"**

   **Cách 2: Copy thủ công**:
   - Copy file vào: `ios/Runner/GoogleService-Info.plist`

3. Click **"Next"** → **"Next"** → **"Continue to console"**

✅ **Hoàn thành**: iOS app đã được cấu hình!

---

## 5. Tạo Service Account cho Server

Server Node.js cần Service Account để truy cập Firestore với quyền admin.

### Bước 5.1: Tạo Service Account

1. Firebase Console → Click **⚙️ (Settings)** bên cạnh "Project Overview"
2. Chọn **"Project settings"**
3. Chọn tab **"Service accounts"**
4. Click **"Generate new private key"**
5. Một popup hiện lên, click **"Generate key"**
6. File JSON sẽ được tải về (tên dạng: `smart-travel-app-xxxxx-firebase-adminsdk-xxxxx.json`)

⚠️ **Quan trọng**: File này chứa thông tin nhạy cảm! **KHÔNG** commit lên Git!

---

### Bước 5.2: Lưu file Service Account

1. **Đổi tên file** (tùy chọn, dễ nhớ hơn):
   ```powershell
   # Giả sử file tải về ở Downloads
   cd $env:USERPROFILE\Downloads
   Rename-Item "smart-travel-app-*-firebase-adminsdk-*.json" "firebase-service-account.json"
   ```

2. **Copy vào thư mục server**:
   ```powershell
   Copy-Item "$env:USERPROFILE\Downloads\firebase-service-account.json" "C:\Users\ASUS\smart-travel-app\server\"
   ```

3. **Xác nhận vị trí**:
   ```
   smart-travel-app/
   └── server/
       ├── index.js
       ├── package.json
       └── firebase-service-account.json  ← File phải ở đây!
   ```

4. **Thêm vào .gitignore** (đảm bảo không commit):
   
   Mở `server/.gitignore` (tạo mới nếu chưa có):
   ```
   node_modules/
   .env
   firebase-service-account.json
   *.json
   ```

✅ **Hoàn thành**: Service Account đã sẵn sàng!

---

## 6. Cấu hình biến môi trường

### 6.1: Tạo file .env cho Flutter app

1. **Copy file mẫu**:
   ```powershell
   cd C:\Users\ASUS\smart-travel-app
   Copy-Item ".env.example" ".env"
   ```

2. **Mở file .env** và điền API keys:
   ```powershell
   code .env
   ```

   Nội dung file `.env`:
   ```env
   # LocationIQ API Key (lấy từ https://locationiq.com)
   LOCATIONIQ_API_KEY=pk.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   ```

3. **Lưu file**

---

### 6.2: Cấu hình biến môi trường cho Server

Server cần 2 biến môi trường:
- `GOOGLE_APPLICATION_CREDENTIALS`: Đường dẫn đến service account JSON
- `LOCATIONIQ_API_KEY`: API key của LocationIQ

#### Cách 1: Dùng file .env trong server (Khuyến nghị)

1. **Tạo file `.env` trong thư mục `server/`**:
   ```powershell
   cd C:\Users\ASUS\smart-travel-app\server
   New-Item -ItemType File -Name ".env"
   code .env
   ```

2. **Thêm nội dung**:
   ```env
   # Firebase Service Account
   GOOGLE_APPLICATION_CREDENTIALS=./firebase-service-account.json
   
   # LocationIQ API Key
   LOCATIONIQ_API_KEY=pk.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   
   # Server Port
   PORT=4000
   ```

3. **Cài package dotenv**:
   ```powershell
   npm install dotenv
   ```

4. **Cập nhật `server/index.js`** (thêm ở đầu file):
   ```javascript
   require('dotenv').config();
   ```

#### Cách 2: Set biến môi trường Windows (cho session hiện tại)

**PowerShell**:
```powershell
# Set biến môi trường (chỉ tồn tại trong session hiện tại)
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\Users\ASUS\smart-travel-app\server\firebase-service-account.json"
$env:LOCATIONIQ_API_KEY = "pk.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
$env:PORT = "4000"

# Kiểm tra
echo $env:GOOGLE_APPLICATION_CREDENTIALS
```

#### Cách 3: Set biến môi trường Windows (vĩnh viễn)

**PowerShell (Run as Administrator)**:
```powershell
# Set vĩnh viễn cho user hiện tại
[System.Environment]::SetEnvironmentVariable("GOOGLE_APPLICATION_CREDENTIALS", "C:\Users\ASUS\smart-travel-app\server\firebase-service-account.json", "User")
[System.Environment]::SetEnvironmentVariable("LOCATIONIQ_API_KEY", "pk.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx", "User")

# Restart PowerShell sau khi set
```

**Hoặc dùng GUI**:
1. Nhấn `Win + X` → **System**
2. Click **"Advanced system settings"**
3. Click **"Environment Variables"**
4. Trong **"User variables"**, click **"New"**
5. Thêm:
   - Variable name: `GOOGLE_APPLICATION_CREDENTIALS`
   - Variable value: `C:\Users\ASUS\smart-travel-app\server\firebase-service-account.json`
6. Làm tương tự cho `LOCATIONIQ_API_KEY`

✅ **Hoàn thành**: Biến môi trường đã được cấu hình!

---

## 7. Kiểm tra cấu hình

### 7.1: Kiểm tra cấu hình Flutter

```powershell
cd C:\Users\ASUS\smart-travel-app

# Kiểm tra file google-services.json tồn tại
Test-Path "android\app\google-services.json"
# Output: True (nếu OK)

# Kiểm tra .env tồn tại
Test-Path ".env"
# Output: True (nếu OK)

# Clean và get packages
flutter clean
flutter pub get
```

---

### 7.2: Kiểm tra cấu hình Server

```powershell
cd C:\Users\ASUS\smart-travel-app\server

# Kiểm tra service account tồn tại
Test-Path "firebase-service-account.json"
# Output: True (nếu OK)

# Kiểm tra .env tồn tại (nếu dùng dotenv)
Test-Path ".env"
# Output: True (nếu OK)

# Kiểm tra biến môi trường (nếu set bằng PowerShell)
echo $env:GOOGLE_APPLICATION_CREDENTIALS
# Output: C:\Users\ASUS\smart-travel-app\server\firebase-service-account.json

# Cài dependencies
npm install
```

---

### 7.3: Test chạy Server

```powershell
cd C:\Users\ASUS\smart-travel-app\server

# Chạy server
npm run dev
```

**Kết quả mong đợi**:
```
Server listening on 4000
```

**Nếu lỗi**: Xem phần [Khắc phục sự cố](#khắc-phục-sự-cố) bên dưới.

Test endpoint:
```powershell
# Mở terminal khác hoặc trình duyệt
curl http://localhost:4000/health
# Hoặc mở browser: http://localhost:4000/health
```

**Kết quả mong đợi**:
```json
{"status":"ok"}
```

---

### 7.4: Test chạy Flutter App

```powershell
cd C:\Users\ASUS\smart-travel-app

# Kiểm tra devices
flutter devices

# Chạy app
flutter run
```

**Kết quả mong đợi**:
- App build thành công
- Không có lỗi Firebase initialization
- Màn hình Login hiển thị

---

## Khắc phục sự cố

### ❌ Lỗi: "google-services.json not found"

**Giải pháp**:
```powershell
# Kiểm tra file có đúng vị trí
Test-Path "android\app\google-services.json"

# Nếu False, copy lại file
Copy-Item "$env:USERPROFILE\Downloads\google-services.json" "android\app\"
```

---

### ❌ Lỗi: "GOOGLE_APPLICATION_CREDENTIALS not set"

**Giải pháp**:
```powershell
# Set lại biến môi trường
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\Users\ASUS\smart-travel-app\server\firebase-service-account.json"

# Kiểm tra
echo $env:GOOGLE_APPLICATION_CREDENTIALS
```

Hoặc dùng file `.env` trong server (xem Cách 1 ở Bước 6.2).

---

### ❌ Lỗi: "Firebase app not initialized"

**Giải pháp**:
1. Đảm bảo `google-services.json` có trong `android/app/`
2. Clean và rebuild:
   ```powershell
   flutter clean
   flutter pub get
   flutter run
   ```

---

### ❌ Lỗi: "LocationIQ API key not found"

**Giải pháp**:
```powershell
# Kiểm tra file .env tồn tại
Test-Path ".env"

# Mở và kiểm tra nội dung
code .env
```

Đảm bảo có dòng:
```
LOCATIONIQ_API_KEY=pk.xxxxxxxx...
```

---

## 🎉 Hoàn tất!

Bây giờ bạn đã cấu hình xong Firebase! Các bước tiếp theo:

1. ✅ Chạy server: `cd server && npm run dev`
2. ✅ Chạy app: `flutter run`
3. ✅ Seed dữ liệu mẫu: `cd server && npm run seed`
4. ✅ Test đăng ký/đăng nhập trong app

---

## 📚 Tài liệu tham khảo

- [Firebase Console](https://console.firebase.google.com)
- [FlutterFire Documentation](https://firebase.flutter.dev)
- [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup)
- [LocationIQ Documentation](https://locationiq.com/docs)

---

**Lưu ý bảo mật**:
- ❌ **KHÔNG** commit các file sau lên Git:
  - `google-services.json`
  - `GoogleService-Info.plist`
  - `firebase-service-account.json`
  - `.env`
- ✅ Các file này đã được thêm vào `.gitignore`

---

**Cần trợ giúp?** Xem thêm trong file `README.md` hoặc liên hệ team.
