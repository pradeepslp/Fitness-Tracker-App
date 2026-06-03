# FitTrack – Fitness Tracker App

A complete, offline-first mobile fitness tracking application built with Flutter, Dart, and Material Design 3.

## Core Features
1. **User Dashboard**: Real-time summary of steps, active calories, GPS distance, speed, and active minutes using a vibrant Material 3 layout.
2. **Automatic Step Tracking**: Device motion sensors (via the `pedometer` package) log movement.
3. **GPS Distance Tracking**: Location-based tracking (via the `geolocator` package) tracks active sessions, speed, and exact route mileage.
4. **Calculated Calorie & BMI Metrics**: Active walk calories are derived from `Distance (km) * Weight (kg) * 1.036`, and manual workouts use Metabolic Equivalent of Task (MET) calculations.
5. **Workout Logging CRUD**: Complete add, edit, view, and delete mechanics for manual exercise logs.
6. **Weekly Analytics**: High-fidelity line, bar, and pie charts (via `fl_chart`) plotting steps, calories, distance, and workouts.
7. **Target Goals Management**: Target setters for step milestones, weight targets, and cardio duration.
8. **Local Notifications**: Automated reminders for water intake, workouts, and milestone completions.
9. **Premium Dark/Light Styling**: Curated theme palettes using Outfit typography and responsive light/dark components.
10. **Emulator Test Suite**: Built-in mock step & GPS simulators on the Home and Analytics screens to allow interactive testing without physical hardware.

---

## Tech Stack
- **Framework**: Flutter
- **State Management**: Provider
- **Local Database**: SQLite (`sqflite` & `path_provider`)
- **Key Packages**:
  - `pedometer` (Motion sensors)
  - `geolocator` (GPS coordinates)
  - `fl_chart` (Data graphs)
  - `flutter_local_notifications` (Reminders)
  - `google_fonts` (Typography)
  - `shared_preferences` (Settings)

---

## Installation & Setup

### Prerequisites
1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install).
2. Configure Android Studio/Xcode and setup a physical device or emulator.

### Build and Run Steps

1. **Clone the repository** (or navigate to the project directory):
   ```bash
   cd "Fitness Tracker"
   ```

2. **Retrieve Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Check Code Quality**:
   ```bash
   flutter analyze
   ```

4. **Launch Application**:
   - Ensure an emulator is running or a physical device is connected.
   - Run:
     ```bash
     flutter run
     ```

---

## Folder Structure
```
lib/
├── main.dart                 # App Entry Point & Routing
├── database/
│   └── database_helper.dart  # SQLite Schema, Initial Seeding, & CRUD Queries
├── models/
│   ├── user_model.dart       # User Profile details & BMI equations
│   ├── workout_model.dart    # Manual workout log model
│   ├── goal_model.dart       # Steps/Minutes/Weight target model
│   └── stats_model.dart      # Daily progress stats model
├── providers/
│   ├── user_provider.dart    # State for profile configurations
│   ├── workout_provider.dart # CRUD state logic for workout history
│   ├── goal_provider.dart    # Target tracking state logic
│   └── stats_provider.dart   # Sensors, Geolocator listeners, and DB updates
├── screens/
│   ├── home_screen.dart      # Main Dashboard with step circle & grid metrics
│   ├── activity_screen.dart  # GPS live tracking page with active timer
│   ├── workout_screen.dart   # Manual exercise CRUD management
│   ├── analytics_screen.dart # Weekly reports with bar, line, & pie graphs
│   └── profile_screen.dart   # User details, BMI meter, target goals, & switches
├── widgets/
│   ├── progress_card.dart    # Circular animated step completion card
│   ├── stat_card.dart        # Individual grid indicators with custom bars
│   ├── workout_card.dart     # Detailed exercise rows with actions
│   └── chart_widget.dart     # Customizable fl_chart graphs wrapper
└── utils/
    ├── constants.dart        # Color schemes, Outfit themes, & exercise list
    ├── calorie_calculator.dart # Active calorie & MET estimation algorithms
    └── notification_helper.dart # Local notifications initialization & reminders
```
