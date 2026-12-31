# Capora

A complete Flutter Android application (`com.capora.sheltermanagement`) for shelter management, emergency readiness, and incident tracking.

## Features
- Responsive Splash & 3-step Onboarding
- Secure Registration & Login (16-byte `Random.secure()` salt, iterated SHA-256, lockout protection)
- Role-Based Access Control (Admin, Coordinator, Viewer) & User Management
- Shelter Dashboard (Total Capacity, Occupied Spaces, Available Spaces)
- Searchable & Filterable Shelter Directory (by name, location, availability, and facilities)
- Detailed Shelter Pages with live Check-In / Check-Out & Capacity Management
- Emergency Alerts & Notifications, Preparedness Checklist, Evacuation Safety Guide
- Validated Incident Reporting & Incident History/Tracking Timeline
- Emergency Contacts, Safety Resources & Offline Safety Vault
- Android 5.0+ (API 21+) & Multi-Network Reachability Support

## Build & Test
```bash
flutter pub get
flutter test
flutter build apk --release
```
