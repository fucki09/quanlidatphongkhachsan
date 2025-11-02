# 🏨 Hệ Thống Quản Lý Đặt Phòng Khách Sạn

Ứng dụng Flutter quản lý đặt phòng khách sạn với đầy đủ chức năng cho khách hàng, nhân viên và quản trị viên.

## 📱 Tính Năng Chính

### 👤 Cho Khách Hàng
- ✅ Tìm kiếm và xem danh sách khách sạn
- ✅ Xem chi tiết khách sạn (hình ảnh, đánh giá, tiện ích)
- ✅ Đặt phòng với kiểm tra phòng trống tự động
- ✅ Chống đặt trùng phòng - Logic thông minh
- ✅ Quản lý lịch sử đặt phòng
- ✅ Xem thông tin chi tiết phòng đã đặt
- ✅ Đánh giá và nhận xét khách sạn
- ✅ Lưu khách sạn yêu thích
- ✅ Xem vị trí khách sạn trên bản đồ

### 👨‍💼 Cho Nhân Viên
- ✅ Xem tất cả đặt phòng
- ✅ Check-in/Check-out khách hàng
- ✅ Xem thông tin khách hàng chi tiết

### 🔐 Cho Quản Trị Viên
- ✅ Dashboard quản lý
- ✅ Quản lý khách sạn (thêm, sửa, xóa)
- ✅ Quản lý loại phòng (thêm, sửa, xóa loại phòng)
- ✅ Quản lý nhân viên
- ✅ Quản lý đặt phòng
- ✅ Báo cáo và thống kê

## 🛠️ Công Nghệ Sử Dụng

- **Framework**: Flutter
- **Backend**: Firebase (Firestore)
- **Authentication**: Firebase Auth
- **Database**: Cloud Firestore
- **Maps**: Google Maps API
- **Language**: Dart

## 📋 Yêu Cầu

- Flutter SDK (3.35.3 hoặc mới hơn)
- Dart SDK
- Firebase account
- Android Studio / VS Code

## 🚀 Cài Đặt

1. Clone repository:
```bash
git clone <github-repo-url>
cd quanlidatphongkhachsan
```

2. Cài đặt dependencies:
```bash
flutter pub get
```

3. Cấu hình Firebase:
   - Tạo project trên Firebase Console
   - Tải file `google-services.json` (Android) và `GoogleService-Info.plist` (iOS)
   - Đặt vào thư mục tương ứng

4. Chạy ứng dụng:
```bash
flutter run
```

## 📁 Cấu Trúc Thư Mục

```
lib/
├── models/          # Models (Booking, Hotel, User, etc.)
├── services/        # Services (BookingService, HotelService, etc.)
├── ui/
│   └── screens/    # Các màn hình của ứng dụng
└── global.dart      # Global state
```

## 🔑 Tính Năng Đặc Biệt

### Logic Chống Đặt Trùng Phòng
- Kiểm tra phòng trống theo thời gian thực
- Đọc dữ liệu từ Firebase
- Phát hiện overlap ngày chính xác
- Ngăn chặn đặt phòng trùng thời gian

### Quản Lý Phòng Thông Minh
- Hiển thị số phòng còn trống
- Cảnh báo khi phòng sắp hết
- Kiểm tra availability tự động

### UI/UX Hiện Đại
- Material Design 3
- Responsive design
- Dark/Light theme support
- Animations mượt mà

## 📸 Hình Ảnh

_(Thêm screenshots của ứng dụng tại đây)_

## 👥 Đóng Góp

Mọi đóng góp đều được chào đón! Vui lòng tạo Issue hoặc Pull Request.

## 📄 License

Dự án này được tạo cho mục đích học tập và nghiên cứu.

## 📞 Liên Hệ

Nếu có thắc mắc hoặc góp ý, vui lòng tạo Issue trên GitHub.

---

**Lưu ý**: Đảm bảo đã cấu hình Firebase đúng cách trước khi chạy ứng dụng.
