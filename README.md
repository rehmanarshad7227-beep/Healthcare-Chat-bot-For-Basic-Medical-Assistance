# AI-Powered Healthcare Chatbot for Basic Medical Assistance

A Final Year Project (FYP) Android application built with **Flutter**, **Firebase**, and **Google Gemini API**.

## Features
-  Email/Password Authentication (Firebase Auth)
-  AI Chatbot powered by Groq (general health + mental wellness modes)
-  Rule-based Symptom Checker (with optional ML/Flask upgrade)
-  Emergency Keyword Detection
-  Appointment Booking (synced to Firestore)
-  Health Information Pages (Diabetes, Dengue, Flu, etc.)
-  Medication Reminders (local notifications)

## Quick Start
See **SETUP_GUIDE.md** for full step-by-step instructions:
1. `flutter pub get`
2. Set up Firebase (Auth + Firestore) — add `google-services.json`
3. Add your Gemini API key in `lib/services/gemini_service.dart`
4. `flutter run`

## Disclaimer
This app provides general health information only and is **not** a substitute
for professional medical advice, diagnosis, or treatment. Always consult a
qualified healthcare provider. In emergencies, call your local emergency number.

## Tech Stack
- Flutter (Dart)
- Firebase Authentication & Firestore
- Google Groq API (generateContent)
- Optional: Python Flask + Scikit-learn (Decision Tree) for ML symptom prediction
- flutter_local_notifications for medication reminders
