# AI-Powered Healthcare Chatbot — Setup Guide

Complete step-by-step guide to run this Final Year Project.

---

## 📁 PROJECT STRUCTURE

```
healthcare_app/
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── models/
│   │   └── chat_message.dart
│   ├── services/
│   │   ├── gemini_service.dart
│   │   ├── ml_service.dart            (optional, for Flask ML)
│   │   └── notification_service.dart
│   ├── utils/
│   │   ├── emergency_detector.dart
│   │   └── symptom_checker_logic.dart
│   └── screens/
│       ├── login_screen.dart
│       ├── register_screen.dart
│       ├── home_screen.dart
│       ├── chatbot_screen.dart
│       ├── symptom_checker_screen.dart
│       ├── appointment_screen.dart
│       ├── health_info_screen.dart
│       └── medication_reminder_screen.dart
└── flask_ml_api/                       (optional ML backend)
    ├── app.py
    ├── train_model.py
    ├── symptoms_dataset.csv
    └── requirements.txt
```

---

## 1️⃣ PREREQUISITES

Install these first:
- Flutter SDK (3.x or later) — https://flutter.dev/docs/get-started/install
- Android Studio (with an emulator set up, or a real Android phone with USB debugging)
- A Google account (for Firebase + Gemini API)
- Python 3.9+ (only if using the optional Flask ML API)

Verify Flutter:
```bash
flutter doctor
```

---

## 2️⃣ CREATE THE FLUTTER PROJECT

```bash
flutter create healthcare_app
cd healthcare_app
```

Now **replace** the generated `lib/` folder and `pubspec.yaml` with the files provided above (copy each file into the matching path).

Then install dependencies:
```bash
flutter pub get
```

---

## 3️⃣ FIREBASE SETUP (Step-by-Step)

### A. Create a Firebase Project
1. Go to https://console.firebase.google.com
2. Click **Add Project** → name it (e.g. `healthcare-chatbot-fyp`) → continue → disable Google Analytics (optional) → Create.

### B. Register your Android App
1. In Firebase console → Project Settings → click the **Android icon**.
2. **Android package name**: Find this in `android/app/build.gradle` under `applicationId` (e.g. `com.example.healthcare_app`).
3. Download the generated `google-services.json` file.
4. Place it in: `android/app/google-services.json`

### C. Configure Android Build Files

In `android/build.gradle` (project-level), add:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.1'
    }
}
```

In `android/app/build.gradle` (app-level), add at the **bottom**:
```gradle
apply plugin: 'com.google.gms.google-services'
```

Also ensure `minSdkVersion` is at least 21:
```gradle
android {
    defaultConfig {
        minSdkVersion 21
        ...
    }
}
```

### D. Enable Firebase Services
In the Firebase Console:
1. **Authentication** → Sign-in method → Enable **Email/Password**.
2. **Firestore Database** → Create database → Start in **test mode** (for development).

### E. (Easier Alternative) Use FlutterFire CLI
Instead of manual setup, you can run:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```
This automatically generates `firebase_options.dart` and configures both Android and iOS. If you use this, update `main.dart`:
```dart
import 'firebase_options.dart';
...
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### F. Firestore Security Rules (Development Only)
In Firestore → Rules tab, use (for testing only — NOT for production):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## 4️⃣ GEMINI API SETUP

1. Go to https://aistudio.google.com/app/apikey
2. Sign in with your Google account.
3. Click **Create API Key** and copy it.
4. Open `lib/services/gemini_service.dart` and replace:
```dart
static const String _apiKey = 'YOUR_GEMINI_API_KEY';
```
with your actual key.

⚠️ **Security Note**: For a real production app, never hardcode API keys in client code. For this FYP prototype, it's acceptable, but mention this limitation in your report/viva.

---

## 5️⃣ SYMPTOM CHECKER

The app ships with **Option A: Rule-Based Symptom Checker** already working out of the box — no extra setup needed (`lib/utils/symptom_checker_logic.dart`).

### Optional: Switch to Option B (ML-based)
If your supervisor wants ML included:

1. Navigate to the Flask folder:
```bash
cd flask_ml_api
pip install -r requirements.txt
python train_model.py     # trains and saves model.pkl
python app.py              # starts the API on port 5000
```

2. In Flutter, use `lib/services/ml_service.dart` to call the API from the symptom checker screen instead of (or alongside) the rule-based logic.

3. **Connecting from your device**:
   - **Emulator**: use `http://10.0.2.2:5000` (already set as default in `ml_service.dart`)
   - **Real phone**: find your PC's local IP (`ipconfig` on Windows / `ifconfig` on Mac/Linux), e.g. `192.168.1.50`, and update `_baseUrl` to `http://192.168.1.50:5000`. Ensure phone and PC are on the same Wi-Fi network and your firewall allows port 5000.

---

## 6️⃣ EMERGENCY DETECTION

Already implemented in `lib/utils/emergency_detector.dart`. It scans both:
- Chatbot messages (before calling Gemini)
- Selected symptoms in the Symptom Checker

No setup needed — works automatically.

---

## 7️⃣ MEDICATION REMINDERS (Local Notifications)

Already wired up via `flutter_local_notifications`. For Android 13+, you may need to add this permission in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
```

---

## 8️⃣ RUNNING THE APP

1. Connect a device or start an emulator.
2. Run:
```bash
flutter run
```
3. Register a new account → Login → Explore the dashboard.

---

## 9️⃣ BUILDING THE APK

For a debug APK (quick testing):
```bash
flutter build apk --debug
```

For a release APK (for submission/demo):
```bash
flutter build apk --release
```

The APK will be located at:
```
build/app/outputs/flutter-apk/app-release.apk
```

Transfer this APK to your phone and install it (enable "Install from Unknown Sources").

---

## 🔧 TROUBLESHOOTING

| Issue | Solution |
|---|---|
| `MissingPluginException` for Firebase | Run `flutter clean` then `flutter pub get`, rebuild |
| Gemini API returns 403/400 | Check API key is correct and Generative Language API is enabled for your Google account |
| Notifications not showing | Check notification permissions in phone settings (Android 13+) |
| Flask API not reachable from phone | Check both devices on same Wi-Fi, disable firewall, use correct IP |
| Build fails on `google-services.json` | Ensure file is in `android/app/` (not `android/`) |

---

## 📋 FEATURES CHECKLIST (for your report)

- ✅ Firebase Authentication (Email/Password)
- ✅ Firestore Database (users, chat history, appointments, symptoms, reminders)
- ✅ Gemini AI Chatbot with safe, non-diagnostic medical responses
- ✅ Rule-based Symptom Checker (with optional ML/Flask upgrade)
- ✅ Emergency Keyword Detection System
- ✅ Appointment Booking with Firestore sync
- ✅ Mental Health Support Mode (toggle in chatbot)
- ✅ Health Information Pages (Diabetes, Dengue, Flu, etc.)
- ✅ Medication Reminders (local notifications)

---

## 📝 SUGGESTED REPORT SECTIONS

1. Introduction & Problem Statement
2. System Architecture Diagram (Flutter → Firebase → Gemini API → optional Flask ML)
3. Module Descriptions (one per screen/feature)
4. Database Schema (Firestore collections)
5. AI Integration Details (prompt engineering for Gemini)
6. Emergency Detection Algorithm
7. Symptom Checker Logic (rule-based decision table or ML model details)
8. Testing & Results
9. Limitations & Future Work (e.g. hardcoded API key, simplified ML dataset)
10. Conclusion

Good luck with your FYP! 🎓
