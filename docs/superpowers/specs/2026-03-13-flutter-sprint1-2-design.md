# Upskil AI — Flutter Sprint 1-2 Design Spec
**Date:** 2026-03-13
**Author:** Engr. Mejba Ahmed
**Status:** Approved
**Scope:** Phase 1, Sprint 1-2 (Weeks 1-4) — Project Foundation + Auth + Onboarding

---

## 1. Overview

Replace the Java scaffold in the `upskil-ai` repository with a Flutter (iOS + Android) application following Clean Architecture principles. This sprint delivers:

- Flutter project scaffolding with Clean Architecture folder structure
- PRD design system (colors, typography, spacing) fully defined in-code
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
│   │   └── network/        # Dio config placeholder (activated Sprint 3-4)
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
│   └── main.dart           # Firebase init, ProviderScope, GoRouter setup
├── pubspec.yaml
├── firebase.json
└── src/                    # Legacy Java files (preserved, not deleted)
```

### 2.3 Key Packages

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `riverpod_annotation` + `build_runner` | Code generation for providers |
| `go_router` | Declarative navigation + deep links |
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Authentication |
| `google_sign_in` | Google OAuth |
| `sign_in_with_apple` | Apple OAuth (iOS; web flow for Android — see §3.5) |
| `cloud_firestore` | User profile storage |
| `freezed` + `freezed_annotation` | Immutable data classes (requires build_runner) |
| `lottie` | Splash screen animation (bundled asset) |

**Explicitly deferred to Sprint 3-4:** `drift`, `dio`. These are NOT included in Sprint 1-2 pubspec.yaml. They will be introduced in the Sprint 3-4 spec when local DB and API integration are needed.

### 2.4 Code Generation Workflow

Freezed and Riverpod annotations require code generation. Run after any model/provider change:

```bash
dart run build_runner build --delete-conflicting-outputs
```

CI pipeline runs this automatically before build.

---

## 3. Auth System

### 3.1 Auth Flows

```
Unauthenticated         → Splash → Welcome Carousel → Login/Signup
Authenticated, no profile   → Skill Assessment Wizard
Authenticated, profile complete → Home (placeholder screen)
```

### 3.2 Domain Layer

**Entity:**
```dart
UserEntity {
  String uid
  String email
  String? displayName       // null for email/password until user sets it in profile
  String? photoUrl          // null for email/password signups
  bool isOnboardingComplete // set to true only after successful Firestore write in wizard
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
- `AuthRepositoryImpl` — implements `AuthRepository`, maps Firebase user → `UserEntity`
- `UserModel` — Firestore DTO with `toEntity()` and `fromEntity()` methods (mapping handled in repository, not inline)

### 3.4 Presentation Layer

- `AuthNotifier` (Riverpod `AsyncNotifier<UserEntity?>`) — holds auth state, exposes sign-in methods, surfaces errors to UI via `AsyncError`
- `authStateProvider` — stream from `FirebaseAuth.instance.authStateChanges()` wrapped as `StreamProvider`
- GoRouter uses `ref.watch(authStateProvider)` with `refreshListenable` via a `GoRouterRefreshStream` adapter so redirects fire automatically when auth stream emits
- Screens: `LoginScreen`, `SignupScreen` (toggle between them with animated transition)
- All sign-in errors are caught and surfaced as user-visible error messages (SnackBar/inline) — silent failures are not acceptable

### 3.5 Platform-Specific Auth Notes

**Apple Sign-In:**
- iOS: Native `sign_in_with_apple` flow. Requires `com.apple.developer.applesignin` entitlement in `Runner.entitlements` and Xcode capability enabled.
- Android: Web-based OAuth redirect flow via Firebase's `signInWithProvider` using a custom URI scheme redirect. Firebase handles the web popup/redirect; the app must register an intent filter for the callback URI.

**GitHub OAuth:**
- Requires a GitHub OAuth App registered with callback URL: `https://<firebase-project-id>.firebaseapp.com/__/auth/handler`
- App must register a custom URI scheme (e.g., `com.upskil.ai`) for deep-link callback
- AndroidManifest.xml intent filter and iOS Info.plist URL scheme must be configured

**Biometric Auth:**
- Set up post-first-login using `local_auth` package
- Device capability check first: if no biometric hardware, skip setup silently
- If user declines enrollment, skip and allow manual login on next launch
- Biometric auth failure falls back to email/password — never blocks access
- Biometric is supplemental UX, not a security gate in Sprint 1-2

### 3.6 GoRouter Redirect Logic

```dart
redirect: (context, state) {
  final user = ref.read(authStateProvider).valueOrNull;
  final isLoggingIn = state.matchedLocation == '/login' ||
                       state.matchedLocation == '/signup';

  if (user == null) {
    return isLoggingIn ? null : '/login';
  }
  if (!user.isOnboardingComplete) {
    return '/onboarding/wizard';
  }
  return isLoggingIn ? '/home' : null;
}
```

GoRouter `refreshListenable`: wraps `authStateProvider` stream via `GoRouterRefreshStream` so the redirect fires on every auth state change.

### 3.7 Session / Token Expiry

Firebase Auth automatically refreshes ID tokens in the background. If a token refresh fails mid-session (e.g., during the Firestore wizard write), the `AuthNotifier` catches the `FirebaseAuthException` and signs the user out, redirecting to `/login` with an error message: "Your session expired. Please sign in again."

---

## 4. Onboarding Flow

### 4.1 Screen Sequence

**Splash Screen**
- Lottie animation: bundled asset at `assets/animations/splash_logo.json` (placeholder Lottie file included in repo; final asset provided by designer)
- Tagline fade-in: "Upskill Yourself, One Lesson at a Time"
- Background: gradient `#0052CC` → `#003380`
- Auto-navigate after 2.5 seconds regardless of animation state (no blocking on slow load)

**Welcome Carousel (3 slides)**
- Slide 1: "Learn Smarter, Not Harder" — AI adapts to your pace
- Slide 2: "Earn Verified Skills" — Blockchain credentials employers trust
- Slide 3: "Join 1M+ Learners" — Social proof with community stats
- Skip button: navigates directly to `/login` (no intermediate choice screen)
- Get Started CTA on slide 3: navigates to `/login`

**Login / Signup Screen**
- Social OAuth buttons: Google, Apple (both platforms via their respective flows), GitHub
- Email + password form with real-time validation and password strength meter
- Toggle between Login ↔ Signup mode with animated transition
- All auth errors displayed inline (e.g., "Email already in use", "Wrong password")
- Biometric setup prompt shown as a bottom sheet after first successful login (dismissible)

**Skill Assessment Wizard (4 steps, post-auth)**

*Step 1 — Career Goal:*
- Dropdown with hardcoded options: Software Engineering, Data Science, Product Management, Design, Marketing, Finance, Healthcare, Leadership, Other
- Free-text field for custom goal (optional)
- Cannot advance without selecting a career goal

*Step 2 — Skill Self-Assessment:*
- Hardcoded list of 5 skills relevant to the selected career goal (mapping defined in `core/constants/career_skill_map.dart`)
- Slider per skill: range 1–10 (1 = Beginner, 10 = Expert), default value 5
- All 5 sliders must be interacted with (moved from default) to advance — prevents accidental skipping

*Step 3 — Learning Preferences:*
- Minutes per day: segmented control (5 min, 10 min, 15 min, 30 min+)
- Preferred formats: multi-select chips (Video, Reading, Quizzes, Code Practice, Audio)
- Notification schedule: time picker (defaults to 8:00 AM)
- All fields have defaults — user can advance immediately

*Step 4 — Learning Path Preview (Static Placeholder):*
- Displays a static card: "Your personalized path is being prepared"
- Shows the career goal selected in Step 1 and count of skills assessed
- No AI generation in Sprint 1-2 (AI engine is Phase 2 scope)
- Confirm CTA triggers Firestore write

*Wizard Completion:*
- On Confirm: writes user profile to Firestore `users/{uid}` document
- `isOnboardingComplete` set to `true` only after successful Firestore write
- On Firestore write failure: show error dialog with Retry option; do NOT set `isOnboardingComplete = true`; user stays on Step 4
- On success: GoRouter automatically redirects to `/home` (placeholder screen) via auth state change

*Wizard Abandonment / Resume:*

Wizard state persisted to `SharedPreferences` after each step is completed. Key namespace: `onboarding_*`.

| Key | Type | Written after | Value |
|---|---|---|---|
| `onboarding_step` | int | Each step | Last completed step index (1–4) |
| `onboarding_career_goal` | String | Step 1 | Selected career goal string |
| `onboarding_skills` | String (JSON) | Step 2 | `{"skill_name": score, ...}` for all 5 skills |
| `onboarding_preferences` | String (JSON) | Step 3 | `{"minutes": int, "formats": [String], "notif_time": "HH:mm"}` |

On re-launch mid-wizard:
- Read `onboarding_step` to determine resume point
- Re-hydrate all saved step data into wizard state before rendering
- Resume from step `onboarding_step + 1` (next step after last completed)
- If `onboarding_step` is absent or 0: start from Step 1 (no partial data loaded)

All `onboarding_*` keys cleared from `SharedPreferences` upon successful Firestore write.

---

## 5. Design System

Fully defined in `lib/core/theme/` — no dependency on external PRD document at runtime.

### 5.1 Colors (`app_colors.dart`)

```dart
static const primaryBlue   = Color(0xFF0052CC);
static const primaryDark   = Color(0xFF003380);
static const accentOrange  = Color(0xFFFF6B35);
static const accentGold    = Color(0xFFF5A623);
static const successGreen  = Color(0xFF00875A);
static const warningAmber  = Color(0xFFFF991F);
static const errorRed      = Color(0xFFDE350B);
static const surfaceLight  = Color(0xFFF4F5F9);
static const textPrimary   = Color(0xFF0A0A1A);
static const textSecondary = Color(0xFF5A5A72);
static const darkBg        = Color(0xFF0A0A1A);
static const darkSurface   = Color(0xFF1A1A2E);
```

### 5.2 Typography (`app_typography.dart`)

Font: **Inter** (via `google_fonts`). Code font: **JetBrains Mono** (via `google_fonts`).

| Style | Size | Weight | Usage |
|---|---|---|---|
| Display Large | 32sp | Bold 700 | Splash, hero |
| Headline 1 | 28sp | Bold 700 | Screen titles |
| Headline 2 | 24sp | Semi 600 | Card titles |
| Headline 3 | 20sp | Semi 600 | Sub-section headers |
| Body Large | 16sp | Regular | Primary body |
| Body Medium | 14sp | Regular | Secondary text |
| Body Small | 12sp | Regular | Captions, timestamps |
| Label Large | 14sp | Semi 600 | Buttons, tabs |

### 5.3 Spacing (`app_spacing.dart`)

```dart
static const xs   = 4.0;
static const sm   = 8.0;
static const md   = 16.0;
static const lg   = 24.0;
static const xl   = 32.0;
static const xxl  = 48.0;
```

### 5.4 Border Radius (`app_radius.dart`)

```dart
static const sm   = 8.0;   // Buttons, inputs
static const md   = 12.0;  // Cards, modals
static const lg   = 16.0;  // Bottom sheets
static const full = 999.0; // Avatars, pills
```

---

## 6. Firebase Setup

- Fresh Firebase project: `upskil-ai`
- Enable sign-in providers: **Email/Password**, **Google**, **Apple**, **GitHub**
- GitHub OAuth App registered with callback: `https://<project-id>.firebaseapp.com/__/auth/handler`
- Firestore: `users/{uid}` document with fields: `email`, `displayName`, `photoUrl`, `careerGoal`, `skillAssessment`, `learningPreferences`, `isOnboardingComplete`, `createdAt`
- Firestore security rules: authenticated users can read/write only their own document (`request.auth.uid == userId`)
- `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) generated via Firebase Console and added to project
- `firebase_options.dart` generated via FlutterFire CLI (`flutterfire configure`)
- Apple Sign-In: iOS `Runner.entitlements` configured with `com.apple.developer.applesignin`
- GitHub + Apple: custom URI scheme registered in `AndroidManifest.xml` and `Info.plist`

---

## 7. What's Out of Scope (Sprint 1-2)

- AI adaptive engine (Phase 2)
- Blockchain credentials (Phase 3)
- Real learning session player (Sprint 3-4)
- Push notifications (Sprint 3-4)
- Offline mode / Drift local DB (Sprint 3-4)
- Enterprise features (Phase 4)
- `drift` and `dio` packages (Sprint 3-4 only)
- Dynamic skill recommendations (AI engine needed — Phase 2)

---

## 8. Success Criteria

### Functional
- [ ] App runs on iOS simulator and Android emulator without errors
- [ ] Email signup and login work end-to-end with Firebase
- [ ] Google OAuth works on both iOS and Android
- [ ] Apple OAuth works on iOS (native) and Android (web flow)
- [ ] GitHub OAuth works on both platforms with correct deep-link callback
- [ ] GoRouter redirects correctly based on auth state (all 3 states)
- [ ] Auth errors are displayed to the user (no silent failures)
- [ ] Biometric setup prompt appears post-login; gracefully skipped if hardware absent or declined
- [ ] Wizard saves profile to Firestore on completion; `isOnboardingComplete` only set on write success
- [ ] Wizard write failure shows retry dialog without corrupting auth state
- [ ] Wizard progress resumes from last step after app restart mid-flow
- [ ] Firestore security rules deployed: users can only access their own document

### Quality
- [ ] No hardcoded color, font, or spacing values — all reference `app_colors.dart`, `app_typography.dart`, `app_spacing.dart`
- [ ] All auth errors caught and shown to user via SnackBar or inline message
- [ ] Code generation (`build_runner`) runs clean with no conflicts
- [ ] GoRouter refresh fires correctly when auth stream emits (no stale redirects)
