# Upskil AI — Flutter Sprint 1-2 Design Spec
**Date:** 2026-03-13
**Author:** Engr. Mejba Ahmed
**Status:** Approved
**Scope:** Phase 1, Sprint 1-2 (Weeks 1-4) — Project Foundation + Auth + Onboarding

---

## 1. Overview

Replace the Java scaffold in the `upskil-ai` repository with a Flutter (iOS + Android) application following Clean Architecture principles. This sprint delivers:

- Flutter project scaffolding with Clean Architecture folder structure
- PRD design system (colors, typography, spacing)
- Firebase Auth integration (Email, Google, Apple, GitHub OAuth + Biometric setup)
- Full onboarding flow (Splash → Welcome Carousel → Login/Signup → Skill Assessment Wizard)
- GoRouter navigation with auth-state-based redirects
- Fresh Firebase project connected to the app

---

## 2. Architecture

### 2.1 Approach
**Clean Architecture from day 1** — Domain, Data, and Presentation layers strictly separated. This matches the PRD specification and avoids painful refactoring in later sprints.

### 2.2 Project Structure

```
upskil-ai/
├── lib/
│   ├── core/
│   │   ├── theme/          # Colors, typography, spacing tokens
│   │   ├── constants/      # App-wide constants, route names
│   │   ├── errors/         # Failure classes, exception types
│   │   └── network/        # Dio config, interceptors (placeholder for later)
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/       # FirebaseAuthDataSource, UserModel, AuthRepositoryImpl
│   │   │   ├── domain/     # UserEntity, AuthRepository interface, use cases
│   │   │   └── presentation/ # Screens, Riverpod providers
│   │   └── onboarding/
│   │       ├── domain/     # OnboardingState entity
│   │       └── presentation/ # Splash, Carousel, Wizard screens
│   ├── shared/
│   │   └── widgets/        # Reusable buttons, cards, loading indicators
│   └── main.dart           # Firebase init, ProviderScope, GoRouter
├── pubspec.yaml
├── firebase.json
└── src/                    # Legacy Java files (preserved, not deleted)
```

### 2.3 Key Packages

| Package | Version | Purpose |
|---|---|---|
| `flutter_riverpod` | ^2.6+ | State management |
| `riverpod_annotation` | ^2.6+ | Code generation for providers |
| `go_router` | ^14.0+ | Declarative navigation + deep links |
| `firebase_core` | latest | Firebase initialization |
| `firebase_auth` | latest | Authentication |
| `google_sign_in` | latest | Google OAuth |
| `sign_in_with_apple` | latest | Apple OAuth (iOS required) |
| `cloud_firestore` | latest | User profile storage |
| `freezed` | latest | Immutable data classes |
| `freezed_annotation` | latest | Code generation |
| `drift` | ^2.20+ | Local SQLite (placeholder, active Sprint 3-4) |
| `dio` | ^5.7+ | HTTP client (placeholder, active Sprint 3-4) |
| `lottie` | latest | Splash screen animation |
| `build_runner` | latest | Code generation runner |

---

## 3. Auth System

### 3.1 Auth Flows

```
Unauthenticated  → Splash → Welcome Carousel → Login/Signup
Authenticated, no profile → Skill Assessment Wizard
Authenticated, profile complete → Home (placeholder screen)
```

### 3.2 Domain Layer

**Entity:**
```dart
UserEntity {
  String uid
  String email
  String? displayName
  String? photoUrl
  bool isOnboardingComplete
}
```

**Repository Interface:** `AuthRepository`

**Use Cases:**
- `SignInWithEmailUseCase`
- `SignUpWithEmailUseCase`
- `SignInWithGoogleUseCase`
- `SignInWithAppleUseCase`
- `SignInWithGitHubUseCase`
- `SignOutUseCase`
- `GetCurrentUserUseCase`

### 3.3 Data Layer

- `FirebaseAuthDataSource` — wraps `firebase_auth` calls
- `AuthRepositoryImpl` — implements `AuthRepository`, maps Firebase user to `UserEntity`
- `UserModel` — JSON-serializable DTO for Firestore

### 3.4 Presentation Layer

- `AuthNotifier` (Riverpod `AsyncNotifier<UserEntity?>`) — holds auth state, exposes sign-in methods
- `authStateProvider` — stream from `FirebaseAuth.instance.authStateChanges()`
- Screens: `LoginScreen`, `SignupScreen` (toggle between them)

### 3.5 GoRouter Navigation

```dart
redirect logic:
  if (user == null) → /login
  if (user != null && !onboardingComplete) → /onboarding/wizard
  if (user != null && onboardingComplete) → /home
```

---

## 4. Onboarding Flow

### 4.1 Screen Sequence

**Splash Screen**
- Lottie animation of Upskil AI logo
- Tagline fade-in: "Upskill Yourself, One Lesson at a Time"
- Background: gradient `#0052CC` → `#003380`
- Auto-navigate after 2.5 seconds

**Welcome Carousel (3 slides)**
- Slide 1: "Learn Smarter, Not Harder" — AI adapts to your pace
- Slide 2: "Earn Verified Skills" — Blockchain credentials employers trust
- Slide 3: "Join 1M+ Learners" — Social proof with community stats
- Smooth page indicator, Skip button, Get Started CTA

**Login / Signup Screen**
- Social OAuth buttons: Google, Apple, GitHub
- Email + password form with real-time validation and password strength meter
- Toggle between Login ↔ Signup mode with animated transition
- Biometric auth setup prompt shown after first successful login

**Skill Assessment Wizard (4 steps, post-auth)**
- Step 1: Career goal selection (dropdown + free text)
- Step 2: Skill self-assessment (sliders for top 5 relevant skills, 1-10 scale)
- Step 3: Learning preferences (minutes/day, preferred formats, notification schedule)
- Step 4: Personalized learning path preview (static placeholder for Sprint 1-2)
- Animated step progress indicator
- On completion: saves profile to Firestore, navigates to `/home` placeholder

---

## 5. Design System

Based on PRD Section 5 — implemented as Flutter `ThemeData` with extension tokens.

### 5.1 Colors

| Token | Hex | Usage |
|---|---|---|
| Primary Blue | `#0052CC` | CTAs, active states, links |
| Primary Dark | `#003380` | Headers, navigation |
| Accent Orange | `#FF6B35` | Achievements, streaks, highlights |
| Accent Gold | `#F5A623` | Premium features, XP indicators |
| Success Green | `#00875A` | Correct answers, completion |
| Error Red | `#DE350B` | Errors, incorrect answers |
| Surface Light | `#F4F5F9` | Card backgrounds, inputs |
| Text Primary | `#0A0A1A` | Headings, body text |
| Text Secondary | `#5A5A72` | Descriptions, captions |
| Dark BG | `#0A0A1A` | Dark mode background |
| Dark Surface | `#1A1A2E` | Dark mode cards |

### 5.2 Typography

Font: **Inter** (Google Fonts). Code font: **JetBrains Mono**.

| Style | Size | Weight | Usage |
|---|---|---|---|
| Display Large | 32sp | Bold 700 | Splash, hero |
| Headline 1 | 28sp | Bold 700 | Screen titles |
| Headline 2 | 24sp | Semi 600 | Card titles |
| Body Large | 16sp | Regular | Primary body |
| Body Medium | 14sp | Regular | Secondary text |
| Label Large | 14sp | Semi 600 | Buttons, tabs |

### 5.3 Spacing (8px grid)

`4, 8, 16, 24, 32, 48` px — stored as constants in `core/theme/app_spacing.dart`.

### 5.4 Border Radius

`8px` (buttons/inputs), `12px` (cards), `16px` (bottom sheets), `999px` (avatars/pills)

---

## 6. Firebase Setup

- Fresh Firebase project: `upskil-ai`
- Enable: **Email/Password**, **Google**, **Apple**, **GitHub** sign-in providers
- Firestore: `users/{uid}` collection for user profile storage
- `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) added to project
- `firebase_options.dart` generated via FlutterFire CLI

---

## 7. What's Out of Scope (Sprint 1-2)

- AI adaptive engine (Phase 2)
- Blockchain credentials (Phase 3)
- Real learning session player (Sprint 3-4)
- Push notifications (Sprint 3-4)
- Offline mode / Drift local DB (Sprint 3-4)
- Enterprise features (Phase 4)

---

## 8. Success Criteria

- [ ] Flutter app runs on iOS simulator and Android emulator
- [ ] Email signup/login works end-to-end with Firebase
- [ ] Google OAuth works on both platforms
- [ ] Apple OAuth works on iOS
- [ ] GitHub OAuth works via Firebase
- [ ] GoRouter redirects correctly based on auth state
- [ ] Onboarding wizard completes and saves profile to Firestore
- [ ] Design system tokens applied consistently across all screens
- [ ] No hardcoded colors, strings, or magic numbers outside constants
