# Tractor Work Rate Calculator (Flutter)

A Flutter mobile application that helps farmers estimate tractor productivity from completed fieldwork using manual inputs — completely offline.

## Problem & Solution

- **Problem**: A farmer wants a quick estimate of machine productivity from completed work.
- **Solution**: Enter field area and hours worked to calculate area covered per hour, backed by four additional planning and tracking utilities.

## 5 Core Functions

1. **Work Rate Calculator (`Rate` tab)**
   - Select operation/implement (Plowing, Rotavator, Harrowing, Seeding, Spraying, Harvesting, Other) and area unit (Acres, Hectares, Sq. Meters, Cents, Gunta).
   - Enter field area, hours, optional minutes, and optional notes.
   - Displays work rate in the selected unit/hr plus Acres/hr and Hectares/hr, productivity rating (`Low`, `Average`, `High`, `Excellent`), and a **Save to Work Log** action.

2. **Time-to-Complete Estimator (`Time` tab)**
   - Enter remaining field area and tractor work rate (or tap to reuse the latest calculated rate from tab 1).
   - Displays total time (`Xh Ym` and decimal hours) plus estimated days for 6-hour and 8-hour shifts.

3. **Fuel Efficiency & Cost Estimator (`Fuel` tab)**
   - Enter area covered, hours worked, fuel consumed (L), and fuel price per liter.
   - Outputs total fuel cost, liters/hour, liters/area, cost/hour, and cost/area.

4. **Area & Rate Unit Converter (`Convert` tab)**
   - Toggle between **Area** mode and **Work Rate** mode.
   - Converts simultaneously across Acres, Hectares, Sq. Meters, Cents, and Gunta.

5. **Work Log & Productivity Rating (`Log` tab)**
   - Offline storage via `shared_preferences`.
   - Displays KPI summary (weighted average Acres/hr, total area, total jobs, total hours), operation filter chips, productivity rating badges, delete entry, and clear-all confirmation.

## Project Structure

```text
flutter_app/
├── pubspec.yaml
├── analysis_options.yaml
├── android/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/
│   ├── services/
│   ├── theme/
│   ├── widgets/
│   └── screens/
└── test/
```

## Run Locally (Requires Flutter SDK)

> **Note**: Flutter SDK was not installed on the build machine where this source was authored, so run the commands below after installing Flutter 3.24+ (with Dart 3.4+).

```bash
cd flutter_app
flutter pub get
flutter analyze
flutter test
flutter run
```

To build an Android release APK:

```bash
flutter build apk --release
```

The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

## Application Details

- **Package / Application ID**: `com.yeswanth.tractorworkrate`
- **Repository**: `https://github.com/yeswanth22j24-collab/YESWANTH.git`
- **Offline Storage Key**: `tractor_work_logs_v1`
