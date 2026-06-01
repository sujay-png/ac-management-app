# CoolCare — AC Service Management App

A cross-platform Flutter application for managing AC service businesses. Handles customers, appointments, invoices, and service reminders — all backed by Firebase.

---

## Features

- **Dashboard** — Revenue trends, service distribution chart, and upcoming appointments at a glance
- **Customers** — Add and manage customer profiles with AC brand, type, installation date, and service status
- **Appointments** — Schedule and track service appointments with calendar and list views
- **Invoices** — Create invoices with GST calculation, track paid/pending/overdue payments
- **Reminders** — Automatic 6-month maintenance reminders with WhatsApp message preview
- **Authentication** — Secure email/password login via Firebase Auth
- **Dark mode** — Full dark/light theme support
- **Responsive** — Works on mobile, tablet, and desktop (web + Windows)

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.19+ |
| Language | Dart 3.3+ |
| Auth | Firebase Authentication |
| Database | Cloud Firestore |
| State management | Provider |
| Charts | fl_chart |
| Calendar | table_calendar |
| Fonts | Google Fonts (Inter) |
| Platforms | Web, Windows |

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.19.0`
- A Firebase project with **Email/Password** auth enabled and **Firestore** database created

### 1. Clone the repo

```bash
git clone <your-repo-url>
cd ac_service_management
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Firebase setup

The `lib/firebase_options.dart` file is already generated for this project.  
If you need to connect to your own Firebase project, run:

```bash
dart pub global run flutterfire_cli:flutterfire configure --project=<your-project-id> --platforms=web,windows
```

Make sure your Firebase project has:
- **Authentication** → Sign-in method → Email/Password → Enabled
- **Firestore Database** → Created in test mode (or with proper rules)
- An admin user created under **Authentication → Users**

### 4. Firestore security rules (recommended)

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

### 5. Run the app

```bash
# Web
flutter run -d chrome

# Windows desktop
flutter run -d windows
```

All data is stored and loaded live from Firebase Firestore.

---

## Project Structure

```
lib/
├── main.dart               # App entry point + Firebase init
├── app.dart                # Root widget + router
├── firebase_options.dart   # Firebase config (auto-generated)
├── theme/
│   └── app_theme.dart      # Colors, typography, gradients
├── models/
│   └── models.dart         # Data models + Firestore serialization
├── providers/
│   └── app_state.dart      # Global state + Firebase Auth + Firestore streams
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── web_dashboard_screen.dart
│   ├── customers_screen.dart
│   ├── appointments_screen.dart
│   ├── invoices_screen.dart
│   ├── reminders_screen.dart
│   └── settings_screen.dart
└── widgets/
    └── app_shell.dart      # Navigation shell (sidebar on desktop, bottom nav on mobile)
```

---

## Firestore Collections

```
users/{uid}/customers/       -> Customer profiles
users/{uid}/appointments/    -> Service appointments
users/{uid}/invoices/        -> Invoices with line items
users/{uid}/reminders/       -> Service due reminders
```

---

## Screenshots

> Add screenshots here after running the app.

---

## License

Private — all rights reserved.

