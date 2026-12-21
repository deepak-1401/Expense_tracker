<div align="center">
  <img src="assets/icon/app%20logo%201024.png" alt="Personal Expense Tracker Logo" width="110" />

  <h1>Personal Expense Tracker (SpendFlow)</h1>

  <p>
    A responsive, multi-user personal finance app built with <strong>Flutter</strong>, <strong>Dart</strong>, <strong>Flutter BLoC</strong>, and <strong>Firebase</strong> — featuring strict per-user data isolation, full Income &amp; Expense CRUD, interactive <strong>Syncfusion Flutter Charts</strong>, and customizable Light/Dark themes.
  </p>

  <p>
    <a href="https://spendflow-app-1.web.app" target="_blank"><strong>🚀 Live Demo: spendflow-app-1.web.app</strong></a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
    <img src="https://img.shields.io/badge/BLoC-State%20Management-6D28D9?style=for-the-badge" alt="BLoC" />
    <img src="https://img.shields.io/badge/Syncfusion-Charts-2563EB?style=for-the-badge" alt="Syncfusion Charts" />
  </p>
</div>

---

## Screenshots

| Home | Add Transaction | Analytics | Settings |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/home.jpg" alt="Home Dashboard" width="210" /> | <img src="screenshots/add_transaction.jpg" alt="Add Transaction" width="210" /> | <img src="screenshots/analytics.jpg" alt="Analytics Screen" width="210" /> | <img src="screenshots/settings.jpg" alt="Settings Screen" width="210" /> |

---

## Features

- **Multi-User Authentication**
  - Email/Password registration and sign-in
  - Google Sign-In
  - Password reset email & in-app change password (with re-authentication)
  - Reliable cross-platform sign-out (Web-safe `kIsWeb` guard + full route-stack clearing)
- **Strict Per-User Data Isolation & Security**
  - All records stored under user-scoped subcollections: `users/{uid}/transactions/{transactionId}` and `users/{uid}/categories/{categoryId}`
  - Owner UID stamped strictly from `FirebaseAuth.instance.currentUser?.uid` (never trusted from UI state)
  - Account-keyed BLoCs (`ValueKey('auth_scope_$uid')`) dispose and recreate state and stream subscriptions immediately on logout or account switch
  - Strict `firestore.rules` enforcing owner-only read/write and explicitly denying legacy top-level collections
- **Complete Transaction CRUD**
  - Create, read, update, and delete both **Income** and **Expense** transactions
  - Fields: amount, type (`Income` | `Expense`), category, optional description/note, date, payment method (`Cash`, `UPI`, `Credit Card`, `Debit Card`, `Bank Transfer`, `Other`)
  - Built-in categories: **Food**, **Shopping**, **Entertainment**, **Travel**, **Home Rent**, **Recharge**, **Other** (plus Income categories & custom user categories)
  - Client & repository validation (missing fields, zero/negative values, >2 decimal places, max limits, date bounds, description length)
  - Duplicate-submission protection (in-flight BLoC guard + disabled button & loading spinner)
  - Clear loading, empty, success, and error states on every screen
- **Dynamic Dashboard**
  - Real-time **Total Balance**, **Total Income**, **Total Expenses**, and **Recent Transactions** powered by Cloud Firestore
  - Centralized exact integer-paise calculation (`Total Balance = Total Income - Total Expenses`)
  - Privacy hide/show toggle for balances and amounts
  - Filter by period, payment method, and sort order
- **Interactive Analytics (Syncfusion Flutter Charts)**
  - **All / Expenses / Income** separation toggle
  - **Category-wise Pie Chart** breakdown
  - **Spending Trend** spline area chart (local timezone / IST-safe date boundaries)
  - **Top 5 Categories** horizontal bar chart
  - **Payment Method Split** doughnut chart
  - Period selector: `Today`, `Week`, `Month`, `Year`, and **Custom Date Range**
- **Responsive UI & Theming**
  - Adapts across mobile (`BottomNavigationBar`), tablet, and desktop/web (`NavigationRail`)
  - **Light Mode:** Pastel Bliss palette (`#F8EDEB`, `#FCD5CE`, `#F9DCC4`, `#FEC89A`, `#FFB5A7`)
  - **Dark Mode:** Dark navy palette with vibrant purple/blue gradient accents
  - Multi-currency display preference (persisted locally via `shared_preferences`)

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| **Frontend** | Flutter, Dart (`>=3.12.0 <4.0.0`) |
| **State Management** | `flutter_bloc`, `bloc`, `equatable` |
| **Authentication** | `firebase_auth`, `google_sign_in` |
| **Database** | `cloud_firestore` |
| **Data Visualization** | `syncfusion_flutter_charts` |
| **Utilities** | `intl`, `uuid`, `shared_preferences`, `font_awesome_flutter` |
| **Hosting** | Firebase Hosting ([spendflow-app-1.web.app](https://spendflow-app-1.web.app)) |

---

## Project Structure

```text
budget_manager/
├── assets/
│   ├── avatar/                       # Profile avatar images
│   ├── icon/app logo 1024.png        # 1024x1024 full-bleed app icon & logo
│   └── logos/                        # Google sign-in logo
├── screenshots/
│   ├── home.jpg                      # Home dashboard screenshot
│   ├── add_transaction.jpg           # Add / Edit transaction screenshot
│   ├── analytics.jpg                 # Analytics & summary screenshot
│   └── settings.jpg                  # Settings & profile screenshot
├── lib/
│   ├── app.dart                      # Root BlocProvider<AuthenticationBloc>
│   ├── app_view.dart                 # Auth-keyed subtree, route reset & theming
│   ├── main.dart                     # Firebase init & root repositories
│   ├── blocs/                        # Auth, login, signup, password, theme, currency, expense BLoCs
│   ├── core/
│   │   ├── utils/helpers/            # Centralized balance math, validation, filters, chart helpers
│   │   └── widget/                   # UID-scoped UserAvatar & UserNameText widgets
│   ├── models/                       # Filter models
│   ├── screens/
│   │   ├── add_expense/              # Create/Edit transaction form, categories, payment picker
│   │   ├── auth/                     # Welcome, Login, Sign Up, Forgot Password
│   │   ├── home/                     # Responsive Home shell, Dashboard, Filters
│   │   ├── setting/                  # Profile, Theme, Currency, Password, Legal, Logout
│   │   └── stats/                    # Analytics screen & Syncfusion charts
│   └── theme/                        # Pastel Bliss Light & Dark Navy themes
├── packages/
│   ├── expense_repository/           # Expense/Category models, entities, defaults, FirebaseExpenseRepo
│   └── user_repository/              # User model/entity, FirebaseUserRepo
├── test/
│   ├── isolation_and_crud_test.dart  # Multi-user isolation, BLoC reset, duplicate guard, schema tests
│   ├── calculations_and_validation_test.dart # Paise math, validation, date boundary, tooltip & color tests
│   └── logout_flow_test.dart         # Sign-out BLoC, error fallback & dialog widget tests
├── firebase.json                     # Firebase Hosting (no-cache headers) & Firestore config
├── firestore.rules                   # Strict owner-only Firestore Security Rules
└── firestore.indexes.json            # Firestore index definitions
```

---

## Firestore Data Model

```text
users/{uid}
  ├── userId: string
  ├── name: string
  ├── email: string
  ├── age, gender, occupation, selectedAvatar, photoUrl
  ├── createdAt: timestamp
  └── lastLoginAt: timestamp

users/{uid}/transactions/{transactionId}
  ├── transactionId: string
  ├── userId: string          # Always matches {uid} & request.auth.uid
  ├── amount: number          # Positive decimal (max 2 decimal places)
  ├── amountPaise: int        # Exact integer minor units
  ├── type: "Income" | "Expense"
  ├── category: map           # { categoryId, userId, name, icon, color, type }
  ├── description: string     # Optional note (<= 500 chars)
  ├── date: timestamp
  ├── dateKey: string         # "YYYY-MM-DD" in local timezone
  ├── paymentMethod: string
  ├── createdAt: timestamp    # Immutable on update
  └── updatedAt: timestamp?

users/{uid}/categories/{categoryId}
  ├── categoryId: string
  ├── userId: string
  ├── name: string
  ├── icon: string
  ├── color: string
  └── type: "Income" | "Expense"
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `>=3.12.0 <4.0.0`)
- A [Firebase](https://console.firebase.google.com/) project
- [Firebase CLI](https://firebase.google.com/docs/cli) (for deploying rules & hosting)

### 1. Clone the repository
```bash
git clone https://github.com/<your-username>/<your-repo-name>.git
cd <your-repo-name>
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure Firebase (local — do NOT commit secrets)
Sensitive/local Firebase configuration files are intentionally excluded by `.gitignore`:
- **Android:** Place `google-services.json` at `android/app/google-services.json`.
- **iOS / macOS:** Place `GoogleService-Info.plist` at `ios/Runner/GoogleService-Info.plist` (and `macos/Runner/` if targeting macOS).
- **Web / Multi-platform:** Run `flutterfire configure` locally to generate `lib/firebase_options.dart` (also gitignored).

In the Firebase Console:
1. Enable **Authentication** → **Email/Password** and **Google** sign-in providers.
2. Create a **Cloud Firestore** database.

### 4. Deploy Firestore Security Rules
```bash
firebase login
firebase deploy --only firestore:rules
```

> **Security Tip:** In Google Cloud Console → **APIs & Services → Credentials**, restrict your Firebase API keys by Android package name + SHA-1 fingerprint (or HTTP referrer for Web) and allow only the Firebase APIs your app uses.

### 5. Run the app
```bash
# Mobile / emulator
flutter run

# Web (Chrome)
flutter run -d chrome
```

---

## Testing & Verification

Run static analysis and the automated test suite (`16/16` passing):
```bash
flutter analyze
flutter test
```

### Manual Multi-User Isolation Checklist
1. Register/sign in as Account A (`userA@example.com`) and add an expense (e.g., `Food`, `150`, `Cash`, `24/06/2026`).
2. Reload/restart the app and verify the transaction persists and updates Balance & Analytics accurately.
3. Edit and delete a transaction to verify full CRUD persistence.
4. Sign out and sign in as Account B (`userB@example.com`). Confirm Account B sees an empty state (no data or filters carried over from Account A).
5. Attempt to read/modify `users/{uidA}/transactions/{txId}` while authenticated as Account B — Firestore must return `permission-denied`.

---

## Deployment

### Firebase Hosting (Web)
Live site: https://spendflow-app-1.web.app

```bash
flutter build web --release
firebase deploy --only hosting
```

> `firebase.json` includes `Cache-Control: no-cache, no-store, must-revalidate` headers for `index.html`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `main.dart.js`, and `version.json` so browsers pick up new deployments promptly.

### Android Release Build
```bash
flutter build apk --release
# or for Google Play Store:
flutter build appbundle --release
```

*(Keep signing files such as `android/key.properties` and `*.jks`/`*.keystore` local — they are excluded by `.gitignore`.)*

---

## License

This project is open for learning and personal portfolio use. Replace this section with your preferred license (e.g., MIT) before public distribution.
