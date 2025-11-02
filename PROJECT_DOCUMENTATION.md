# 📄 Tài Liệu Dự Án: Hệ Thống Quản Lý Đặt Phòng Khách Sạn

## 🔗 Link GitHub Repository

**Repository Public:** https://github.com/fucki09/quanlidatphongkhachsan

---

## 📋 Tổng Quan Dự Án

### Tên Dự Án
**Hệ Thống Quản Lý Đặt Phòng Khách Sạn (Hotel Booking Management System)**

### Mô Tả
Ứng dụng Flutter quản lý đặt phòng khách sạn với đầy đủ chức năng cho 3 loại người dùng:
- **Khách hàng (Customer)**: Tìm kiếm, đặt phòng, xem lịch sử
- **Nhân viên (Employee)**: Check-in/Check-out khách hàng
- **Quản trị viên (Admin)**: Quản lý toàn bộ hệ thống

---

## 🛠️ Công Nghệ Sử Dụng

### Frontend
- **Framework**: Flutter 3.35.3
- **Language**: Dart
- **UI/UX**: Material Design 3
- **Platform**: Android, iOS, Web, Windows, macOS, Linux

### Backend
- **Database**: Firebase Firestore
- **Authentication**: Firebase Auth
- **Storage**: Cloud Firestore
- **Maps**: Google Maps API
- **Real-time**: Firebase Realtime Database (cho chat)

---

## 📱 Tính Năng Chính

### 1. Cho Khách Hàng
✅ **Tìm kiếm & Xem khách sạn**
- Tìm kiếm theo tên, địa điểm, thành phố
- Xem danh sách khách sạn với hình ảnh
- Xem chi tiết: đánh giá, tiện ích, bản đồ vị trí

✅ **Đặt phòng thông minh**
- Chọn loại phòng, ngày check-in/check-out
- **Kiểm tra phòng trống tự động** theo thời gian thực
- **Chống đặt trùng phòng** - Logic thông minh đảm bảo không đặt trùng
- Tính tổng tiền tự động
- Thanh toán (giả lập)

✅ **Quản lý đặt phòng**
- Xem lịch sử đặt phòng
- Xem chi tiết booking với **thông tin phòng đầy đủ**:
  - Tên loại phòng, mô tả
  - Diện tích, loại giường
  - Số khách tối đa, giá/đêm
  - Tiện ích (amenities)
- Đánh giá và nhận xét khách sạn

✅ **Tiện ích khác**
- Lưu khách sạn yêu thích
- Xem vị trí khách sạn trên bản đồ
- Chat với khách sạn

### 2. Cho Nhân Viên
✅ **Quản lý đặt phòng**
- Xem tất cả bookings của khách sạn
- Check-in/Check-out khách hàng
- Xem thông tin khách hàng chi tiết

### 3. Cho Quản Trị Viên
✅ **Dashboard quản lý**
- Tổng quan hệ thống

✅ **Quản lý khách sạn**
- Thêm, sửa, xóa khách sạn
- Quản lý thông tin: tên, địa chỉ, mô tả, hình ảnh, tiện ích
- Quản lý vị trí trên bản đồ

✅ **Quản lý loại phòng**
- Thêm, sửa, xóa loại phòng cho từng khách sạn
- Quản lý: giá, số phòng, diện tích, loại giường, tiện ích

✅ **Quản lý nhân viên**
- Tạo tài khoản nhân viên
- Phân quyền (Admin/Employee/Customer)

✅ **Quản lý đặt phòng & Báo cáo**
- Xem tất cả bookings
- Báo cáo và thống kê doanh thu

---

## 🎯 Tính Năng Đặc Biệt

### 1. Logic Chống Đặt Trùng Phòng
- ✅ Đọc dữ liệu từ Firebase real-time
- ✅ Kiểm tra phòng trống theo thời gian chính xác
- ✅ Phát hiện overlap ngày (check-in/check-out)
- ✅ Ngăn chặn đặt phòng trùng thời gian
- ✅ Đếm số phòng đã đặt và so sánh với tổng số phòng

### 2. Quản Lý Phòng Thông Minh
- Hiển thị số phòng còn trống theo thời gian
- Cảnh báo khi phòng sắp hết
- Kiểm tra availability tự động khi chọn ngày

### 3. UI/UX Hiện Đại
- Material Design 3
- Responsive design
- Animations mượt mà
- Hỗ trợ tiếng Việt

---

## 📁 Cấu Trúc Dự Án

```
lib/
├── models/          # Data models
│   ├── booking.dart
│   ├── hotel.dart
│   ├── user.dart
│   ├── review.dart
│   └── ...
├── services/        # Business logic
│   ├── booking_service.dart
│   ├── hotel_service.dart
│   ├── auth_service.dart
│   └── ...
├── ui/
│   ├── screens/    # UI screens
│   │   ├── home_screen.dart
│   │   ├── booking_screen.dart
│   │   ├── bookings_list.dart
│   │   ├── admin_dashboard.dart
│   │   └── ...
│   └── widgets/    # Reusable widgets
└── global.dart      # Global state
```

---

## 🚀 Cài Đặt & Chạy

### Yêu Cầu
- Flutter SDK 3.35.3+
- Dart SDK
- Firebase account
- Android Studio / VS Code

### Các Bước

1. **Clone repository:**
```bash
git clone https://github.com/fucki09/quanlidatphongkhachsan.git
cd quanlidatphongkhachsan
```

2. **Cài đặt dependencies:**
```bash
flutter pub get
```

3. **Cấu hình Firebase:**
   - Tạo project trên Firebase Console
   - Tải file `google-services.json` (Android)
   - Tải file `GoogleService-Info.plist` (iOS)
   - Đặt vào thư mục tương ứng

4. **Chạy ứng dụng:**
```bash
flutter run
```

---

## 📊 Database Structure

### Collections trong Firestore:

1. **hotels** - Thông tin khách sạn
2. **bookings** - Đặt phòng
3. **users** - Người dùng
4. **reviews** - Đánh giá
5. **messages** - Tin nhắn (Realtime Database)

### Các trường quan trọng trong Booking:
- `hotelId`: ID khách sạn
- `roomTypeId`: ID loại phòng
- `roomTypeName`: Tên loại phòng
- `checkIn`: Ngày check-in
- `checkOut`: Ngày check-out
- `price`: Tổng giá

---

## 🔐 Phân Quyền Người Dùng

1. **Customer (Khách hàng)**
   - Xem và đặt phòng
   - Xem lịch sử booking của mình
   - Đánh giá khách sạn

2. **Employee (Nhân viên)**
   - Xem tất cả bookings
   - Check-in/Check-out
   - Xem thông tin khách hàng

3. **Admin (Quản trị viên)**
   - Tất cả quyền của Employee
   - Quản lý khách sạn
   - Quản lý loại phòng
   - Quản lý nhân viên
   - Xem báo cáo

---

## 🎨 Screenshots

_(Thêm screenshots của ứng dụng tại đây nếu có)_

---

## 📝 Các Tính Năng Nổi Bật

1. ✅ **Kiểm tra phòng trống real-time** - Đảm bảo chính xác
2. ✅ **Chống đặt trùng** - Logic overlap thông minh
3. ✅ **Quản lý phòng chi tiết** - Hiển thị đầy đủ thông tin phòng trong booking
4. ✅ **UI/UX hiện đại** - Material Design 3
5. ✅ **Multi-platform** - Chạy trên Android, iOS, Web, Desktop

---

## 🔄 Các Cải Tiến Có Thể Thêm

- [ ] Hủy đặt phòng với chính sách hoàn tiền
- [ ] Thanh toán thực tế (VNPay, MoMo, Stripe)
- [ ] Push notifications
- [ ] Lọc và sắp xếp nâng cao
- [ ] Khuyến mãi và mã giảm giá
- [ ] Email/SMS xác nhận booking
- [ ] Upload hình ảnh trong review
- [ ] Dark mode
- [ ] Đa ngôn ngữ đầy đủ (English)

---

## 👥 Đóng Góp

Mọi đóng góp đều được chào đón! Vui lòng:
1. Fork repository
2. Tạo feature branch
3. Commit changes
4. Push và tạo Pull Request

---

## 📄 License

Dự án này được tạo cho mục đích học tập và nghiên cứu.

---

## 📞 Thông Tin Liên Hệ

- **GitHub**: https://github.com/fucki09/quanlidatphongkhachsan
- **Issues**: https://github.com/fucki09/quanlidatphongkhachsan/issues

---

**Lưu ý**: Đảm bảo đã cấu hình Firebase đúng cách trước khi chạy ứng dụng. Repository đang ở chế độ **Public** để mọi người có thể xem và tham khảo.

---

*Document được tạo tự động - Cập nhật lần cuối: 2025*

