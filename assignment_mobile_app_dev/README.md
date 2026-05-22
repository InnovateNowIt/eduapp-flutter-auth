# EduApp — Flutter Authentication + CRUD API Integration

## Project Information
| Field | Details |
|---|---|
| **Student Name** | Rayyan |
| **Student ID** | SE221001 |
| **Course** | Mobile App Development |
| **Class** | SE 8B |
| **Assignment** | Assignment 2 — CRUD API Integration |
| **Branch** | `feature/course-api-integration` |

---

## API Used
**JSONPlaceholder** — Free fake REST API for testing and prototyping.

- **Base URL:** `https://jsonplaceholder.typicode.com`
- **Endpoint Used:** `/posts` (used as "courses")
- **Documentation followed:** https://jsonplaceholder.typicode.com/guide

---

## CRUD Operations Implemented

| Operation | HTTP Method | Endpoint | Description |
|---|---|---|---|
| Read | `GET` | `/posts` | Fetch all courses with loading & error states |
| Create | `POST` | `/posts` | Add new course, updates UI immediately |
| Update | `PUT` | `/posts/{id}` | Edit course with pre-filled form |
| Delete | `DELETE` | `/posts/{id}` | Delete with confirmation dialog |

---

## Architecture

```
lib/
├── main.dart
├── enums/
│   ├── app_enums.dart          # Gender, AuthState, AppRoute, SubjectCategory
│   └── api_state.dart          # ApiState (idle, loading, success, error)
├── models/
│   ├── user_model.dart
│   ├── subject_model.dart
│   └── course_model.dart       # NEW — JSONPlaceholder post model
├── services/
│   └── course_service.dart     # NEW — all API calls isolated here
├── controllers/
│   ├── auth_controller.dart
│   └── course_controller.dart  # NEW — CRUD business logic
├── validators/
│   └── app_validator.dart
├── utils/
│   └── app_theme.dart
├── widgets/
│   ├── custom_text_field.dart
│   └── gradient_scaffold.dart
└── screens/
    ├── register_screen.dart
    ├── login_screen.dart
    ├── dashboard_screen.dart   # UPDATED — added API Courses banner
    ├── detail_screen.dart
    └── courses/
        ├── course_list_screen.dart  # NEW — Read + Delete
        └── course_form_screen.dart  # NEW — Create + Update form
```

---

## How to Run

### Requirements
- Flutter SDK (3.0+) — https://flutter.dev/docs/get-started/install
- Android Studio + emulator OR physical Android device

### Steps
```bash
# 1. Extract zip, open terminal in project folder
cd flutter_auth_app_upgraded

# 2. Get all dependencies
flutter pub get

# 3. Run on emulator or device
flutter run
```

### For Physical Phone
- Enable USB Debugging (Settings → Developer Options)
- Connect via USB → `flutter run`

---

## New Dependencies Added
```yaml
http: ^1.2.1   # For REST API calls (GET, POST, PUT, DELETE)
```

---

## Branch Info
All CRUD work is on branch: **`feature/course-api-integration`**

```bash
# To switch to this branch after cloning
git checkout feature/course-api-integration
```

---

## Features Checklist

**Assignment 1 (existing):**
- [x] Registration with validation
- [x] Login with Remember Me
- [x] Dashboard with subjects
- [x] Detail screen
- [x] Enums, Controller layer, Validator class

**Assignment 2 (new):**
- [x] GET — fetch courses from JSONPlaceholder API
- [x] POST — add new course via API
- [x] PUT — update existing course via API
- [x] DELETE — delete course with confirmation
- [x] Loading indicator during API calls
- [x] Error state handling (network errors etc.)
- [x] Separate service layer (`CourseService`)
- [x] Separate controller layer (`CourseController`)
- [x] `ApiState` enum for state management
- [x] `CourseModel` with `fromJson` / `toJson`
- [x] UI reflects all changes after API response
