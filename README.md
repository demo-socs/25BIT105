# Capora

- **Application Name:** Capora
- **Application ID:** `com.capora.sheltermanagement`
- **End Users:** Shelter Administrators, Site Coordinators, Emergency Response Staff, and Viewers/Volunteers
- **Technical Flow:**
  1. `main.dart` initializes `WidgetsFlutterBinding` and `DatabaseService.instance.init()`, hydrating persisted shelter data.
  2. `SplashScreen` → `OnboardingScreen` → `AuthScreen` (salted SHA-256 + RBAC) → `AppShell` (5-tab `NavigationBar`: `Home`, `Explore`, `Shelters`, `Activity`, `Profile`).
  3. Reactive services (`ShelterService`, `AlertService`, `IncidentService`, `OfflineSafetyService`, `ConnectivityService`, `DatabaseService`) extend `ChangeNotifier` and update screens via `ListenableBuilder`.
  4. `DatabaseService.synchronize()` checks network reachability via `ConnectivityService.checkConnectivity()` (`dns.google`, `example.com`). When online, changes sync; when offline, changes queue locally and essential safety data remains accessible in `OfflineSafetyScreen`.
  5. Role-based permissions (`canManageShelters`, `canManageUsers`, `canCheckInOut`, `canBroadcastAlerts`) gate admin and coordinator actions across the app.
- **Application Features:**
  - Responsive animated **Splash Screen** and 3-step **Onboarding**
  - Secure **Registration & Login** (16-byte `Random.secure()` salt, 5,000-round iterated SHA-256, 5-attempt lockout) and **RBAC** (`Admin`, `Coordinator`, `Viewer`)
  - **Editable User Profile** and Light/Dark Material 3 theme toggle
  - **Shelter Statistics Dashboard** (Total Capacity, Occupied Spaces, Available Spaces, staff on duty, unit capacity bars, operations checklist)
  - **Shelter Directory & Filters** (search by name/location; filter by city, availability, type, and required facilities)
  - **Detailed Shelter Pages** with live **Check-In / Check-Out**, **Manage Capacity**, eligibility, unit breakdown, and one-tap copy phone/address
  - **Emergency Alerts & Notifications** (`Info`, `Warning`, `Critical`), unread badge, acknowledge/read controls, and broadcasting
  - **Emergency Preparedness Checklist** & 6-step **Evacuation Safety Guide**
  - **Incident Reporting & History Timeline** with form validation, status filters, and tracking updates
  - **Emergency Contacts, Safety Resources & Offline Safety Vault**
  - **Admin Shelter Console & User/Role Management**
  - **Cross-Platform Local Database & Sync** (Android IO & Web localhost support)

---

**Platform:** Android (API 21+ / Android 5.0+) & Web (Localhost) built with Flutter & Dart  
**Repository:** https://github.com/demo-socs/25BIT105  
**Direct APK Download:** [Download `capora-release.apk` (v1.0.0)](https://github.com/demo-socs/25BIT105/releases/latest/download/capora-release.apk)  
**GitHub Releases:** https://github.com/demo-socs/25BIT105/releases/latest  
**Build Workflow:** https://github.com/demo-socs/25BIT105/actions/workflows/build-apk.yml

---

## Technologies

- **Framework:** Flutter (Material 3, Android & Web)
- **Language:** Dart (`sdk: ^3.14.4`)
- **Android Build:** Gradle Kotlin DSL (`build.gradle.kts`), `minSdk = 21`, `multiDexEnabled = true`
- **Security & Hashing:** Pure Dart `dart:math` (`Random.secure()`), `dart:convert`, `dart:typed_data` (iterated SHA-256)
- **Persistence & Networking:** Conditional IO/Web `DatabaseService` and multi-host DNS `ConnectivityService`
- **CI/CD:** GitHub Actions (`.github/workflows/build-apk.yml`) compiling & publishing `capora-release.apk`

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

## Installation Instructions

### Option 1: Install APK on Android Phone
1. Download [`capora-release.apk`](https://github.com/demo-socs/25BIT105/releases/latest/download/capora-release.apk) (or double-click `download-apk.bat` on Windows to save it into `apk\capora-release.apk`).
2. On your Android device (Android 5.0 / API 21+), allow **Install unknown apps** for your browser or file manager.
3. Tap `capora-release.apk` to install and open **Capora**.

### Option 2: Run Localhost Preview (`http://localhost:8080`)
- Double-click **`run-localhost.bat`** in the project root to start the preview server and automatically open `http://localhost:8080`.

### Option 3: Build & Test From Source
```bash
git clone https://github.com/demo-socs/25BIT105.git
cd 25BIT105/capora

flutter pub get
flutter test
flutter run -d chrome         # Localhost preview
flutter build web             # Production web bundle
flutter build apk --release   # Production Android APK
```

### Demo Accounts
- **Admin:** `admin@capora.app` / `Capora@2026`
- **Coordinator:** `coordinator@capora.app` / `Capora@2026`
