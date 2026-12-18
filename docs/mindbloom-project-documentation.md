# MindBloom (Mommies Group) — Comprehensive Project Documentation

## 1. Project Overview

**MindBloom (Mommies Group)** is a mobile application and integrated ecosystem designed to support mothers and parents in tracking their children's early childhood development. The platform combines daily developmental tracking, AI-powered guidance (AI Triage), interactive games and activities, in-app telehealth video consultations, a supportive community, and a dedicated children's marketplace.

### Core Value Proposition

* Provide a **single unified space** for parents to monitor their child's growth instead of relying on fragmented apps and sources.
* Connect **daily observations and assessments** to an **AI engine (Bloom AI)** that guides parents toward the right next step (home activities or booking a specialist).
* Simplify access to verified specialists with **built-in in-app video consultations**, while strictly protecting child data privacy through an explicit Consent system.

---

## 2. User Roles & Identity

The system uses **Disjoint Inheritance** from the base `USER` entity to divide users into 4 primary roles:

1. **Parent (`PARENT`):** The primary app user; manages child profiles, logs daily observations, chats with the AI assistant, books sessions, participates in the community, and shops on the marketplace. Parents can also be assigned badges (`TAG`).
2. **Specialist (`SPECIALIST`):** Verified pediatricians, speech therapists, or child development specialists; maintains a professional profile (specialties, languages, years of experience, consultation fee), defines availability slots, conducts video consultations, writes clinical notes, and assigns activities.
3. **Partner (`PARTNER`):** Merchants and vendors who list and manage child products and educational tools in the marketplace, and track their earnings and payouts (`PAYOUT`).
4. **Admin (`ADMIN`):** Operates under a Role-Based Access Control system (`ROLE` & `PERMISSION`) to review specialist/partner verification requests (`VERIFICATION_REQUEST`), approve marketplace products, publish educational/medical content, moderate community content (`MODERATION_CASE`), and audit system activity (`AUDIT_LOG`).

---

## 3. Core Modules & Features

### 1. Child Profiles & Developmental Tracking

* **`CHILD`:** Stores core child details with an automatically calculated age (`/age` as a Derived Attribute).
* **`MILESTONE` & `CHILD_MILESTONE`:** Tracks age-appropriate developmental milestones across domains, recording achievement status and date.
* **`BEHAVIOR_OBSERVATION`:** Logs daily behavioral notes and categorizes them for ongoing tracking.
* **`CONTENT_ITEM`:** Educational articles and parenting resources published by admins, categorized by age range and topics.

### 2. Assessments, Games & Activities

* **`ASSESSMENT` & `ASSESSMENT_RESULT`:** Developmental screening questionnaires that calculate scores and assign a risk level (`risk_level`).
* **`GAME` & `GAME_SESSION`:** Interactive educational games targeting specific developmental skills; can be automatically scheduled based on AI Triage results.
* **`ACTIVITY` & `ACTIVITY_ASSIGNMENT`:** Structured home activities with instructions and media, assigned either by a specialist or triggered automatically by AI Triage.

### 3. Bloom AI Assistant & Triage

* **`CHAT_CONVERSATION`:** Bilingual (Arabic & English) AI chat sessions contextualized with the child's profile and history.
* **`TRIAGE_RESULT`:** Analyzes parent concerns to output a `risk_level`, concern category, summary, and actionable recommendation (routing to home activities/games or recommending a specialist).
* **`MEDICAL_DOCUMENT`:** Verified medical reference documents uploaded by admins to power the AI knowledge base.

### 4. Booking, Consent & Telehealth

* **`AVAILABILITY_SLOT`:** Time slots defined by specialists with a temporary locking mechanism (`locked_until`) to prevent double-booking.
* **`APPOINTMENT`:** Manages the booking lifecycle and links directly to an embedded video room (`jitsi_room`) powered by **Jitsi Meet**.
* **`CONSENT`:** Explicit consent management allowing parents to grant or revoke a specialist's access to a child's profile during an appointment.
* **`CLINICAL_NOTE` & `SPECIALIST_REVIEW`:** Enables specialists to document clinical notes and recommendations post-session, and allows parents to rate and review the specialist.

### 5. Unified Calendar & Notifications

* **`CALENDAR_EVENT`:** Aggregates all appointments (`APPOINTMENT`), activity assignments (`ACTIVITY_ASSIGNMENT`), and scheduled game sessions (`GAME_SESSION`) into a single timeline with snooze support (`snoozed_until`).
* **`NOTIFICATION`:** Delivers scheduled reminders and alerts to users across channels.

### 6. Community & Moderation

* **`COMMUNITY_POST`, `POST_COMMENT`, `HASHTAG`, `POST_REACTION`:** A supportive parenting community featuring anonymous posting (`is_anonymous`), comments, hashtags, and reactions.
* **`MODERATION_CASE`:** Hybrid AI and Admin moderation workflow for reviewing flagged posts, comments, and product reviews.

### 7. Marketplace & Payments

* **`PRODUCT` & `PRODUCT_APPROVAL`:** Partner product listings that undergo admin review and approval before going live.
* **`MARKETPLACE_ORDER`, `ORDER_ITEM`, `PRODUCT_REVIEW`:** Shopping cart, derived total calculation (`/total_amount`), order tracking, and verified product reviews.
* **`PAYMENT`, `PAYOUT`, `REFUND`:** Unified financial engine handling both specialist bookings and marketplace orders, calculating platform commissions, settling net payouts, and processing refunds.

---

## 4. User Flow & Feature Hubs

To prevent tangled point-to-point dependencies between modules, the system is organized around **3 central hubs**:

1. **Bloom AI Triage (Smart Router):** Reads child context and routes parents to either Learning/Activities or Specialist Booking.
2. **Calendar & Notifications (Event Hub):** Receives scheduled items from bookings, activities, and games, and dispatches user notifications.
3. **Payments & Moderation (Shared Services):** Serves both Booking and Marketplace (for payments), and Community and Marketplace (for moderation).

```mermaid
flowchart TD
    Start([App Entry<br/>Login / Register]) --> ChildSetup[Create & Update Child Profile<br/>Child Profile & Milestones]
    ChildSetup --> Home{Home Dashboard}

    Home --> AI[AI Assistant<br/>Bloom AI Chat]
    AI --> Triage{Triage Result}
    Triage -->|Mild / Follow-up| Learn
    Triage -->|Needs Specialist| Specialists

    Home --> Learn[Learning & Tracking<br/>Assessments / Games / Activities]
    Learn --> Obs[Log Observations & Progress]
    Obs --> Cal

    Home --> Specialists[Specialists<br/>Browse Specialists & Slots]
    Specialists --> Pay1[Checkout & Booking Confirmation<br/>Payment]
    Pay1 --> Consent[Child Profile Sharing Approval<br/>Consent]
    Consent --> Jitsi[In-App Video Consultation<br/>Jitsi Video Call]
    Jitsi --> PostSession[Clinical Notes, New Activities & Review]
    PostSession --> Learn

    Home --> Comm[Community<br/>Posts, Comments & Reactions]
    Comm -.-> Mod[Content Review<br/>AI & Admin Moderation]

    Home --> Market[Marketplace<br/>Browse Products]
    Market --> Pay2[Checkout & Order<br/>Order & Payment]
    Pay2 --> Review[Rate Product<br/>Product Review]

    Pay1 --> Cal[(Unified Calendar & Notifications)]
    Cal -.->|Reminders for Sessions & Activities| Home
```

---

## 5. Tech Stack & Architecture

### Mobile Application (Android)

* **Framework:** Flutter
* **Android SDK Config:** `compileSdk 35` | `minSdk 26`
* **Video Consultations (Telehealth):** `jitsi_meet_flutter_sdk` (`v13.3.4`) embedded directly inside the app.
* **Core Packages:** `url_launcher`, `flutter_launcher_icons` (using `assets/icons/app_logo.jpg`).
* **Release Optimization:** Custom **ProGuard / R8** rules in `android/app/proguard-rules.pro` to keep `org.jitsi.meet.sdk.**` and `org.webrtc.**` classes intact during minification.

### Landing Page & App Distribution

* **Landing Page:** Built with **Flutter Web** (mobile-first and desktop responsive) and hosted on **GitHub Pages** for fast, reliable access without VPN:
  * **Live URL:** `https://omarelmehi770.github.io/mommies-group-releases/`
* **APK Distribution:** Published via **GitHub Releases** using a permanent latest-release download link (ideal for QR codes):
  * **Direct Download URL:** `https://github.com/OmarElmehi770/mommies-group-releases/releases/latest/download/Mommeis.Group.apk`

---

## 6. Database Design & UML Modeling

* **Conceptual ERD:** Modeled in **Chen Notation**, organized into 6 domains (Identity & Access, Child & Learning, Booking & Clinical, AI Triage & Calendar, Community & Moderation, Marketplace & Payments).
* **UML Class Diagram:** 100% aligned with the ERD and split across **3 A4 Landscape pages** for clean academic documentation, featuring:
  * **Disjoint Inheritance** from `USER`.
  * **Association Classes** for `M:N` relationships with attributes (`CHILD_MILESTONE`, `POST_REACTION`, `PRODUCT_APPROVAL`).
  * **Derived Attributes** (`/age`, `/total_amount`) and **Multi-valued Attributes** (`List<String>` / `List<Object>`).

---

## 7. Build & Deployment Guide

### 1. Generate App Launcher Icons

```powershell
flutter pub get
dart run flutter_launcher_icons
```

### 2. Build Android Release APK

* Build a universal (fat) APK for all architectures:

```powershell
flutter build apk --release
```

* Build ABI-split APKs (recommended to cut the Jitsi SDK APK size roughly in half):

```powershell
flutter build apk --release --split-per-abi
```

*(Rename `app-arm64-v8a-release.apk` to `Mommeis.Group.apk` and upload it to GitHub Releases marked as `Latest`.)*

### 3. Build & Deploy Landing Page (Flutter Web on GitHub Pages)

```powershell
flutter build web --release --base-href "/mommies-group-releases/"
```

*(Upload the contents of `build/web` to the `main` branch of `mommies-group-releases` to update the live site on the same URL.)*