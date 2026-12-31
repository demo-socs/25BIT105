# Capora

**Application Name:** Capora  
**Application ID:** `com.capora.sheltermanagement`  
**Platform:** Android (API 21+ / Android 5.0+) built with Flutter & Dart

Capora is a mobile shelter management, emergency readiness, and incident tracking application designed for shelter administrators, site coordinators, and response teams.

---

## Features

- **Splash & Onboarding:** Responsive animated splash screen and 3-step onboarding walkthrough explaining Capora's core workflows.
- **Secure Authentication & RBAC:** User registration and login using 16-byte `Random.secure()` salts, 5,000-round iterated SHA-256 hashing, constant-time comparison, 5-attempt / 60s lockout protection, and role-based permissions (`Admin`, `Coordinator`, `Viewer`).
- **Editable User Profile:** View and update personal details (name, role/title, phone, organization, bio) and toggle Light/Dark Material 3 themes.
- **Shelter Statistics Dashboard:** Live **Total Capacity**, **Occupied Spaces**, **Available Spaces**, staff on duty, unit capacity progress bars, and operations checklist.
- **Shelter Directory & Filtering:** Search shelters by name or location, filter by city, availability (`All`, `Available`, `Full`), shelter type (`Emergency`, `Family`, `Medical`, `Youth`), and required facilities.
- **Detailed Shelter Pages:** View eligibility, check-in policy, unit breakdown, contact details, one-tap copy phone/address, live **Check-In / Check-Out**, and **Manage Capacity** controls.
- **Emergency Alerts & Notifications:** Severity-tagged alerts (`Info`, `Warning`, `Critical`), unread badge, acknowledge/read tracking, and coordinator alert broadcasting.
- **Emergency Preparedness & Evacuation:** Interactive categorized readiness checklist (`Water & Food`, `Medical & First Aid`, `Power & Comms`, `Shelter & Safety`) and a 6-step interactive evacuation safety guide.
- **Incident Reporting & Tracking:** Validated incident submission form, status filters (`Open`, `Investigating`, `Resolved`), and expandable incident history timeline with tracking updates.
- **Emergency Contacts, Safety Resources & Offline Vault:** 24/7 dispatch numbers, radio channels, first-aid/fire/weather protocols, and an **Offline Safety Vault** for zero-network access.
- **Admin Shelter Console & User Management:** Create/remove shelters, toggle intake status, and manage team accounts and RBAC roles.
- **Persistent Local Database & Sync:** Local JSON database (`capora_store.json`) with pending-change tracking and multi-network reachability checks.

---

## Technologies

- **Framework:** Flutter (Material 3)
- **Language:** Dart (`sdk: ^3.14.4`)
- **Android Build:** Gradle Kotlin DSL (`build.gradle.kts`), `minSdk = 21`, `multiDexEnabled = true`
- **Security & Hashing:** Pure Dart `dart:math` (`Random.secure()`), `dart:convert`, `dart:typed_data` (iterated SHA-256)
- **Persistence & Networking:** `dart:io` file-backed JSON store (`DatabaseService`) and multi-host DNS reachability (`ConnectivityService`)

---

## Project Structure

```text
capora/lib/
├── main.dart                  # App entry point & DB initialization
├── core/                      # App-wide constants
├── theme/                     # Material 3 light & dark themes
├── models/                    # Data models & barrel export
├── services/                  # Auth, Shelter, Alert, Incident, DB, Connectivity, Offline services
├── widgets/                   # Reusable UI components (MetricCard, SectionHeader, StatusBadge)
└── screens/
    ├── auth/                  # Splash, Onboarding, Login/Register
    ├── dashboard/             # AppShell, Home, Explore, Activity, Profile
    ├── shelters/              # Shelter directory & detailed shelter view
    ├── safety/                # Alerts, Preparedness, Evacuation, Incidents, Resources, Offline Vault
    └── admin/                 # Admin Shelter Console & User/Role Management
```

---

## Installation Steps

### Prerequisites
- Flutter SDK (Dart `^3.14.4`)
- Android Studio / Android SDK (API 21+)
- Git

### Setup & Run
```bash
# 1. Clone the repository
git clone https://github.com/demo-socs/25BIT105.git
cd 25BIT105/capora

# 2. Install Flutter dependencies
flutter pub get

# 3. Run widget tests
flutter test

# 4. Run on a connected Android device or emulator
flutter run

# 5. Build a release APK
flutter build apk --release
```

### Demo Accounts
- **Admin:** `admin@capora.app` / `Capora@2026`
- **Coordinator:** `coordinator@capora.app` / `Capora@2026`

---

## Technical Workflow

1. **Initialization:** `main.dart` initializes `WidgetsFlutterBinding` and `DatabaseService.instance.init()`, loading persisted shelter data from `capora_store.json`.
2. **Entry Flow:** `SplashScreen` → `OnboardingScreen` → `AuthScreen` → `AppShell` (5-tab `NavigationBar`: `Home`, `Explore`, `Shelters`, `Activity`, `Profile`).
3. **Reactive State & Persistence:** Services (`ShelterService`, `AlertService`, `IncidentService`, `OfflineSafetyService`, `ConnectivityService`, `DatabaseService`) extend `ChangeNotifier` and update UI screens via `ListenableBuilder`. Mutations persist to `DatabaseService` and increment the pending sync counter.
4. **Synchronization & Offline Fallback:** `DatabaseService.synchronize()` probes network reachability via `ConnectivityService.checkConnectivity()` (`dns.google`, `example.com`). When online, pending changes are marked synced; when offline, changes remain queued locally and essential safety data stays available in `OfflineSafetyScreen`.
5. **Role-Based Access Control (RBAC):** `AuthUser` exposes `canManageShelters`, `canManageUsers`, `canCheckInOut`, and `canBroadcastAlerts` to gate admin and coordinator actions across the UI.
