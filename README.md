# EduApp — Flutter Authentication App

**Student:** M Rayyan Khan  
**Student ID:** SE 221001  
**Course:** Mobile App Development  
**Class:** SE 8B  

---

## Project Overview

A complete multi-screen Flutter application featuring user authentication, form validation, and navigation. Built with clean architecture principles — separation of UI and business logic, reusable components, and enums for all categorical values.

## Features

| Screen | Features |
|--------|----------|
| **Register** | First/last name, email, gender dropdown, password with strength meter, confirm password, real-time validation, animated submit button |
| **Login** | Email/password, show/hide toggle, animated Remember Me, session persistence |
| **Dashboard** | User greeting, avatar, 3 stats cards, subject list with gradient cards |
| **Detail** | Subject banner, course overview, schedule & venue, colorful UI |

## Architecture

```
lib/
├── controllers/    ← Business logic (AuthController)
├── enums/          ← Gender, AuthState, AppRoute, SubjectCategory
├── models/         ← UserModel, SubjectModel
├── screens/        ← 4 screens (Register, Login, Dashboard, Detail)
├── utils/          ← AppTheme (colors, gradients, text styles)
├── validators/     ← AppValidator (email, password, name, gender)
└── widgets/        ← GradientScaffold, CustomTextField (reusable)
```

## Requirements Met

- ✅ Registration with all required fields + gender dropdown
- ✅ Password: min 6 chars, 1 uppercase, 1 special character
- ✅ Real-time validation + password strength indicator
- ✅ Submit button disabled until form valid
- ✅ Login with email/password + show/hide eye icon
- ✅ Remember Me checkbox (SharedPreferences session)
- ✅ Dashboard with user name, avatar initials, subjects list
- ✅ Detail screen with subject name, banner, description, schedule
- ✅ Custom `AppValidator` class (email, password, empty field, name)
- ✅ Enums: `Gender`, `AuthState`, `AppRoute`, `SubjectCategory`
- ✅ Controller layer: `AuthController extends ChangeNotifier`
- ✅ Navigation with route arguments

---

## 🚀 How to Run (Step-by-Step)

### Step 1 — Install Flutter (if not installed)

1. Go to: **https://flutter.dev/docs/get-started/install**
2. Download Flutter for Windows
3. Extract to `C:\flutter`
4. Add `C:\flutter\bin` to your system PATH:
   - Search "Environment Variables" in Windows
   - Edit `Path` → Add `C:\flutter\bin`
5. Open a new terminal and run: `flutter doctor`

### Step 2 — Install Android Studio

1. Download from: **https://developer.android.com/studio**
2. Install Android Studio
3. During setup, install: Android SDK, Android Virtual Device (AVD)
4. Go to **Tools → SDK Manager** → Install SDK Platform 33+
5. Go to **Tools → Device Manager** → Create Virtual Device (Pixel 6, API 33)

### Step 3 — Run the Project

```bash
# Extract the zip, then open terminal in project folder
cd flutter_auth_app_upgraded

# Get dependencies
flutter pub get

# Run on emulator (start AVD from Android Studio first)
flutter run

# OR run on Chrome (easier for quick testing)
flutter run -d chrome
```

### Step 4 — Test the App Flow

1. **Register screen** appears first
2. Fill in: First Name, Last Name, Email, Gender, Password (must have uppercase + special char e.g. `Test@123`), Confirm Password
3. Tap **Create Account** → success dialog → Go to Login
4. Login with the same email/password
5. Dashboard shows your name and 3 subjects
6. Tap any subject → Detail screen
7. Logout → returns to Login

---

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.2.2
  cupertino_icons: ^1.0.6
```

Install with: `flutter pub get`

---

## Screenshots

> Run the app and take screenshots — screens include:
> Register, Login, Dashboard, Detail (all with colorful gradient UI)

