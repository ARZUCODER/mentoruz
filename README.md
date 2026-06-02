# MentorUZ 🌱

> An all-in-one healthy-lifestyle and habit tracker — habits, nutrition, BMI, screen-time insights with parental control, and an AI mentor.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Gemini](https://img.shields.io/badge/AI-Gemini-8E75B2?logo=googlegemini&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

Most habit apps are fragmented — one for fitness, one for screen time, one for diet. MentorUZ brings them together: track habits, nutrition, BMI, and activity, get device app-usage insights with parental controls, learn from the habits of famous leaders, and chat with a **Gemini AI mentor**.

## ✨ Features
- ✅ **Habit tracking** + nutrition, BMI, and activity
- 📱 **App-usage monitoring** with parental control
- 👑 Learn from "famous leaders' habits"
- 🤖 **AI mentor** (Gemini)
- 📊 Progress rings and charts, QR sharing/linking

## 🛠️ Tech Stack
- **Language:** Dart
- **Framework:** Flutter
- **State:** flutter_bloc + get_it · **Routing:** go_router
- **Backend:** Firebase (Auth, Firestore, Remote Config)
- **AI:** google_generative_ai (Gemini) via flutter_dotenv
- **Device:** app_usage, installed_apps, permission_handler, mobile_scanner
- **UI:** percent_indicator, fl_chart, Google Fonts

## 📁 Project Structure
```
lib/
├── core/         # theme, DI, services, constants
├── data/         # models, repositories
├── features/     # habits, nutrition, bmi, activity, analytics,
│                 # parental_control, famous_habits, auth, profile …
├── landing/      # web landing
└── main.dart
```

## 🚀 Getting Started
```bash
flutter pub get
cp .env.example .env              # add your Gemini API key
flutter run                       # development
flutter build apk --release       # / flutter build ipa
flutter build web --release       # then: firebase deploy --only hosting
```

---

<div align="center">

**Powered by [ARZUCODER](https://arzucoder.uz)** ⚡

</div>
