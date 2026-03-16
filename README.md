# UPSKIL AI

**Upskill Yourself, One Lesson at a Time**

AI-Powered Micro-Learning & Skill Certification Platform

---

## About the Project

Upskil AI is a next-generation mobile learning platform built with Flutter that transforms how professionals acquire, validate, and showcase skills. The platform delivers personalized 5-10 minute daily learning sessions, real-time adaptive assessments, and skill tracking — all powered by artificial intelligence.

### Key Features

- **AI-Adaptive Learning Engine** — Real-time difficulty adjustment based on performance and learning style
- **Micro-Learning Sessions** — Bite-sized 5-10 minute daily lessons optimized for retention
- **7 Career Tracks** — Mobile Development, Web Development, Data Science & AI, Backend Engineering, DevOps & Cloud, UI/UX Design, Cybersecurity
- **40+ Skills** — Each with dedicated lessons, quizzes, and progress tracking
- **Gamification** — XP system, learning streaks, achievements, and skill levels
- **Profile & Analytics** — Track your growth with stats, streaks, and completion metrics

### Tech Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter 3.27+ (iOS + Android) |
| **State Management** | Riverpod 2.6 + Freezed |
| **Navigation** | GoRouter 14 (declarative routing + deep links) |
| **Backend** | Firebase Auth + Cloud Firestore |
| **AI Engine** | OpenAI GPT-4o (lesson generation) |
| **Architecture** | Clean Architecture (Domain / Data / Presentation) |
| **Typography** | Plus Jakarta Sans + Outfit (brand) |
| **Testing** | 140+ unit tests, mocktail, fake_cloud_firestore |

### Architecture

```
lib/
├── core/                  # Shared: theme, routing, constants, widgets
│   ├── theme/             # AppColors, AppTypography, AppTheme, AppSpacing
│   ├── router/            # GoRouter config, AppShell (bottom nav)
│   ├── widgets/           # AnimatedEntrance, UpSkilLogo
│   ├── constants/         # Routes, strings, durations, CareerSkillMap
│   ├── network/           # OpenAI client
│   └── providers/         # Firestore provider
├── features/
│   ├── auth/              # Login, signup, OAuth, biometric setup
│   ├── onboarding/        # Splash, welcome carousel, assessment wizard
│   ├── home/              # Dashboard with stats, daily lesson, recommendations
│   ├── learn/             # Browse career tracks & skills with TabBar
│   ├── lessons/           # AI-generated lesson content + quiz engine
│   └── profile/           # User stats, settings, account management
└── main.dart              # Entry point (stub mode / Firebase mode)
```

### Design System

The UI follows an **E-LearnUp-inspired dark-mode-first aesthetic**:

- **Primary**: Warm Orange `#E8722A`
- **Secondary**: Periwinkle `#6B5CE7`
- **Tertiary**: Soft Pink `#D68FCA`
- **Dark Background**: Deep Navy `#0D0D1F`
- **Light Background**: Lavender `#F3F0F8`
- **Bottom Navigation**: Dark with white active icons
- **Cards**: White surface, colored accents per category
- **Typography**: Plus Jakarta Sans (UI) + Outfit (brand wordmark)

---

## Screenshots

| Splash | Welcome | Login |
|--------|---------|-------|
| Cinematic dark splash with animated logo, floating particles, shimmer effect | 3-page carousel with orange/purple/pink gradient illustrations | Clean auth form with dark CTA button |

| Home Dashboard | Learn Tab | Profile |
|---------------|-----------|---------|
| Greeting, stats cards, orange hero daily lesson, continue learning, recommendations | 7 career tracks, 40+ skills with icons, descriptions, lesson counts | Dark hero header with photo, achievements, settings, account management |

---

## Getting Started

### Prerequisites

- Flutter SDK 3.27+
- Android Studio / Xcode
- Android emulator or iOS simulator

### Run in Demo Mode (no Firebase needed)

```bash
# Clone the repository
git clone <repo-url>
cd upskil-ai

# Install dependencies
flutter pub get

# Launch emulator
flutter emulators --launch Pixel_8

# Run the app
flutter run -d emulator-5554
```

**Demo login**: Any email + any password (e.g. `demo@upskil.ai` / `password`)

### Run with Firebase (production)

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable Email/Password, Google, Apple, GitHub authentication
3. Create a Firestore database with security rules
4. Run `flutterfire configure`
5. Uncomment the Firebase `main()` in `lib/main.dart`

### Run Tests

```bash
flutter test                    # Run all 140+ tests
flutter analyze                 # Static analysis (0 issues)
dart run build_runner build     # Regenerate Freezed code
```

---

## Project Status

| Sprint | Status | Deliverables |
|--------|--------|-------------|
| **Sprint 1-2** | Done | Flutter setup, auth (email + OAuth + biometric), onboarding wizard, design system |
| **Sprint 3** | Done | AI lesson engine (OpenAI), quiz system, home dashboard, lesson caching |
| **Sprint 4** | Done | Firebase wiring, Learn tab with career tracks, full Profile screen |
| **Sprint 5+** | Planned | Push notifications, offline mode, leaderboards, blockchain credentials |

---

## Developed By

<div align="center">

<img width="380" height="420" alt="engr-mejba-ahmed" src="https://github.com/user-attachments/assets/83e72c39-5eaa-428a-884b-cb4714332487" />

### **Engr Mejba Ahmed**

**AI Developer | Software Engineer | Entrepreneur**

[![Portfolio](https://img.shields.io/badge/Portfolio-mejba.me-10B981?style=for-the-badge&logo=google-chrome&logoColor=white)](https://www.mejba.me)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/mejba)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/mejba13)

</div>

---

## Hire / Work With Me

I build AI-powered applications, mobile apps, and enterprise solutions. Let's bring your ideas to life!

| Platform | Description | Link |
|----------|-------------|------|
| **Fiverr** | Custom builds, integrations, performance optimization | [fiverr.com/s/EgxYmWD](https://www.fiverr.com/s/EgxYmWD) |
| **Mejba Personal Portfolio** | Full portfolio & contact | [mejba.me](https://www.mejba.me) |
| **Ramlit Limited** | Software development company | [ramlit.com](https://www.ramlit.com) |
| **ColorPark Creative Agency** | UI/UX & creative solutions | [colorpark.io](https://www.colorpark.io) |
| **xCyberSecurity** | Global cybersecurity services | [xcybersecurity.io](https://www.xcybersecurity.io) |

---

## License

This project is confidential and proprietary. See `Upskil_AI_PRD.docx` for the full product requirements document.

**Classification**: Confidential - Investor Grade

---

*Built with Flutter, Firebase, and AI — designed to revolutionize professional learning.*
