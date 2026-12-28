# 🎉 Welcome to flutter_codebase!

This project was generated dynamically based on your specific requirements. Before running your app for the first time, follow this brief setup guide to configure the required environment variables, permissions, and dependencies locally.

---

## 1. 📱 Platform folders (web download only)

The web wizard ZIP does **not** include native runners (`android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/`). Those are created only via the Flutter CLI.

Skip this step if you generated the project with the FlutterInit CLI (`flutter create` already ran).

From the project root:
```bash
flutter create . --project-name flutter_codebase --org com.example
```

This adds the platform folders without overwriting your generated Dart sources.

---

## 2. 📦 Initial Dependencies & Generation

First, fetch all pub packages, then format the generated Dart (templates are not pre-formatted):
```bash
flutter pub get
dart format .
```

### Code Generation
The Drift database uses generated table accessors. Run the following command after fetching packages:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Localization
Since you chose to include `easy_localization`, run these commands whenever you add or modify string translations to generate your keys correctly:
```bash
flutter pub run easy_localization:generate -S assets/translations -O lib/src/core/i18n -o locale_keys.g.dart
```

---

## 3. 🎨 Native Splash Screen Setup

This project uses `flutter_native_splash`.

**To apply your custom app launch screen:**
1. Place your transparent splash logo at [`assets/images/splash.png`](assets/images/splash.png).
2. Open [`flutter_native_splash.yaml`](flutter_native_splash.yaml) in the root of your project.
3. Uncomment the `image:` paths so it looks like:
   ```yaml
   flutter_native_splash:
     color: "##6750A4"
     image: assets/images/splash.png
     android_12:
       image: assets/images/splash.png
       icon_background_color: "##6750A4"
   ```
4. Apply the native configuration natively by running:
```bash
dart run flutter_native_splash:create --path=flutter_native_splash.yaml
```
*Note: Run this command every time you change your splash image or background color.*

---

## 4. 🔐 App Permissions (Android & iOS)

Based on your chosen flags (e.g. Image Picker , Geolocator ), you must configure Native permissions before testing these features.

### Android Setup
Open [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml) and add the following required permissions inside the `<manifest>` tag, directly above the `<application>` block:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Internet is standard and required -->
    <uses-permission android:name="android.permission.INTERNET" />
    
    <!-- Required for image_picker -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" /> <!-- Android 13+ -->
    <!-- Required for geolocator -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

### iOS Setup 
First, describe why you need permissions. Open [`ios/Runner/Info.plist`](ios/Runner/Info.plist) and add the following inside the main `<dict>` block:

```xml
<dict>
    ...
    <!-- Required for image_picker -->
    <key>NSCameraUsageDescription</key>
    <string>This app requires access to the camera to take profile photos.</string>
    <key>NSPhotoLibraryUsageDescription</key>
    <string>This app requires access to the photo library to upload images.</string>
    <!-- Required for geolocator -->
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>This app requires access to location to provide localized content.</string>
    <key>NSLocationAlwaysUsageDescription</key>
    <string>This app requires access to location in the background.</string>
</dict>
```


---

## 5. 🌍 Environment Variables

Your project relies on `flutter_dotenv` to load secrets. 

1. Create a [`.env`](.env) file in the project root folder.
2. Insert your required variables (e.g. `API_URL=https://api.example.com`).
3. These keys are now accessible in Dart via `dotenv.env['API_URL']`.

---

## 6. 💾 Local Storage (Drift)

Drift stores cached learning records, the sync cursor, and queued offline mutations in SQLite.

---

## 7. ☁️ Backend Connections

The app uses the LMS REST API. The default base URL is `https://jobs-task-api.bornocode.com/api/v1`.
To configure the API and FCM client, copy `.env.example` to `.env` and fill the Firebase client values from your Firebase project settings:

```env
API_BASE_URL=https://jobs-task-api.bornocode.com/api/v1
FIREBASE_API_KEY=...
FIREBASE_APP_ID=...
FIREBASE_MESSAGING_SENDER_ID=...
FIREBASE_PROJECT_ID=...
```

For the demo API, use `student@lms.test` / `password123`. Access and refresh tokens are stored in platform secure storage. Firebase is used only for FCM delivery; notification history and read state come from the LMS API. The app registers an authorized device at `PUT /me/device` after sign-in and after FCM token rotation.

Before enabling push delivery, register the Android and iOS app identifiers in Firebase and configure the platform push credentials. On iOS, upload an APNs authentication key to Firebase. The backend also needs its FCM service account configured; client credentials cannot replace that server setup. The notification settings page asks for OS permission only after the student chooses **Enable push notifications**.

---

## 8. 🚀 Running the App

Once everything above is verified:

1. **For iOS Simulators/Devices**, map your native pods locally:
```bash
cd ios
pod install
cd ..
```

2. Run your app via VS Code, Android Studio, or CLI:
```bash
flutter run
```

Congratulations, and happy coding!
