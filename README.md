# 🌍 EcoTrack - Ứng dụng theo dõi Carbon Footprint

> Flutter app đồ án cuối kỳ | Firebase + Riverpod + Gemini AI

Tài liệu này hướng dẫn **từ A-Z**: tính năng, cài đặt môi trường, kết nối Firebase, và sửa các lỗi thường gặp nhất khi setup trên Windows.

---

## 📋 Mục lục

1. [Tính năng](#-tính-năng)
2. [Yêu cầu hệ thống](#1-yêu-cầu-hệ-thống)
3. [Cài đặt project](#2-cài-đặt-project)
4. [Cài Firebase CLI + FlutterFire CLI](#3-cài-firebase-cli--flutterfire-cli)
5. [Kết nối Firebase project](#4-kết-nối-firebase-project)
6. [Bật Authentication + Firestore](#5-bật-authentication--firestore)
7. [Áp dụng Security Rules](#6-áp-dụng-security-rules)
8. [Chạy ứng dụng](#7-chạy-ứng-dụng)
9. [API Key tùy chọn](#8-api-key-tùy-chọn)
10. [Xử lý lỗi thường gặp](#9-xử-lý-lỗi-thường-gặp)
11. [Cấu trúc project](#-cấu-trúc-project)
12. [Hệ số phát thải CO₂](#-hệ-số-phát-thải-co)
13. [Tech Stack](#-tech-stack)

---

## 📋 Tính năng

| Tính năng | Mô tả |
|---|---|
| 🔐 Đăng ký / Đăng nhập | Email + Google Sign-In |
| 📝 Ghi nhật ký hoạt động | 18 loại hoạt động: di chuyển, ăn uống, điện, nước, rác |
| 📍 Tính khoảng cách | Google Maps Distance Matrix API |
| 📊 Biểu đồ thống kê | Bar chart (tuần/tháng) + Pie chart (danh mục) |
| 🏆 Leaderboard | Xếp hạng cộng đồng theo carbon tuần |
| 🤖 Gợi ý AI | Gemini API phân tích và đề xuất hành động xanh |
| ☁️ Thời tiết | OpenWeatherMap ảnh hưởng đến carbon |
| 👤 Hồ sơ | Thống kê cá nhân, thành tựu, streak |

---

## 1. Yêu cầu hệ thống

| Công cụ | Phiên bản khuyên dùng |
|---|---|
| Flutter SDK | 3.x trở lên |
| Android Studio | Bản mới nhất |
| Node.js (để cài Firebase CLI) | LTS — tải tại [nodejs.org](https://nodejs.org) |
| Tài khoản Google (Gmail) | Dùng cho Firebase Console |

---

## 2. Cài đặt project

```powershell
# Giải nén project vào thư mục, ví dụ E:\EcoTrack
cd E:\EcoTrack
flutter pub get
```

> ⚠️ Project chạy trên **Android** hoặc **Web (Chrome)**. **Không chạy trên "Windows (desktop)"** — Firebase không hỗ trợ build native cho Windows, sẽ báo lỗi CMake/timeout khi build (xem mục 9.5).

---

## 3. Cài Firebase CLI + FlutterFire CLI

### 3.1. Cài FlutterFire CLI

```powershell
dart pub global activate flutterfire_cli
```

Sau khi cài xong, PowerShell thường báo:
```
Warning: Pub installs executables into C:\Users\<TenUser>\AppData\Local\Pub\Cache\bin, which is not on your path.
```

**Không cần sửa PATH ngay** — có thể dùng lệnh gọi trực tiếp ở bước 4 nếu lệnh `flutterfire` báo "not recognized".

### 3.2. Cài Firebase CLI (bắt buộc, FlutterFire CLI phụ thuộc vào nó)

**Cách khuyên dùng — qua npm** (cần cài Node.js trước):

```powershell
npm install -g firebase-tools
```

Kiểm tra:
```powershell
firebase --version
```

**Nếu báo lỗi "is not digitally signed / execution policy"** khi chạy `firebase --version`, xem mục [9.3](#93-lỗi-execution-policy-khi-chạy-firebase).

### 3.3. Đăng nhập Firebase

```powershell
firebase login
```

Trình duyệt sẽ mở ra, đăng nhập bằng Gmail. Thấy dòng `Success! Logged in as ...` là xong.

---

## 4. Kết nối Firebase project

**Đứng đúng trong thư mục project** (chứa `pubspec.yaml`) rồi chạy:

```powershell
cd E:\EcoTrack
dart pub global run flutterfire_cli:flutterfire configure
```

> Dùng `dart pub global run flutterfire_cli:flutterfire` thay vì gõ tắt `flutterfire` nếu PATH chưa được cấu hình — cách này luôn chạy được mà không cần sửa PATH.

Làm theo các bước hỏi:
1. **Select a Firebase project** → chọn project có sẵn hoặc **Create a new project**
2. **Which platforms should your configuration support?** → dùng phím mũi tên + phím cách (Space) để tick **android** → Enter

Lệnh này sẽ:
- Tạo file `lib/firebase_options.dart` (đè lên bản placeholder)
- Đăng ký app Android trên Firebase project

### 4.1. Tải `google-services.json` (bước KHÔNG tự động)

`flutterfire configure` không tự copy file này, cần tải thủ công:

1. Vào [Firebase Console](https://console.firebase.google.com) → chọn project của bạn
2. **⚙️ Settings → Project settings**
3. Mục **Your apps** → chọn app Android (`com.example.ecotrack`)
4. Nhấn **google-services.json** để tải
5. Copy file vào: `E:\EcoTrack\android\app\google-services.json` (đè lên file cũ)

---

## 5. Bật Authentication + Firestore

Trong Firebase Console, project của bạn:

### 5.1. Authentication
Sidebar trái → **Security → Authentication → Get started**
Tab **Sign-in method** → bật:
- ✅ **Email/Password**
- ✅ **Google**

### 5.2. Firestore Database
Sidebar trái → **Databases & Storage → Firestore Database → Create database**

- **Edition**: chọn **Standard edition**
- **Location**: chọn `asia-southeast1` (Singapore) hoặc gần Việt Nam nhất
- **Rules**: chọn **Start in production mode** (khuyên dùng — an toàn hơn test mode)

> ❌ **Không bật Firebase Storage** — gói miễn phí (Spark) không còn hỗ trợ Storage miễn phí. App này không dùng Storage, chỉ dùng Firestore.

---

## 6. Áp dụng Security Rules

Vì chọn **Production mode** ở bước 5.2, Firestore sẽ **chặn toàn bộ đọc/ghi** cho đến khi cập nhật rules:

1. Vào Firestore Database → tab **Rules**
2. Xóa nội dung mặc định, dán đoạn sau:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    match /activities/{activityId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }
  }
}
```

3. Nhấn **Publish**

File này cũng có sẵn tại `firestore.rules` trong project — chỉ cần copy-paste y hệt.

---

## 7. Chạy ứng dụng

```powershell
cd E:\EcoTrack
flutter clean
flutter pub get
flutter run
```

Khi được hỏi chọn thiết bị, chọn:
- ✅ **Android Emulator** (Tools → Device Manager → tạo mới nếu chưa có), hoặc
- ✅ Thiết bị Android thật qua USB (đã bật USB debugging), hoặc
- ✅ `flutter run -d chrome` (chạy trên Web, không cần emulator)

- ❌ **Không chọn "Windows (desktop)"**

---

## 8. API Key tùy chọn

App chạy được **ngay cả khi không có** các key dưới đây (tự động dùng mock data). Nếu muốn dữ liệu thật:

Mở `lib/core/constants/app_constants.dart`, điền vào 3 dòng:

```dart
static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';
static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
```

| Key | Lấy tại | Miễn phí? |
|---|---|---|
| Gemini AI | [aistudio.google.com/apikey](https://aistudio.google.com/apikey) | ✅ Có |
| Google Maps | [console.cloud.google.com](https://console.cloud.google.com) (bật Distance Matrix API) | Có $200 free/tháng |
| OpenWeatherMap | [openweathermap.org/api](https://openweathermap.org/api) | ✅ Có |

Kiểm tra key đã nhận chưa: mở app → tab **Cá nhân → Về EcoTrack** → xem mục "Trạng thái API Key".

---

## 9. Xử lý lỗi thường gặp

### 9.1. `'flutterfire' is not recognized`
PATH chưa nhận executable. Dùng cách gọi trực tiếp không cần PATH:
```powershell
dart pub global run flutterfire_cli:flutterfire configure
```

### 9.2. `The FlutterFire CLI currently requires the official Firebase CLI`
Chưa cài Firebase CLI. Cài theo mục [3.2](#32-cài-firebase-cli-bắt-buộc-flutterfire-cli-phụ-thuộc-vào-nó).

### 9.3. Lỗi Execution Policy khi chạy `firebase`
```
firebase.ps1 cannot be loaded... is not digitally signed
```
Mở PowerShell **với quyền Admin**, chạy:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```
Gõ `Y` xác nhận, sau đó mở PowerShell thường và thử lại.

### 9.4. `FlutterAppRequiredException: current directory does not appear to be a Flutter project`
Đang đứng sai thư mục. Chạy `cd E:\EcoTrack` (thư mục chứa `pubspec.yaml`) trước khi chạy `flutterfire configure`.

### 9.5. Lỗi CMake / `dl.google.com` timeout khi build
```
CMake Error ... Download failed: timeout
Host dl.google.com:443 was resolved... schannel: server closed abruptly
```
Đang chạy nhầm target **Windows (desktop)**. Đổi sang **Android Emulator** hoặc `flutter run -d chrome`. Firebase không hỗ trợ build native Windows đầy đủ.

### 9.6. Lỗi `CardTheme can't be assigned to CardThemeData`
Do phiên bản Flutter SDK mới đổi tên class. Project này đã dùng đúng `CardThemeData` — nếu vẫn gặp lỗi, đảm bảo bạn đang dùng đúng bản `app_theme.dart` mới nhất, không phải bản cũ bị merge nhầm.

### 9.7. Hàng loạt lỗi `Target of URI doesn't exist` hoặc `isn't defined for the type 'Object'`
Nguyên nhân: project bị merge/copy đè thay vì thay thế sạch, dẫn đến tồn tại đồng thời `lib/...` và `lib/lib/...` với 2 phiên bản code khác nhau.

**Cách sửa triệt để:**
1. Đóng Android Studio
2. **Xóa hẳn** toàn bộ thư mục `lib/`, `android/`, `test/`, `pubspec.yaml` cũ
3. Giải nén bản mới, copy đúng **nội dung bên trong** thư mục gốc vào project (không lồng thêm cấp thư mục nào)
4. Xác nhận sạch: tìm kiếm "lib" trong File Explorer, không được thấy đường dẫn nào chứa `lib\lib\`
5. `flutter clean && flutter pub get`

### 9.8. Cảnh báo trình duyệt "isn't commonly downloaded" khi tải Firebase CLI
Chỉ là cảnh báo bảo mật cho file `.exe` ít phổ biến, không phải virus. Nhấn menu `...` cạnh file trong Downloads → **Keep**. Khuyến khích cài qua `npm install -g firebase-tools` thay vì tải file `.exe` để tránh cảnh báo này.

---

## 🗂️ Cấu trúc project

```
lib/
├── core/
│   ├── constants/     # AppConstants (API keys, emission factors)
│   ├── theme/         # AppTheme (màu sắc, font)
│   └── utils/         # AppRouter (go_router)
│
├── data/
│   ├── models/        # UserModel, ActivityModel, LeaderboardModel
│   ├── repositories/  # AuthRepository, ActivityRepository
│   └── datasources/   # GeminiService, WeatherService, LocationService
│
├── presentation/
│   ├── providers/     # Riverpod providers
│   └── screens/
│       ├── auth/      # SplashScreen, LoginScreen, RegisterScreen
│       ├── home/      # HomeScreen (dashboard)
│       ├── activity/  # AddActivityScreen
│       ├── chart/     # ChartScreen (biểu đồ)
│       ├── leaderboard/ # LeaderboardScreen
│       ├── tips/      # TipsScreen (AI tips)
│       └── profile/   # ProfileScreen
│
├── firebase_options.dart  # ← Tạo bằng flutterfire configure
└── main.dart
```

---

## 🧮 Hệ số phát thải CO₂

Nguồn: IPCC + EVN.

| Hoạt động | Hệ số |
|---|---|
| Xe máy | 0.103 kg/km |
| Ô tô xăng | 0.192 kg/km |
| Ô tô điện | 0.053 kg/km |
| Thịt bò | 6.61 kg/bữa |
| Ăn chay | 0.39 kg/bữa |
| Điện (lưới VN) | 0.4936 kg/kWh |

---

## 📦 Tech Stack

- **Flutter** 3.x + **Dart** 3.x
- **Firebase** Auth + Cloud Firestore (gói Spark miễn phí, không dùng Storage)
- **Riverpod** 2.x (State management)
- **go_router** (Navigation)
- **fl_chart** (Biểu đồ)
- **Gemini API** (AI gợi ý)
- **Google Maps API** (Khoảng cách)
- **OpenWeatherMap API** (Thời tiết)

---

## ⚠️ Lưu ý

- App có **mock data** cho tất cả API → chạy được ngay không cần key
- Khi có key thật: thay vào `AppConstants` là hoạt động đầy đủ
- Firestore rules đã cấu hình bảo mật theo user (production mode)
- Minimum SDK Android: **23** (Android 6.0)
- Không dùng Firebase Storage — gói Spark miễn phí không còn hỗ trợ
