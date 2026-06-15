# EduApp — Assignment 3: Offline Support & State Management Upgrade

> **Branch:** `feature/offline-cache-and-state-management`  
> **Student:** Rayyan — SE221001  
> **Course:** Mobile Application Development — SE 8B

---

## Overview

This is Assignment 3, built on top of the Assignment 2 Flutter CRUD app.  
It adds **offline-first data persistence (Hive)**, a proper **Provider-based state management** layer, a full **Repository Pattern**, **optimistic UI updates**, and several UX improvements.

---

## Branch

```
feature/offline-cache-and-state-management
```

---

## Packages Used

| Package | Version | Purpose |
|---|---|---|
| `provider` | ^6.1.2 | State management (ChangeNotifier) |
| `hive` | ^2.2.3 | Local storage / offline cache |
| `hive_flutter` | ^1.1.0 | Hive Flutter integration + path init |
| `connectivity_plus` | ^6.0.3 | Detect online / offline status |
| `http` | ^1.2.1 | API HTTP calls (unchanged) |
| `build_runner` | ^2.4.9 | Code generation for Hive adapters |
| `hive_generator` | ^2.0.1 | Generates TypeAdapter for CourseModel |

---

## Architecture

```
UI (Screens / Widgets)
        │
        ▼
CourseController  ◄── Provider (ChangeNotifier)
        │
        ▼
CourseRepository  ◄── Decides: API or Cache?
     │       │
     ▼       ▼
CourseService  LocalStorageService
(HTTP/API)     (Hive box)
                    ▲
              ConnectivityService
              (online check)
```

### Layers explained

| Layer | File | Responsibility |
|---|---|---|
| **API Service** | `lib/services/course_service.dart` | Pure HTTP: GET, POST, PUT, DELETE. No caching logic. |
| **Local Storage** | `lib/services/local_storage_service.dart` | Hive box wrapper: read, write, delete cached courses. |
| **Connectivity** | `lib/services/connectivity_service.dart` | Checks if device is online using `connectivity_plus`. |
| **Repository** | `lib/repositories/course_repository.dart` | Decides between API and local storage. Syncs cache after API success. |
| **Controller** | `lib/controllers/course_controller.dart` | Provider ChangeNotifier. Holds state (loading/success/error/offline). Handles optimistic updates. |
| **UI** | `lib/screens/courses/` | Consumes controller via `Consumer<CourseController>`. Pure presentation. |

---

## Offline Support

**Strategy: API-first with cache fallback**

1. On `loadCourses()`, the repository checks connectivity.
2. **Online:** fetches from JSONPlaceholder API → saves result to Hive → returns data.
3. **Offline (or API fails):** reads from the Hive box → returns cached data.
4. The controller sets `ApiState.offlineSuccess` so the UI shows an offline banner.
5. Pull-to-refresh re-runs the same flow, syncing the cache when back online.

**Local adds while offline:** if `addCourse()` is called while offline, the optimistic entry is persisted to the local Hive box and shown in the UI without an API round-trip.

---

## State Management

**Provider + ChangeNotifier**

The `CourseController` exposes these states via `ApiState` enum:

| State | Meaning |
|---|---|
| `idle` | Initial state, nothing loaded |
| `loading` | Fetching / mutating data |
| `success` | Data loaded from API |
| `offlineSuccess` | Data loaded from local cache |
| `error` | Network or API error |

All screens use `Consumer<CourseController>` or `context.watch<CourseController>()` — no `setState` in the course layer.

---

## Optimistic UI Updates

| Operation | Behaviour | Rollback |
|---|---|---|
| **Add** | Course inserted at top of list instantly | Removed if API fails |
| **Update** | Course updated in list instantly | Reverted to original if API fails |
| **Delete** | Course removed from list instantly | Re-inserted at original position if API fails |

On rollback, a red snackbar informs the user.

---

## UX Improvements

- **Pull-to-refresh** — drag down on the list to re-fetch
- **Offline banner** — yellow strip when showing cached data
- **Search / filter** — search icon in AppBar; filters by title, description, or ID in real-time
- **Empty state** — dedicated UI when no courses exist or no search results match
- **Loading indicators** — subtle spinner in the header row during background refreshes
- **Connectivity badge** — AppBar chip changes from "JSONPlaceholder API" → "Offline — Cached Data"

---

## How to Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Hive adapter (already included in repo, but re-run if needed)
flutter pub run build_runner build --delete-conflicting-outputs

# 3. Run
flutter run
```

---

## Screenshots

> *(Add screenshots after running on device/emulator)*

| Online State | Offline Banner | Search | Empty State |
|---|---|---|---|
| ![online]() | ![offline]() | ![search]() | ![empty]() |

---

## File Structure

```
lib/
├── main.dart                          # Hive init + MultiProvider setup
├── controllers/
│   ├── auth_controller.dart           # Auth (unchanged from A2)
│   └── course_controller.dart         # ✨ NEW — Provider state management
├── repositories/
│   └── course_repository.dart         # ✨ NEW — Repository pattern
├── services/
│   ├── course_service.dart            # HTTP-only API layer
│   ├── local_storage_service.dart     # ✨ NEW — Hive wrapper
│   └── connectivity_service.dart      # ✨ NEW — Online/offline check
├── models/
│   ├── course_model.dart              # ✨ Updated — Hive annotations
│   └── course_model.g.dart            # ✨ NEW — Generated Hive adapter
├── enums/
│   ├── api_state.dart                 # ✨ Updated — added offlineSuccess
│   └── app_enums.dart
├── screens/
│   ├── courses/
│   │   ├── course_list_screen.dart    # ✨ Rewritten — Consumer, search, PTR
│   │   └── course_form_screen.dart    # ✨ Updated — uses Provider
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── dashboard_screen.dart
│   └── detail_screen.dart
├── widgets/
│   ├── offline_banner.dart            # ✨ NEW
│   ├── custom_text_field.dart
│   └── gradient_scaffold.dart
├── utils/app_theme.dart
└── validators/app_validator.dart
```
