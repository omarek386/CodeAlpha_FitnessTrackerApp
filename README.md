<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:21384A,50:396685,100:79ADAD&height=210&section=header&text=Aura%20Fitness%20Tracker&fontSize=44&fontColor=ffffff&fontAlignY=38&desc=Offline-First%20Flutter%20%26%20SQLite%20Fitness%20Tracking%20Dashboard&descAlignY=58&descSize=16&animation=fadeIn" width="100%" alt="Aura Fitness Tracker Banner" />

<p>
  <img src="https://img.shields.io/badge/Flutter-Material_3-396685?style=for-the-badge&logo=flutter&logoColor=79ADAD&labelColor=21384A" alt="Flutter Material 3" />
  <img src="https://img.shields.io/badge/Dart-%5E3.10.4-396685?style=for-the-badge&logo=dart&logoColor=79ADAD&labelColor=21384A" alt="Dart ^3.10.4" />
  <img src="https://img.shields.io/badge/State-Provider_%5E6.0.5-396685?style=for-the-badge&labelColor=21384A" alt="Provider ^6.0.5" />
  <img src="https://img.shields.io/badge/Storage-SQLite_(sqflite)-396685?style=for-the-badge&logo=sqlite&logoColor=79ADAD&labelColor=21384A" alt="SQLite sqflite" />
  <img src="https://img.shields.io/badge/Charts-fl__chart_%5E0.63.0-396685?style=for-the-badge&labelColor=21384A" alt="fl_chart ^0.63.0" />
  <img src="https://img.shields.io/badge/Version-1.0.0%2B1-79ADAD?style=for-the-badge&labelColor=21384A" alt="Version 1.0.0+1" />
</p>

<p>
  <a href="#overview">Overview</a> •
  <a href="#features">Features</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#project-structure">Project Structure</a>
</p>

</div>

---

## Overview

**Aura Fitness Tracker** (`code_alpha_fitness_tracker_app`) is an offline-first Flutter fitness tracking application built for the **CodeAlpha App Development Internship** (see [CodeAlpha_FitnessTrackerApp_SRS.pdf](CodeAlpha_FitnessTrackerApp_SRS.pdf)).

The app provides a dark-mode Material 3 dashboard for logging daily **steps**, **workouts**, and **calories**, persisting all activity records locally in SQLite (`fitness_tracker.db`), and visualizing daily goal progress alongside 7-day rolling trends without requiring cloud services or network connectivity.

> [!NOTE]
> All activity records are persisted locally on-device using SQLite via `sqflite`. Custom daily targets modified in the settings dialog are held in application state for the active session.

---

## Features

Every capability listed below reflects the current implementation under [`lib/`](lib/).

### Tracked Activity Metrics

| Metric | Identifier | Unit | Input Validation | Default Daily Goal |
| :--- | :--- | :--- | :--- | :--- |
| **Steps** | `steps` | `steps` | Positive whole number (no decimals); notes optional (defaults to `"Daily Foot Traffic"`) | `10,000 steps` |
| **Workout** | `workout` | `mins` | Positive number (decimals supported); activity description required | `30 mins` |
| **Calories** | `calories` | `kcal` | Positive number (decimals supported); meal/item description required | `2,000 kcal` |

### Core Capabilities

- **Daily Progress Gauges** ([`lib/widgets/progress_card.dart`](lib/widgets/progress_card.dart))
  - Three side-by-side `ProgressCard` tiles displaying circular completion rings (`0%–100%`), current daily totals, and target thresholds for Steps, Workout, and Calories.
  - Tapping any card opens the logging modal pre-selected to that metric type.

- **Validated Activity Logging Modal** ([`lib/widgets/log_modal.dart`](lib/widgets/log_modal.dart))
  - Accessible from the Floating Action Button (`+`) or directly from any progress card.
  - Segmented metric switcher for `STEPS`, `WORKOUT`, and `CALORIES` with form validation preventing empty, non-numeric, zero/negative, or fractional step inputs.
  - Displays a floating `SnackBar` confirmation after saving an entry timestamped with `DateTime.now()`.

- **Interactive 7-Day Weekly Analysis Chart** ([`lib/screens/dashboard_screen.dart`](lib/screens/dashboard_screen.dart))
  - Built with `fl_chart` (`BarChart`), rendering a rolling 7-day window ending on the currently selected date (days without logs are zero-filled via `FitnessProvider.last7DaysData`).
  - Header switcher pills toggle the chart across Steps, Workout, and Calories.
  - Includes touch tooltips (`BarTouchTooltipData`), a dashed horizontal goal line (`Goal: <target>`), and stronger bar emphasis on days meeting or exceeding the daily target.

- **Historical Date Navigation & Activity Feed** ([`lib/screens/dashboard_screen.dart`](lib/screens/dashboard_screen.dart))
  - Previous/next day controls step through past dates and recalculate daily logs, gauges, and 7-day rolling charts (forward navigation is disabled on Today).
  - Reverse-chronological log feed (`timestamp DESC`) showing entry count, description, formatted time (`h:mm a`), and value/unit, with an empty-state placeholder (`"A blank slate!"`) when no logs exist.
  - **Swipe-to-delete** (`Dismissible`, end-to-start) removes entries from SQLite and refreshes aggregates immediately.
  - **Pull-to-refresh** (`RefreshIndicator`) reloads data from the local database.

- **Session Target Customization** ([`lib/screens/dashboard_screen.dart`](lib/screens/dashboard_screen.dart))
  - App bar settings icon opens the **Modify Daily Targets** dialog with positive-integer validation to update Steps, Workout, and Calorie goals on the fly.

- **Dark-Mode Material 3 Interface** ([`lib/main.dart`](lib/main.dart))
  - Configured with `ThemeMode.dark` and `useMaterial3: true`, pairing deep dark surfaces (`#12121A` scaffold, `#1E1E2C` cards) with high-contrast metric accents (`#00E676` Steps, `#FF9100` Workout, `#FF2D55` Calories, `#00E5FF` primary highlights).

---

## Tech Stack

| Category | Technology | Version / Constraint | Purpose in Repository |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter (Material 3) | SDK (`pubspec.yaml`) | Cross-platform UI and widget runtime |
| **Language** | Dart | `^3.10.4` | Application logic, models, and tests |
| **State Management** | `provider` | `^6.0.5` | Reactive state via `ChangeNotifierProvider` and `FitnessProvider` |
| **Local Storage** | `sqflite` + `path` | `^2.3.0` / `^1.8.3` | On-device SQLite database (`fitness_tracker.db`) and path resolution |
| **Charts** | `fl_chart` | `^0.63.0` | Interactive 7-day `BarChart` with tooltips and dashed goal lines |
| **Formatting** | `intl` | `^0.18.1` | Calendar date labels, weekday abbreviations, and `h:mm a` timestamps |
| **Icons** | Material Icons & `cupertino_icons` | `^1.0.8` | Activity icons, navigation controls, and dialog actions |
| **Linting & Tests** | `flutter_lints` & `flutter_test` | `^6.0.0` / SDK | Static analysis ([`analysis_options.yaml`](analysis_options.yaml)) and widget smoke test |

---

## Architecture

The codebase follows a clean four-layer client-side architecture separating UI rendering, reactive state management, SQLite persistence, and domain serialization:

```mermaid
%%{init: {'theme': 'dark', 'themeVariables': {'primaryColor': '#21384A', 'primaryTextColor': '#FFFFFF', 'primaryBorderColor': '#79ADAD', 'lineColor': '#79ADAD', 'secondaryColor': '#396685', 'tertiaryColor': '#162633'}}}%%
flowchart TB
    subgraph UI["Presentation Layer (lib/screens & lib/widgets)"]
        DS["DashboardScreen<br/>Date Selector • BarChart • Log Feed • Goals Dialog"]
        PC["ProgressCard<br/>Circular Gauges & Quick-Log Tap"]
        LM["LogModal<br/>Validated Bottom Sheet Form"]
    end

    subgraph STATE["State Management Layer (lib/providers)"]
        FP["FitnessProvider (ChangeNotifier)<br/>Daily & 7-Day State • DailySummary • Session Goals"]
    end

    subgraph DATA["Data Persistence Layer (lib/database)"]
        DB["DatabaseHelper (Singleton)<br/>sqflite • fitness_tracker.db • SQL Aggregations"]
    end

    subgraph MODEL["Domain Model Layer (lib/models)"]
        FL["FitnessLog<br/>toMap() • fromMap() • copyWith()"]
    end

    DS --> PC
    DS --> LM
    DS <-->|"Provider.of / notifyListeners"| FP
    LM -->|"addLog"| FP
    FP -->|"CRUD & GROUP BY Queries"| DB
    FP -.->|"Serializes / Maps"| FL
    DB -.->|"Reads / Writes"| FL

    classDef navy fill:#21384A,stroke:#79ADAD,stroke-width:1.5px,color:#FFFFFF;
    classDef blue fill:#396685,stroke:#79ADAD,stroke-width:1.5px,color:#FFFFFF;
    classDef teal fill:#2B5066,stroke:#79ADAD,stroke-width:2px,color:#FFFFFF;

    class DS,PC,LM navy;
    class FP blue;
    class DB,FL teal;
```

### Layer Responsibilities

1. **Entrypoint & Theme (`lib/main.dart`)**: Initializes Flutter engine bindings (`WidgetsFlutterBinding.ensureInitialized()`), registers `ChangeNotifierProvider<FitnessProvider>`, and configures the dark Material 3 theme.
2. **Presentation (`lib/screens/`, `lib/widgets/`)**: Stateless and stateful UI components consume `FitnessProvider` for metrics, charts, and logs, delegating mutations (`addLog`, `deleteLog`, `changeDate`, `updateGoals`, `loadData`) back to the provider.
3. **State Management (`lib/providers/fitness_provider.dart`)**: Loads logs and SQL aggregations on initialization and date changes, exposes progress ratios (`stepsProgress`, `workoutProgress`, `caloriesProgress`), and constructs a contiguous 7-day `List<DailySummary>` for charting.
4. **Persistence & Model (`lib/database/db_helper.dart`, `lib/models/fitness_log.dart`)**: Singleton `DatabaseHelper` executes parameterized SQL queries against `fitness_tracker.db` and converts rows via `FitnessLog.fromMap` / `toMap`.

<details>
<summary><strong>SQLite Schema & Database Queries (<code>fitness_tracker.db</code>, version 1)</strong></summary>

#### `logs` Table Schema

| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Unique row identifier |
| `type` | `TEXT` | `NOT NULL` | Metric type: `'steps'`, `'workout'`, or `'calories'` |
| `value` | `REAL` | `NOT NULL` | Numeric quantity (steps count, minutes, or kcal) |
| `details` | `TEXT` | `NOT NULL` | Activity notes, workout name, or meal description |
| `timestamp` | `TEXT` | `NOT NULL` | ISO-8601 timestamp (`DateTime.toIso8601String()`) |

#### Implemented `DatabaseHelper` Operations

- `insertLog(FitnessLog log)` — Inserts a row and returns `log.copyWith(id: id)`.
- `getLogsForDate(DateTime date)` — Queries logs matching `date(timestamp) = date(?)`, ordered `timestamp DESC`.
- `getDailyAggregation(DateTime date)` — Computes `SUM(value)` grouped by `type` for a single calendar date.
- `getWeeklyAggregation(DateTime date)` — Computes `SUM(value)` grouped by `date(timestamp)` and `type` across a 7-day window (`date - 6 days` onward).
- `deleteLog(int id)` — Deletes a single record by `id`.
- `clearAllLogs()` — Deletes all rows from `logs`.

</details>

---

## Getting Started

### Prerequisites

- **Flutter SDK** bundling **Dart SDK `^3.10.4`** (see [`pubspec.yaml`](pubspec.yaml))
- **Android Studio / Xcode** and a connected device or emulator/simulator
- For Android builds: **JDK 17** (`android/app/build.gradle.kts` targets Java/Kotlin 17)

> [!TIP]
> Although Flutter platform directories are present for Android, iOS, macOS, Linux, Windows, and Web, [`DatabaseHelper`](lib/database/db_helper.dart) uses `sqflite` directly without desktop FFI or web database factories configured. Run the app on **Android**, **iOS**, or **macOS** for native SQLite support out of the box.

### Installation & Running

1. **Clone the repository**

   ```bash
   git clone https://github.com/omarek386/CodeAlpha_FitnessTrackerApp.git
   cd CodeAlpha_FitnessTrackerApp
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the application**

   ```bash
   flutter run
   ```

### Static Analysis & Tests

Run the Dart/Flutter static analyzer (`flutter_lints` configured in [`analysis_options.yaml`](analysis_options.yaml)) and the widget smoke test in [`test/widget_test.dart`](test/widget_test.dart):

```bash
flutter analyze
flutter test
```

---

## Project Structure

```text
CodeAlpha_FitnessTrackerApp/
├── CodeAlpha_FitnessTrackerApp_SRS.pdf  # Software Requirements Specification (FR/NFR)
├── analysis_options.yaml                # flutter_lints static analysis configuration
├── pubspec.yaml                         # Package metadata, SDK constraint, dependencies
├── pubspec.lock                         # Locked dependency graph
├── lib/
│   ├── main.dart                        # App entry point, ChangeNotifierProvider, dark theme
│   ├── database/
│   │   └── db_helper.dart               # SQLite singleton (fitness_tracker.db, CRUD & aggregations)
│   ├── models/
│   │   └── fitness_log.dart             # FitnessLog data model and Map serialization
│   ├── providers/
│   │   └── fitness_provider.dart        # FitnessProvider (ChangeNotifier) & DailySummary model
│   ├── screens/
│   │   └── dashboard_screen.dart        # Main dashboard, date selector, BarChart, log list, goals dialog
│   └── widgets/
│       ├── log_modal.dart               # Validated bottom-sheet activity entry form
│       └── progress_card.dart           # Circular goal progress gauge card
├── test/
│   └── widget_test.dart                 # Widget smoke test verifying AURA FITNESS header
├── android/                             # Android platform runner (Gradle Kotlin DSL, JVM 17)
├── ios/                                 # iOS platform runner
├── macos/                               # macOS platform runner
├── linux/                               # Linux platform runner
├── windows/                             # Windows platform runner
└── web/                                 # Web platform scaffold
```

---

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:79ADAD,50:396685,100:21384A&height=110&section=footer" width="100%" alt="Aura Fitness Tracker Footer" />

</div>
