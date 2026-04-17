# 🍽️ DineOS Customer App — Flutter

A white-labeled restaurant ordering app. One codebase, unlimited restaurant brands.

---

## ✅ App Status: Code Complete — Ready to Build

All screens are implemented:
- 🏠 **Home** — Hero banner, featured items, category tabs, sticky cart button
- 🛒 **Cart** — Delivery/Dine-in toggle, bill breakdown, order placement
- 🔐 **Auth** — Phone + password login and signup
- 📍 **Order Tracking** — Live step tracker, auto-refreshes every 30s
- 👤 **Profile** — Customer info + full order history
- 📅 **Reservations** — Date/time picker, party size, occasion selection

---

## 🚀 How to Customize Per Restaurant (3 Changes Only)

Open **`lib/config/app_config.dart`** and change:

```dart
static const String apiKey  = 'rk_live_YOUR_API_KEY_HERE';  // from onboarding
static const String baseUrl = 'https://dineos-api.onrender.com';
static const String appName = 'Spice Garden';               // restaurant name
```

That's it. Then rebuild and publish under the restaurant's Play Store account.

---

## 🔧 Setup (One-Time)

1. **Install Android Studio**: https://developer.android.com/studio
   - During setup, install Android SDK (API 34) and Android Emulator

2. **Accept Android licenses**:
   ```bash
   flutter doctor --android-licenses
   ```

3. **Verify everything is ready**:
   ```bash
   flutter doctor
   ```
   All items should show ✅

---

## 📱 Build & Run

### Run on emulator / physical phone:
```bash
flutter run
```

### Build debug APK (for testing):
```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Build release APK (for Play Store):
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Build App Bundle (required for Play Store):
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

---

## 🏪 Play Store Publishing (Per Restaurant)

### Step 1 — Change package name per restaurant
In `android/app/build.gradle.kts`:
```kotlin
applicationId = "com.spicegarden.app"  // unique per restaurant
```
Also update `android/app/src/main/AndroidManifest.xml` package field.

### Step 2 — Add app icon
Replace files in:
```
android/app/src/main/res/mipmap-*/ic_launcher.png
```
Use: https://appicon.co to generate all sizes from one image.

### Step 3 — Sign the release APK
```bash
# Generate keystore (once per restaurant):
keytool -genkey -v -keystore spicegarden.keystore -alias spicegarden -keyalg RSA -keysize 2048 -validity 10000

# Build signed release:
flutter build appbundle --release
```

### Step 4 — Upload to Google Play Console
- Create new app under restaurant's Google Play developer account
- Upload the `.aab` file
- Fill in store listing: name, description, screenshots, icon

---

## 📂 Project Structure

```
lib/
├── config/
│   ├── app_config.dart   ← ONLY FILE THAT CHANGES PER RESTAURANT
│   └── theme.dart        ← Dynamic branding from API
├── models/
│   ├── restaurant.dart
│   ├── menu.dart         ← MenuItem, MenuCategory, CartItem
│   └── order.dart
├── providers/
│   ├── app_provider.dart  ← Loads restaurant config + menu
│   ├── auth_provider.dart ← Customer login/logout state
│   └── cart_provider.dart ← Cart, totals, order type
├── services/
│   └── api_service.dart   ← All HTTP calls to DineOS backend
├── screens/
│   ├── splash_screen.dart
│   ├── home_screen.dart
│   ├── cart_screen.dart
│   ├── auth_screen.dart
│   ├── order_tracking_screen.dart
│   ├── profile_screen.dart
│   └── reservation_screen.dart
├── widgets/
│   └── item_card.dart    ← Featured card, menu row, quantity control
└── main.dart             ← App entry, routes, bottom nav
```

---

## 🔑 API Endpoints Used

| Feature | Endpoint |
|---------|----------|
| Restaurant branding | `GET /v1/config` |
| Full menu | `GET /v1/menu` |
| Search menu | `GET /v1/menu/search?q=` |
| Signup | `POST /v1/auth/signup` |
| Login | `POST /v1/auth/login` |
| Place order | `POST /v1/orders` |
| My orders | `GET /v1/orders/my` |
| Track order | `GET /v1/orders/:id/track` |
| Book table | `POST /v1/reservations` |
| Check availability | `GET /v1/reservations/availability` |
