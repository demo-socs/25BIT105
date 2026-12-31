# Capora — Android Shelter Management Application

- **Application Name:** Capora
- **Application ID:** `com.capora.sheltermanagement`
- **Source Code:** [`capora/`](capora/) (43 Dart files under `capora/lib/`)
- **APK Download (GitHub Release):** [Download `capora-release.apk` (v1.0.0)](https://github.com/demo-socs/25BIT105/releases/latest/download/capora-release.apk)
- **APK Build Artifacts (GitHub Actions):** [Build Capora Release APK](https://github.com/demo-socs/25BIT105/actions/workflows/build-apk.yml)

## Installation Instructions

### On Android Devices (APK)
1. Download `capora-release.apk` from the [GitHub Release](https://github.com/demo-socs/25BIT105/releases/latest) (or from the latest successful **Build Capora Release APK** workflow artifact).
2. Enable **Install unknown apps** for your browser or file manager when prompted (Android 5.0 / API 21+).
3. Open the downloaded `.apk` and tap **Install**.

### Build From Source
```bash
git clone https://github.com/demo-socs/25BIT105.git
cd 25BIT105/capora
flutter pub get
flutter test
flutter build apk --release
```

### Run on Localhost (Web)
```bash
cd 25BIT105/capora
flutter run -d chrome
```

See [capora/README.md](capora/README.md) for the complete list of features, technologies, project structure, demo accounts, and technical workflow.
