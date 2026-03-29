#  Flodo — Task Management App

A visually polished, feature-rich Task Management application built with **Flutter & Dart**, designed for the **Mobile Specialist (Track B)** track. The app features a sleek dark UI, local persistence, recurring tasks, drag-and-drop reordering, and robust state management.

---

##  Setup Instructions

### Prerequisites

- **Flutter SDK** (≥ 3.2.0) — [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Dart SDK** (bundled with Flutter)
- A device/emulator (Android, iOS, Chrome, or Windows)

### Steps to Run

```bash
# 1. Clone the repository
git clone https://github.com/tausif2907/flodo-task-app.git
cd flodo-task

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

When prompted, select your preferred device:
- **Chrome/Edge** — fastest for quick testing
- **Android Emulator / Physical Device** — true mobile experience
- **Windows** — desktop application

### Verify Code Quality

```bash
# Run static analysis (should return: No issues found!)
flutter analyze

# Run tests (should return: All tests passed!)
flutter test
```

---

##  Track Selection

###  Track B: The Mobile Specialist

| Requirement | Implementation |
|---|---|
| **Frontend** | Flutter & Dart |
| **Backend** | None (local-only) |
| **Local Database** | `SharedPreferences` via a dedicated `StorageService` class |
| **Typography** | Google Fonts — `Outfit` (headings), `Inter` (body text) |
| **Color Scheme** | Curated dark palette with primary `#6C63FF`, surface `#21262D`, background `#161B22` |
| **Smooth Transitions** | Custom `SlideRoute` with slide-up + fade-in (350ms, ease-out-cubic) |
| **State Management** | `Provider` + `ChangeNotifier` pattern with full reactivity |
| **Icon Alignment** | Consistent iconography — calendar, lock, autorenew, search, filter |

---

##  Stretch Goals Implemented

All **three** optional stretch goals have been implemented:

### 1.  Debounced Autocomplete Search
- As the user types in the search bar, the task list **filters instantly** — but the underlying logic is **debounced by 300ms** using Dart's `Timer`, waiting until the user stops typing before triggering the filter.
- Matching text within task titles is **visually highlighted** using a custom `HighlightedText` widget with amber-colored bold spans.
- Search matches against both **title and description** fields.
- The search clear (X) button properly resets both the query and the text field.

### 2.  Recurring Tasks Logic
- A **"Recurrence"** dropdown (Daily / Weekly) is available on the task creation and edit screens.
- When a recurring task is marked as **"Done"**, the app automatically generates a duplicate task with:
  - Status reset to **"To-Do"**
  - Due Date pushed forward by **1 day** (Daily) or **7 days** (Weekly)
  - Same title, description, and recurrence setting
  - No inherited "Blocked By" dependency (starts fresh)
- The original task remains logged as completed in the database.

### 3.  Persistent Drag-and-Drop
- Users can **long-press and drag** tasks on the home screen to reorder their priority.
- The custom order is saved to the database via a `sortOrder` field and **persists across app restarts**.
- Drag-and-drop is **intelligently disabled** during search or filter operations to prevent order corruption.
- Drag proxy has an elevated shadow effect for premium visual feedback.

---

##  Architecture Overview

```
lib/
├── main.dart                  # App entry point & provider setup
├── models/
│   └── task.dart              # Task data model with JSON serialization
├── providers/
│   └── task_provider.dart     # Business logic, state management, CRUD
├── screens/
│   ├── home_screen.dart       # Main task list with search, filter, drag-and-drop
│   └── task_form_screen.dart  # Create/Edit form with draft persistence
├── services/
│   └── storage_service.dart   # SharedPreferences persistence layer
├── theme/
│   └── app_theme.dart         # Custom light/dark theme with design tokens
└── utils/
    └── text_highlight.dart    # Search term highlighting widget
```

---

##  Full Feature Checklist

### Core Features
- [x] Task CRUD (Create, Read, Update, Delete)
- [x] Task Data Model — Title, Description, Due Date, Status, Blocked By
- [x] Three statuses — To-Do, In Progress, Done
- [x] "Blocked By" dependency system with greyed-out/locked UI
- [x] Debounced search (300ms) matching both title and description
- [x] Search term highlighting in task titles
- [x] Status filter dropdown
- [x] Simulated 2-second network delay with full-screen loading overlay
- [x] Double-submission prevention during loading states
- [x] Draft persistence — form state survives exit and app restarts
- [x] Local database persistence via SharedPreferences
- [x] Delete confirmation dialog
- [x] Success/failure snackbar feedback on all operations

### Stretch Goals
- [x] Debounced Autocomplete Search (300ms) with highlighted matching text
- [x] Recurring Tasks (Daily/Weekly) with automatic cloning on completion
- [x] Persistent Drag-and-Drop reordering saved to database

### Technical Quality
- [x] **0 analyzer warnings** — `flutter analyze` returns "No issues found!"
- [x] **All tests pass** — `flutter test` returns "All tests passed!"
- [x] Modern Dart 3 syntax (`super.key`, `PopScope`, `.withValues()`)
- [x] Zero deprecated API usage
- [x] Clean separation of concerns (Model → Service → Provider → UI)

---

##  AI Usage Report

AI tools were used as a **pair-programming assistant** throughout the development of this project. Here is a transparent breakdown of how AI was utilized:

### Tools Used
- **Google Gemini (via Antigravity IDE)** — used as an agentic coding assistant for code generation, debugging, and refactoring.

### How AI Was Used

| Phase | AI Contribution | Human Contribution |
|---|---|---|
| **Project Setup** | Generated initial project structure, `pubspec.yaml`, and boilerplate code | Defined requirements, chose Track B, specified data model fields |
| **Core Features** | Generated CRUD logic, `TaskProvider`, `StorageService`, and screen layouts | Reviewed code, tested on device, directed feature priorities |
| **Theme & UI** | Generated custom dark theme with Google Fonts and design tokens | Guided aesthetic direction and visual polish standards |
| **Stretch Goals** | Implemented debounced search with highlighting, recurring task logic, and drag-and-drop reordering | Specified all three stretch goals to implement and the expected behavior |
| **Bug Fixes** | Identified and fixed 22 deprecation warnings, search clear bug, broken test | Identified that fixes were needed by reviewing analyzer output |

### AI Usage Philosophy
AI was treated as a **code-generation and refactoring accelerator**, not a replacement for architectural thinking. All major design decisions — including the choice of Track B, which stretch goals to pursue, the data model structure, and the UX flow — were made by the developer. AI assisted with translating those decisions into clean, idiomatic Dart/Flutter code and catching issues that would otherwise require manual review.

---

## Task App Preview
<img width="1919" height="1012" alt="image" src="https://github.com/user-attachments/assets/2b93094e-928c-40dc-a5db-1c0296191c47" />
&nbsp
<img width="1917" height="994" alt="image" src="https://github.com/user-attachments/assets/6a1dc464-392d-46b5-b1d0-9394278395dc" />
&nbsp
<img width="1916" height="1013" alt="image" src="https://github.com/user-attachments/assets/a62db428-3f36-42f6-86fb-a94726c22a47" />

---

##  License

This project was built as part of a coding assessment. All rights reserved.
