# Hướng dẫn khắc phục cảnh báo Choreographer "Frame time in the future" trên Android Emulator

## Tình trạng hiện tại
- ✅ Code không có lỗi compile/lint
- ⚠️ Cảnh báo Choreographer xuất hiện trên emulator (không phải lỗi code)
- 🔧 Đã khởi động lại ADB server

## Các bước khắc phục nhanh (thực hiện theo thứ tự)

### 1. Cold Boot Emulator (Khuyến nghị thực hiện đầu tiên)
1. Mở Android Studio
2. Vào **Tools → AVD Manager**
3. Tìm emulator đang dùng (emulator-5554)
4. Click mũi tên dropdown bên cạnh → chọn **"Cold Boot Now"**
5. Đợi emulator khởi động lại và thử chạy app

### 2. Thay đổi chế độ Graphics (nếu Cold Boot chưa giải quyết)
1. AVD Manager → click **Edit** (biểu tượng bút chì)
2. Tìm **Emulated Performance → Graphics**
3. Thử các chế độ sau:
   - Nếu đang dùng **"Automatic"** → đổi sang **"Hardware - GLES 2.0"**
   - Nếu đang dùng **"Hardware"** → thử **"Software - GLES 2.0"** (chậm hơn nhưng ổn định hơn)
4. Click **Finish** → Cold Boot lại emulator

### 3. Wipe Data (nếu vẫn còn cảnh báo)
1. AVD Manager → dropdown → **"Wipe Data"**
2. Confirm xóa
3. Cold Boot lại
4. Chạy lại app

### 4. Cập nhật Android Emulator
1. Android Studio → **Tools → SDK Manager**
2. Tab **SDK Tools**
3. Tìm **"Android Emulator"** → check update nếu có
4. Click **Apply** để cập nhật

### 5. Kiểm tra trên thiết bị thật (để xác nhận)
- Nếu có điện thoại Android, kết nối USB và chạy `flutter run`
- Nếu cảnh báo không xuất hiện trên thiết bị thật → vấn đề chỉ từ emulator (có thể bỏ qua)

## Lệnh hữu ích để kiểm tra

```powershell
# Xem log Choreographer
adb logcat -s Choreographer

# Kiểm tra frame stats
adb shell dumpsys gfxinfo com.example.smart_travel_app framestats

# Restart ADB (đã thực hiện)
adb kill-server
adb start-server

# Chạy Flutter ở chế độ profile (để thu thập performance data)
flutter run --profile
```

## Kết luận
- Cảnh báo này **không phải lỗi nghiêm trọng** nếu UI chạy mượt
- Thường xảy ra do timing/vsync mismatch giữa emulator và host
- Khuyến nghị: **Cold Boot + đổi Graphics mode sang Hardware**
- Nếu UI không giật lag → có thể tiếp tục phát triển bình thường

## Tối ưu code Flutter (phòng ngừa)
- Tránh blocking operations trong `build()`, `initState()`
- Dùng `compute()` hoặc `Isolate` cho xử lý nặng
- Dùng `const` widget khi có thể
- Test performance bằng Flutter DevTools

---
**Ghi chú:** Đã khởi động lại ADB server. Hãy thử Cold Boot emulator như hướng dẫn ở bước 1.
