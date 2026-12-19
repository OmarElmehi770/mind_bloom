# MindBloom — Early Childhood Development & AI Companion App

**Mobile Application (Flutter) Course Project**

| Student Name | Section | Student Code | Grade |
| :--- | :---: | :---: | :---: |
| عمر خالد عبد المحسن محمود الميهى | | | |
| عمر بدوى عبد الفتاح رفاعى ابراهيم | | | |
| عمر احمد محمد ايوب | | | |
| عبد الرحمن وليد محمد حامد سنجر | | | |
| فطيمة مجدى عبد النبى نجدى ضاهر | | | |
| فاطمة رضا السيد عبد الحليم الغورى | | | |
| احمد فتحى محمد ابراهيم الحنفى | | | |
| احمد محمد رضا صالح احمد | | | |

<div style="page-break-after: always;"></div>

## 1. Project Idea & Goal

**MindBloom** is a Flutter mobile companion designed to help mothers monitor early childhood development for children aged **0 to 8 years**. In one calm, easy-to-use app, parents can manage multiple child profiles, follow age-calibrated developmental milestones, keep a daily observations diary, schedule personal reminders on a unified calendar, and ask **Bloom AI** for instant developmental guidance—backed by emergency safety alerts (`123` Ambulance and `122` Emergency Police).

The goal of this **`course-lite`** edition is to keep the application **lightweight, offline-first, cleanly structured, and straightforward to explain**:
- **Easy to understand & defend:** Every feature follows the same three-layer Feature-First Clean Architecture (`data/`, `domain/`, `presentation/`) with plain Dart classes and simple `Cubit` state management.
- **Reliable online and offline:** Live API requests via `Dio` are paired with persistent **Hive** JSON caching so core screens continue working smoothly even without an internet connection.
- **Focused scope:** Only the essential mother-facing companion flows are included, avoiding unnecessary boilerplate and heavy third-party SDKs.

---

## 2. Core Features & Functions

### Onboarding & Authentication
- **Screens:** `SplashScreen`, `WelcomeScreen`, `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`.
- **Capabilities:** Account registration, login, password reset request, automatic JWT session restoration on app launch, and offline fallback to the cached user profile in Hive when the device is disconnected.

### Home Dashboard (`HomeScreen`)
- Personalized greeting and active-child developmental summary.
- **Developmental Milestones Card:** Shows completion percentage and achieved counts aligned with the Milestones tab (automatically falling back to all loaded milestones for the child when the exact age-band subset is empty).
- **Quick-Access Hub:** Direct shortcuts to Milestones, Observations Diary, and Child Profile.
- **Today's Agenda Preview:** Displays up to two items scheduled for today with inline completion toggling.
- **Recent Observations Preview:** Shows the latest two diary entries or an inviting prompt to add the first entry.
- **Ask Bloom AI Card:** One-tap quick prompt card that navigates straight to the Bloom AI tab.

### Multi-Child Profiles & Switcher
- **Screens & Widgets:** `AddChildScreen`, `ChildProfileScreen`, `ChildSwitcherSheet`.
- **Capabilities:** Create, view, edit, and delete child profiles (name, date of birth with automatic age-band calculation, biological sex, and optional photo via `image_picker`), and switch the active child globally from the persistent top AppBar or the Profile Hub.

### Developmental Milestones Checklist (`MilestonesScreen`)
- Age-calibrated checklist grouped across four developmental domains: **Physical & Motor**, **Cognitive**, **Speech & Language**, and **Social-Emotional**.
- Domain filter chips, circular completion indicator, optimistic checkbox toggling, and Hive offline cache updates.

### Observations Diary (`ObservationsDiaryScreen`)
- Daily behavioral and sensory notes scoped per child.
- Full add, edit, and delete support with category filter chips across seven categories: **Behavioral**, **Sensory**, **Language**, **Motor**, **Sleep**, **Nutrition**, and **Social**.
- Persisted remotely via `Dio` and cached locally in Hive for offline reading and updates.

### Unified Calendar & Personal Reminders (`CalendarScreen`)
- Interactive **month/week** calendar powered by `table_calendar`.
- Per-child filter chips and full persistent Hive CRUD (`calendar_box`) for personal reminders.
- Supports completion toggling, snoozing AI monitoring tasks (`+1 Hour`, `+1 Day`, `+3 Days`), and displaying monitoring tasks synced automatically from Bloom AI replies.

### Bloom AI Assistant (`AiAssistantScreen` & `EmergencyScreen`)
- Live FastAPI `/chat` integration enriched with the active child's context (age in months, age band, sex, and saved milestones/observations summary).
- Persistent per-child conversation history stored in Hive (`ai_chat_box`), surviving app restarts.
- Automatic syncing of AI-suggested monitoring tasks and plans into the Unified Calendar.
- **Emergency Safety Intercept:** Client-side keyword detection (`EmergencyKeywordDetector`) plus backend emergency detection route urgent queries straight to `EmergencyScreen` with one-tap Egypt emergency hotlines (**`123`** Ambulance, **`122`** Emergency Police via `url_launcher`).
- **Offline Fallback:** Returns a safe offline message (while keeping local emergency detection active) when the network is unavailable.

### Profile & Family Hub (`ProfileScreen`)
- Displays the mother's account details and list of managed children with quick **Switch** and **Add Child** actions.
- Includes a dedicated **Egypt Emergency Hotlines** reference card (`123` / `122`) and a **Sign Out** dialog that clears cached session data in Hive and returns to `WelcomeScreen`.

---

## 3. Technologies & Architecture Used

### Verified Stack & Packages (`pubspec.yaml`)

| Category | Technology / Package | Version | Purpose |
| :--- | :--- | :--- | :--- |
| Framework & SDK | Flutter & Dart SDK | `^3.13.3` | Cross-platform mobile application framework |
| State Management | `flutter_bloc` / `bloc` | `^9.1.1` / `^9.2.1` | Simple `Cubit` state management across features |
| Local Database | `hive` / `hive_flutter` | `^2.2.3` / `^1.1.0` | Offline JSON caching & local calendar/chat persistence |
| Key-Value Storage | `shared_preferences` | `^2.5.6` | JWT token storage & AI conversation ID persistence |
| Networking | `dio` | `^5.11.1` | REST API client & FastAPI AI chat client |
| Navigation | `go_router` | `^18.1.4` | 4-tab `StatefulShellRoute` & top-level declarative routes |
| Dependency Injection | `get_it` | `^9.3.0` | Service locator wiring repositories, services & Cubits |
| Calendar UI | `table_calendar` | `^3.3.0` | Interactive month/week calendar widget |
| Media & Actions | `image_picker` / `url_launcher` | `^1.2.4` / `^6.3.2` | Optional child photo selection & emergency hotline dialing |
| Utilities & UI Polish | `intl`, `uuid`, `flutter_animate`, `cupertino_icons` | `^0.20.3`, `^4.6.0`, `^4.5.2`, `^1.0.8` | Date formatting, local IDs, subtle splash animations & icons |
| Typography | `Nunito` & `Inter` (local assets) | Weights `400–800` | Headings (`Nunito`) and clean readable body text (`Inter`) |
| Linting | `flutter_lints` | `^6.0.0` | Static analysis (`0` issues with `flutter analyze`) |

### Simplified Feature-First Clean Architecture
- Each core feature (`auth`, `children`, `calendar`, `ai_assistant`) is organized into three straightforward layers:
  - **`data/`:** Remote `Dio` datasources, local Hive/SharedPreferences datasources, JSON models, and repository implementations.
  - **`domain/`:** Plain Dart entities and repository abstract interfaces.
  - **`presentation/`:** Simple `Cubit` + explicit state subclasses and Flutter UI screens/widgets.
- Cubits call their **Repository directly** using plain Dart return types (`Future<AppUser>`, `Future<List<Child>>`, etc.) and straightforward `try / catch` error handling with `cleanErrorMessage(...)`.
- Consolidated shared infrastructure lives inside **`lib/core/`** (`app.dart`, `config/`, `di/`, `network/`, `router/`, `shell/`, `storage/`, `theme/`, `utils/`, `widgets/`).

### State Management — The 8 Cubits (`flutter_bloc`)
Every Cubit uses plain `abstract class` states with explicit `Initial / Loading / Success / Error` subclasses and duplicate-action guards. Stateful screens keep their currently loaded data inside the `Success` state so actions like toggling a milestone, switching a child, adding a reminder, or sending a message never flash empty.

| # | Cubit | Feature | State Subclasses |
| :-: | :--- | :--- | :--- |
| 1 | `AuthCubit` | `auth` | `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthUnauthenticated`, `AuthError` |
| 2 | `AuthFormCubit` | `auth` | `AuthFormInitial`, `AuthFormLoading`, `AuthFormSuccess`, `AuthFormError` |
| 3 | `ChildrenCubit` | `children` | `ChildrenInitial`, `ChildrenLoading`, `ChildrenSuccess`, `ChildrenError` |
| 4 | `AddChildCubit` | `children` | `AddChildInitial`, `AddChildLoading`, `AddChildSuccess`, `AddChildError` |
| 5 | `MilestonesCubit` | `children` | `MilestonesInitial`, `MilestonesLoading`, `MilestonesSuccess`, `MilestonesError` |
| 6 | `ObservationsCubit` | `children` | `ObservationsInitial`, `ObservationsLoading`, `ObservationsSuccess`, `ObservationsError` |
| 7 | `CalendarCubit` | `calendar` | `CalendarInitial`, `CalendarLoading`, `CalendarSuccess`, `CalendarError` |
| 8 | `AiAssistantCubit` | `ai_assistant` | `AiAssistantInitial`, `AiAssistantLoading`, `AiAssistantSuccess`, `AiAssistantError` |

### Local Database & Offline Caching (`Hive`)
`LocalStorageService` (`lib/core/storage/local_storage_service.dart`) initializes six plain `Box<String>` JSON boxes in `main.dart` using `Hive.initFlutter()` (no code generation or adapters required):

| Hive Box | Stored Data | Caching Strategy |
| :--- | :--- | :--- |
| `auth_box` | Current `AppUser` JSON | Saved on login/register/profile fetch; restored offline on session check |
| `children_box` | Children list JSON per `parentId` | Network-first with Hive offline fallback for read, add, edit, and delete |
| `milestones_box` | Milestones JSON per `childId` | Network-first with offline read and optimistic local toggle fallback |
| `observations_box` | Observations JSON per `childId` | Network-first with offline read, add, edit, and delete fallback |
| `calendar_box` | Unified calendar events JSON | Fully persistent local CRUD for reminders and synced AI monitoring tasks |
| `ai_chat_box` | Chat history JSON per `childId` | Persistent message history surviving restarts; offline fallback reply |

### API Integration & Networking (`Dio`)
- **`DioClient` + `AuthInterceptor`:** Handles authenticated calls to the Mother REST API configured via `AppConfig.apiBaseUrl` (overridable with `--dart-define=API_BASE_URL=...`), attaching the stored Bearer JWT token automatically and handling `401` expiry cleanly.
- **`AiDioClient`:** Handles live requests to the Bloom AI FastAPI `/chat` service configured via `AppConfig.aiBaseUrl` (overridable with `--dart-define=AI_BASE_URL=...`).
- No private credentials, tokens, or API keys are hardcoded in the mobile client or documentation.

### Navigation Shell & Design System
- **`go_router` (`AppRouter`):** Hosts top-level onboarding/auth/child/profile/emergency routes and a **4-tab `StatefulShellRoute`** (`Home`, `Milestones`, `Calendar`, `Bloom AI`) inside `MainShell`.
- **Calm Bloom Palette:** Bloom Teal (`#3E9C9A`), Warm Peach (`#F2A285`), Lavender AI accent (`#9B8FE0`), and soft Cream background (`#FFF9F3`) with reusable components (`MbButton`, `MbCard`, `MbTextField`, `MbAvatar`, `MbChoiceChip`, `MbBadges`, `AiDisclaimerBanner`).

### Project Folder Structure (`lib/`)

```text
lib/
├── main.dart
├── core/
│   ├── app.dart                  # MultiBlocProvider & MaterialApp.router
│   ├── config/                   # AppConfig (API & AI base URLs)
│   ├── di/                       # get_it service locator (injection.dart)
│   ├── network/                  # DioClient, AiDioClient, AuthInterceptor
│   ├── router/                   # AppRouter & AppRoutes (go_router)
│   ├── shell/                    # MainShell (AppBar child switcher & 4-tab bar)
│   ├── storage/                  # LocalStorageService (6 Hive JSON boxes)
│   ├── theme/                    # Calm Bloom colors, typography & dimensions
│   ├── utils/                    # AgeCalculator, validators & error helpers
│   └── widgets/                  # Shared MindBloom UI components
└── features/
    ├── ai_assistant/             # data / domain / presentation (cubit, pages)
    ├── auth/                     # data / domain / presentation (cubit, pages)
    ├── calendar/                 # data / domain / presentation (cubit, pages)
    ├── children/                 # data / domain / presentation (cubit, pages, widgets)
    ├── home/                     # presentation (HomeScreen)
    ├── onboarding/               # presentation (SplashScreen, WelcomeScreen)
    └── profile/                  # presentation (ProfileScreen)
```

---

## 4. Team Member Roles & Responsibilities

| # | Student Name | Assigned Role & Responsibilities |
| :-: | :--- | :--- |
| 1 | عمر خالد عبد المحسن محمود الميهى | **Project Lead & Architecture Setup:** Consolidated `lib/core/` (`app.dart`, `di/injection.dart`, `router/`, `shell/main_shell.dart`), integration across modules, and code review. |
| 2 | عمر بدوى عبد الفتاح رفاعى ابراهيم | **Onboarding & Authentication:** `auth` feature (`AuthCubit`, `AuthFormCubit`, `SplashScreen`, `WelcomeScreen`, `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`), Dio Auth API & JWT session handling. |
| 3 | عمر احمد محمد ايوب | **Local Database & Offline Caching:** `LocalStorageService` (`lib/core/storage/`), Hive 6 JSON boxes setup, and network-first with offline fallback caching logic across repositories. |
| 4 | عبد الرحمن وليد محمد حامد سنجر | **Children Profiles & Switcher:** `ChildrenCubit`, `AddChildCubit`, `child_profile_screen`, `add_child_screen`, and `child_switcher_sheet`. |
| 5 | فطيمة مجدى عبد النبى نجدى ضاهر | **Milestones & Observations Diary:** `MilestonesCubit`, `ObservationsCubit`, `milestones_screen`, and `observations_diary_screen`. |
| 6 | فاطمة رضا السيد عبد الحليم الغورى | **Home Dashboard, Profile Hub & Shared UI:** `home_screen`, `profile_screen`, `lib/core/theme/`, and shared `lib/core/widgets/`. |
| 7 | احمد فتحى محمد ابراهيم الحنفى | **Unified Calendar & Personal Reminders:** `CalendarCubit`, `calendar_local_data_source`, and `calendar_screen` powered by `table_calendar` and Hive persistence. |
| 8 | احمد محمد رضا صالح احمد | **Bloom AI Assistant & Emergency Intercept:** `AiAssistantCubit`, FastAPI `/chat` integration, `ai_assistant_screen`, `emergency_screen` (`123`/`122`), and AI-to-Calendar monitoring sync. |

> **Team Defense Note:** While each member led and implemented their assigned module above, every team member reviewed and studied the complete end-to-end project architecture, data flow, and offline/online behavior for the group defense.
