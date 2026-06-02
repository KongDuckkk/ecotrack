# 🌍 EcoTrack - Ứng dụng theo dõi Carbon Footprint

> Flutter app đồ án cuối kỳ | Firebase + Riverpod + Gemini AI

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

## 🚀 Hướng dẫn cài đặt

### Bước 1: Tạo Firebase project

1. Vào [Firebase Console](https://console.firebase.google.com)
2. **Create project** → Đặt tên `ecotrack`
3. Bật **Authentication**:
   - Sign-in method → Email/Password → Enable
   - Sign-in method → Google → Enable
4. Bật **Cloud Firestore**:
   - Create database → Start in test mode
5. Bật **Firebase Storage**:
   - Get started → Start in test mode

### Bước 2: Cài FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=TEN_PROJECT_FIREBASE
```

Lệnh này sẽ tự tạo file `lib/firebase_options.dart` đúng chuẩn.

### Bước 3: Thêm google-services.json (Android)

1. Firebase Console → Project Settings → Add app → Android
2. Android package name: `com.example.ecotrack`
3. Download `google-services.json`
4. Copy vào `android/app/google-services.json`

### Bước 4: Lấy API Keys (tùy chọn - có mock data sẵn)

Mở `lib/core/constants/app_constants.dart` và thay:

```dart
// Google Maps (tính khoảng cách)
static const String googleMapsApiKey = 'AIza...';

// OpenWeatherMap (thời tiết)
static const String openWeatherApiKey = 'abc123...';

// Gemini AI (gợi ý xanh)
static const String geminiApiKey = 'AIza...';
```

#### Lấy key miễn phí:
- **Google Maps**: [console.cloud.google.com](https://console.cloud.google.com) → Enable "Distance Matrix API"
- **OpenWeatherMap**: [openweathermap.org/api](https://openweathermap.org/api) → Free plan
- **Gemini**: [aistudio.google.com](https://aistudio.google.com) → Get API key

### Bước 5: Cài dependencies & chạy

```bash
flutter pub get
flutter run
```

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

## 🧮 Hệ số phát thải CO₂ (nguồn: IPCC + EVN)

| Hoạt động | Hệ số |
|---|---|
| Xe máy | 0.103 kg/km |
| Ô tô xăng | 0.192 kg/km |
| Xe điện | 0.053 kg/km |
| Thịt bò | 6.61 kg/bữa |
| Ăn chay | 0.39 kg/bữa |
| Điện (lưới VN) | 0.4936 kg/kWh |

---

## 📦 Tech Stack

- **Flutter** 3.x + **Dart** 3.x
- **Firebase** (Auth, Firestore, Storage)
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
- Firestore rules đã cấu hình bảo mật theo user
- Minimum SDK Android: **23** (Android 6.0)
