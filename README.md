# Personal Expense Tracker (`budget_manager`)

A responsive, multi-user **Personal Expense Tracker** built with **Flutter**, **Dart**, **Flutter BLoC**, and **Firebase** (Authentication + Cloud Firestore), featuring strict per-user data isolation, full Income & Expense CRUD, dynamic balance calculations, interactive **Syncfusion Flutter Charts**, and Light/Dark themes with blue/purple gradient accents.

---

## Features

- **Multi-User Authentication**
  - Email/Password registration and sign-in
  - Google Sign-In
  - Password reset email & in-app change password (with re-authentication)
  - Safe session cleanup on sign-out and account switching
- **Strict Per-User Data Isolation & Security**
  - All records stored under user-scoped subcollections: `users/{uid}/transactions/{transactionId}` and `users/{uid}/categories/{categoryId}`
  - Owner UID stamped strictly from `FirebaseAuth.instance.currentUser?.uid` (never trusted from UI state)
  - Account-keyed BLoCs (`ValueKey('auth_scope_$uid')`) reset all in-memory state and cancel streams immediately on logout or account switch
  - Strict `firestore.rules` enforcing owner-only read/write and explicitly denying legacy top-level collections
- **Complete Transaction CRUD**
  - Create, read, update, and delete both **Income** and **Expense** transactions
  - Fields: amount, type (`Income` | `Expense`), category, description/note, date, payment method (`Cash`, `UPI`, `Credit Card`, `Debit Card`, `Bank Transfer`, `Other`)
  - Built-in categories: **Food**, **Shopping**, **Entertainment**, **Travel**, **Home Rent**, **Recharge**, **Other** (plus Income categories and custom user categories)
  - Form validation (missing fields, zero/negative values, >2 decimal places, max limits, date bounds, note length)
  - Duplicate-submission protection (in-flight BLoC guard + disabled button & loading indicator)
  - Clear loading, empty, success, and error states across screens
- **Dynamic Dashboard**
  - Real-time **Total Balance**, **Total Income**, **Total Expenses**, and **Recent Transactions** driven by Cloud Firestore
  - Centralized integer-paise calculation (`Total Balance = Total Income - Total Expenses`) to prevent floating-point drift
  - Privacy hide/show toggle for balances and amounts
  - Filter by period, payment method, and sort order
- **Interactive Analytics (Syncfusion Flutter Charts)**
  - **Income vs. Expense** separation toggle (`Expenses` / `Income` / `All`)
  - **Category-wise Pie Chart** breakdown
  - **Spending Trend** spline area chart (with local timezone/IST-safe boundaries)
  - **Top 5 Categories** horizontal bar chart
  - **Payment Method Split** doughnut chart
  - Period selector: `Today`, `Week`, `Month`, `Year`, and **Custom Date Range**
- **Responsive UI & Theming**
  - Adapts across mobile (`BottomNavigationBar`), tablet, and desktop/web (`NavigationRail`)
  - Consistent **Light Mode** (Pastel Bliss palette: `#F8EDEB`, `#FCD5CE`, `#F9DCC4`, `#FEC89A`, `#FFB5A7`) and **Dark Mode** (dark navy with vibrant purple/blue accents), persisted locally via `shared_preferences`
  - Multi-currency display preference

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| **Frontend** | Flutter, Dart (`>=3.12.0 <4.0.0`) |
| **State Management** | `flutter_bloc`, `bloc`, `equatable` |
| **Authentication** | `firebase_auth`, `google_sign_in` |
| **Database** | `cloud_firestore` |
| **Charts** | `syncfusion_flutter_charts` |
| **Utilities** | `intl`, `uuid`, `shared_preferences`, `font_awesome_flutter` |

---

## Project Structure

```text
budget_manager/
├── lib/
│   ├── app.dart                      # Root BlocProvider<AuthenticationBloc>
│   ├── app_view.dart                 # Auth-keyed subtree & theme configuration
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
│   └── theme/                        # Light & Dark ThemeData and color tokens
├── packages/
│   ├── expense_repository/           # Expense/Category models, entities, default categories, FirebaseExpenseRepo
│   └── user_repository/              # User model/entity, FirebaseUserRepo
├── test/
│   ├── isolation_and_crud_test.dart  # Multi-user isolation, BLoC reset, duplicate guard, schema tests
│   └── calculations_and_validation_test.dart # Paise math, validation, date boundary, tooltip & color tests
├── firebase.json                     # Firebase CLI configuration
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
- [Firebase CLI](https://firebase.google.com/docs/cli) (for deploying security rules / hosting)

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
Sensitive/local Firebase config files are intentionally ignored by `.gitignore`:
- **Android:** Download `google-services.json` from Firebase Console and place it at `android/app/google-services.json`.
- **iOS / macOS:** Download `GoogleService-Info.plist` and place it at `ios/Runner/GoogleService-Info.plist` (and `macos/Runner/` if targeting macOS).
- **Web / Multi-platform:** Run `flutterfire configure` locally to generate `lib/firebase_options.dart` (also gitignored).

In the Firebase Console:
1. Enable **Authentication** → **Email/Password** and **Google** sign-in providers.
2. Create a **Cloud Firestore** database.

### 4. Deploy Firestore Security Rules
```bash
firebase login
firebase deploy --only firestore:rules
```

> **Security Tip:** In Google Cloud Console → **APIs & Services → Credentials**, restrict your Firebase API keys by Android package name + SHA-1 fingerprint (or HTTP referrer for Web) and limit allowed APIs to only the Firebase services you use.

### 5. Run the app
```bash
# Mobile / emulator
flutter run

# Web (Chrome)
flutter run -d chrome
```

---

## Testing & Verification

Run static analysis and the automated test suite:
```bash
flutter analyze
flutter test
```

### Manual Multi-User Isolation Checklist
1. Register/sign in as Account A (`userA@example.com`) and add an expense (e.g., `Food`, `150`, `Cash`, `24/06/2026`).
2. Reload/restart the app and verify the transaction persists and updates Balance/Analytics accurately.
3. Edit and delete a transaction to verify full CRUD persistence.
4. Sign out and sign in as Account B (`userB@example.com`). Confirm Account B sees an empty state (zero records or filters carried over from Account A).
5. Attempt to read/modify Account A's document under `users/{uidA}/transactions/{txId}` while authenticated as Account B — Firestore must return `permission-denied`.

---

## Deployment

### Firebase Hosting (Web)
```bash
flutter build web --release
firebase init hosting   # Choose build/web as public directory, configure as SPA
firebase deploy --only hosting
```

### Android Release Build
```bash
flutter build apk --release
# or for Play Store:
flutter build appbundle --release
```

*(Store signing files such as `android/key.properties` and `*.jks`/`*.keystore` locally — they are already excluded by `.gitignore`.)*

---

## License

This project is open for learning and personal portfolio use. Replace this section with your preferred license (e.g., MIT) before public distribution.
