# ✅ Checklist Cấu hình Firebase - Kiểm tra nhanh

## 📋 Danh sách kiểm tra

### 1. File Gradle đã được cập nhật

- [x] `android/build.gradle.kts` — đã thêm plugin Google Services
- [x] `android/app/build.gradle.kts` — đã thêm plugin và Firebase BoM
- [x] Đã chạy `flutter clean` và `flutter pub get`

### 2. Các file cần kiểm tra

Chạy lệnh sau để kiểm tra file tồn tại:

```powershell
# Kiểm tra google-services.json
Test-Path "android\app\google-services.json"
# Kết quả mong đợi: True

# Kiểm tra .env
Test-Path ".env"
# Kết quả mong đợi: True

# Kiểm tra service account (server)
Test-Path "server\firebase-service-account.json"
# Kết quả mong đợi: True (nếu đã setup server)
```

### 3. Nội dung file Gradle

#### `android/build.gradle.kts` phải có:

```kotlin
plugins {
    id("com.google.gms.google-services") version "4.4.4" apply false
}
```

#### `android/app/build.gradle.kts` phải có:

**Trong block plugins:**
```kotlin
id("com.google.gms.google-services")
```

**Trong block dependencies:**
```kotlin
implementation(platform("com.google.firebase:firebase-bom:34.5.0"))
implementation("com.google.firebase:firebase-analytics")
```

### 4. Kiểm tra build (không cần chạy, chỉ để test)

```powershell
# Build debug APK để test Gradle config
flutter build apk --debug
```

Nếu build thành công → Cấu hình OK!

Nếu lỗi → Xem phần khắc phục bên dưới.

---

## 🔧 Lệnh hữu ích

### Xem nội dung file Gradle

```powershell
# Xem file root
code android\build.gradle.kts

# Xem file app
code android\app\build.gradle.kts
```

### Kiểm tra package name

```powershell
# Mở file và tìm namespace
code android\app\build.gradle.kts
# Tìm dòng: namespace = "com.example.smart_travel_app"
```

### Clean và rebuild

```powershell
flutter clean
flutter pub get
```

---

## ❌ Khắc phục lỗi thường gặp

### Lỗi: "Plugin with id 'com.google.gms.google-services' not found"

**Nguyên nhân**: Chưa thêm plugin vào `android/build.gradle.kts`

**Giải pháp**:
1. Mở `android/build.gradle.kts`
2. Thêm vào đầu file:
   ```kotlin
   plugins {
       id("com.google.gms.google-services") version "4.4.4" apply false
   }
   ```
3. Lưu file và chạy `flutter clean`

---

### Lỗi: "File google-services.json is missing"

**Giải pháp**:
```powershell
# Kiểm tra file tồn tại
Test-Path "android\app\google-services.json"

# Nếu False, copy lại từ Downloads
Copy-Item "$env:USERPROFILE\Downloads\google-services.json" "android\app\"
```

---

### Lỗi: "Namespace not specified"

**Giải pháp**:
Mở `android/app/build.gradle.kts` và đảm bảo có:
```kotlin
android {
    namespace = "com.example.smart_travel_app"
    // ...
}
```

---

### Lỗi khi build: "Execution failed for task ':app:processDebugGoogleServices'"

**Nguyên nhân**: Package name trong `google-services.json` không khớp với `applicationId`

**Giải pháp**:
1. Mở `google-services.json`
2. Tìm `"package_name"`: phải là `"com.example.smart_travel_app"`
3. Mở `android/app/build.gradle.kts`
4. Tìm `applicationId`: phải là `"com.example.smart_travel_app"`
5. Hai giá trị phải giống nhau!

Nếu khác nhau:
- Hoặc tạo lại app trên Firebase Console với package name đúng
- Hoặc đổi `applicationId` trong `build.gradle.kts` (không khuyến nghị)

---

## ✅ Xác nhận hoàn tất

Khi tất cả các bước trên hoàn thành, bạn có thể:

1. ✅ Chạy app: `flutter run`
2. ✅ Không có lỗi Firebase initialization
3. ✅ Màn hình Login hiển thị
4. ✅ Có thể đăng ký/đăng nhập (sau khi setup Firebase Auth)

---

## 📚 Tài liệu chi tiết

- **Hướng dẫn đầy đủ**: Xem file `FIREBASE_SETUP.md`
- **README chính**: Xem file `README.md`
- **Server setup**: Xem file `server/README.md`

---

**Cập nhật lần cuối**: 10/11/2025
