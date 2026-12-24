# Implementation Plan — Tractor Work Rate Calculator (Flutter)

## 1. Goal

Build a clean, offline-first **Flutter** mobile application (`flutter_app/`) that helps farmers quickly estimate tractor and implement productivity from completed fieldwork.

- **Problem**: A farmer may want a quick estimate of machine productivity from completed work.
- **Solution**: Calculate area covered per hour from manual inputs (field area and hours worked), plus four supporting farm productivity calculators and an offline work log.
- **GitHub Target**: `https://github.com/yeswanth22j24-collab/YESWANTH.git`
- **Commit Workflow**: 20 meaningful checkpoints × 2 commits each (primary change + `docs(changelog)` entry) = **40 commits**.

## 2. Five Core Functions

| # | Function | Screen | Description |
|---|---|---|---|
| 1 | **Work Rate Calculator** | `WorkRateScreen` | Enter field area, hours (+ optional minutes), unit, and operation type to calculate area/hr, equivalent Acres/hr & Hectares/hr, productivity rating, and save directly to Work Log. |
| 2 | **Time-to-Complete Estimator** | `TimeEstimatorScreen` | Enter remaining field area and work rate (or reuse latest calculated rate) to estimate hours/minutes and working days required. |
| 3 | **Fuel Efficiency & Cost Estimator** | `FuelCostScreen` | Enter area, hours, fuel consumed (L), and price per liter to compute L/hr, L/area, total cost, cost/hr, and cost/area. |
| 4 | **Area & Rate Unit Converter** | `UnitConverterScreen` | Convert area or work rate simultaneously across Acres, Hectares, Sq. Meters, Cents, and Gunta. |
| 5 | **Work Log & Productivity Rating** | `WorkLogScreen` | Save completed jobs locally with `SharedPreferences`, view KPI summary (jobs, total area, total hours, average rate), filter by operation, inspect rating badge, and delete entries. |

## 3. Architecture & Folder Structure

```text
flutter_app/
├── pubspec.yaml
├── analysis_options.yaml
├── .gitignore
├── README.md
├── android/
│   ├── build.gradle.kts
│   ├── settings.gradle.kts
│   ├── gradle.properties
│   └── app/
│       ├── build.gradle.kts
│       └── src/main/
│           ├── AndroidManifest.xml
│           ├── kotlin/com/yeswanth/tractorworkrate/MainActivity.kt
│           └── res/values/styles.xml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/
│   │   ├── area_unit.dart
│   │   ├── productivity_rating.dart
│   │   ├── work_log_entry.dart
│   │   └── calculation_results.dart
│   ├── services/
│   │   ├── tractor_calculator_service.dart
│   │   ├── unit_converter_service.dart
│   │   └── work_log_storage_service.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   ├── widgets/
│   │   ├── numeric_input_field.dart
│   │   ├── result_metric_card.dart
│   │   ├── unit_selector_chips.dart
│   │   ├── productivity_badge.dart
│   │   └── empty_state_view.dart
│   └── screens/
│       ├── home_shell.dart
│       ├── work_rate_screen.dart
│       ├── time_estimator_screen.dart
│       ├── fuel_cost_screen.dart
│       ├── unit_converter_screen.dart
│       └── work_log_screen.dart
└── test/
    ├── tractor_calculator_service_test.dart
    ├── unit_converter_service_test.dart
    └── work_log_entry_test.dart
```

## 4. Offline-First Data Model

- All calculations are pure Dart functions with zero network dependency.
- `WorkLogEntry` serializes to JSON and persists locally via `shared_preferences`.
- Normalized fields store `areaInAcres` and `rateInAcresPerHour` internally so summary averages remain consistent even when individual entries use different units.

## 5. Theme & UX

- Agricultural Material 3 palette inspired by John Deere / field green (`#1B5E20`) with warm amber harvest accents (`#E65100` / `#F59E0B`) and crisp neutral backgrounds.
- Bottom `NavigationBar` with 5 concise destinations: **Rate**, **Time**, **Fuel**, **Convert**, **Log**.
- Large numeric touch targets suitable for outdoor sunlight readability.

## 6. Commit Progression Plan (20 Checkpoints = 40 Commits)

1. Implementation plan (`IMPLEMENTATION_PLAN.md`)
2. Flutter config (`pubspec.yaml`, `analysis_options.yaml`, `.gitignore`)
3. Android shell (`Manifest`, Gradle Kotlin DSL, `MainActivity`, styles)
4. Area unit model (`area_unit.dart`)
5. Work log & productivity rating models
6. Calculation result models
7. Core calculator service (work rate, time, fuel)
8. Unit converter service
9. Offline SharedPreferences storage service
10. Material 3 theme & colors
11. Reusable input/metric/unit widgets
12. Productivity badge & empty state widgets
13. Function 1: Work Rate Calculator screen
14. Function 2: Time-to-Complete Estimator screen
15. Function 3: Fuel Efficiency & Cost screen
16. Function 4: Unit Converter screen
17. Function 5: Work Log & Rating screen
18. App entry, theme wiring, and 5-tab `HomeShell`
19. Unit tests for services and models
20. Flutter README and setup guide

## 7. Verification Notes

- Flutter/Dart SDK is not installed in the current environment, so `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk` must be run once Flutter is installed locally.
- Existing `Source-Code/` Expo template files are preserved untouched.
