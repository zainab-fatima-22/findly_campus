# Findly Campus — Testing & Verification Report

**Project:** Findly Campus (University Lost & Found Application)  
**Developer:** Zainab Fatima  
**Backend:** Firebase (`findly-campus-8ccd0` — Firebase Auth + Cloud Firestore)  
**Platforms:** Android APK, Web PWA (GitHub Pages / iOS Home Screen)  
**Date:** January 2, 2027  

---

## 1. Static Analysis & Automated Widget Tests

| Suite | Command | Result | Details |
| :--- | :--- | :--- | :--- |
| **Static Analysis** | `flutter analyze` | **PASS** | `0` errors, `0` warnings, `0` lint issues across all Dart files |
| **Widget Test 1** | `flutter test` | **PASS** | `onboarding screen opens and skips to auth options` |
| **Widget Test 2** | `flutter test` | **PASS** | `demo student login opens home shell and extra screens` (Home, Notifications, Campus Map, Activity → Chats, Profile → Help) |
| **Widget Test 3** | `flutter test` | **PASS** | `leaderboard renders rankings and badges` |

**Total Automated Flutter Checks:** **4 / 4 PASSED**

---

## 2. Live Firebase Backend & Security Rules End-to-End Tests

Executed directly against the live Firebase project (`findly-campus-8ccd0`) using Firebase Auth and Cloud Firestore with production `firestore.rules` active. All temporary test documents and accounts were automatically deleted after verification.

| # | Test Case | Category | Result | Verified Outcome |
| :-: | :--- | :--- | :---: | :--- |
| 1 | Unauthenticated read on `items` | Security Rules | **PASS** | Blocked with `403 Permission Denied` |
| 2 | Sign up Owner & Claimer accounts | Firebase Auth | **PASS** | Email/Password accounts created & JWT tokens issued |
| 3 | Create Found Item (`items/{id}`) | Firestore Write | **PASS** | Document created with `owner`, `status: available`, `claimedBy: ""` |
| 4 | Authenticated read of posted item | Firestore Read | **PASS** | Claimer successfully read item details |
| 5 | Save bookmarks & app preferences (`users/{email}`) | Firestore Write | **PASS** | Saved `bookmarks`, `customIcons`, `claimAlerts`, `matchAlerts` |
| 6 | Cross-user private profile read | Security Rules | **PASS** | Blocked with `403 Permission Denied` |
| 7 | Non-owner delete attempt on item | Security Rules | **PASS** | Blocked with `403 Permission Denied` |
| 8 | Flag suspicious post (`items/{id}.flags`) | Moderation | **PASS** | Authenticated student successfully flagged item |
| 9 | Submit claim + verification proof (`claims/{id}` & `items/{id}`) | Claim Flow | **PASS** | Claim proof stored; item atomically transitioned to `claimed` |
| 10 | Owner reads claim proof | Claim Flow | **PASS** | Owner retrieved and verified claimer's answer |
| 11 | In-app handover chat (`chats/{itemId}/messages`) | Real-time Chat | **PASS** | Claimer sent message; Owner received it |
| 12 | Owner approves claim (`status: returned`) | Handover | **PASS** | Item marked `returned` with `returnedAt` timestamp |

**Total Live Backend & Security Tests:** **12 / 12 PASSED**

---

## 3. Feature & Platform Readiness Checklist

- [x] **Onboarding & Authentication**: Multi-slide onboarding, email/password register & login, forgot password, rename, change password, logout.
- [x] **Home & Feed**: Illustrated campus hero banner, live animated stats, Lost/Found quick actions, smart match engine, category browse, recently found carousel.
- [x] **Reporting**: Lost/Found report form with photo upload (gallery & camera), campus zone, exact spot, date picker, optional reward & urgency, verification question, edit & delete.
- [x] **Search & Discovery**: Keyword search, category chips, full filter sheet (type, sort, status, location, urgent-only, reward-only), visual photo colour search, Campus Map/Zones explorer.
- [x] **Claims, Chat & Moderation**: Secret verification Q&A, claim proof review, approve/reject, handover chat + Chats inbox, post flagging, Admin Dashboard (return-rate gauge, category breakdown, hotspots, flagged queue).
- [x] **Customization & Gamification**: Light/Dark mode, live **Custom illustrated icons / Classic Material icons** switcher, karma points, unlockable badges, Campus Leaderboard podium.
- [x] **Cross-Platform Delivery**: Android Release APK (`Findly Campus` name + custom launcher icons) & Web PWA auto-deployed via GitHub Actions (`https://zainab-fatima-22.github.io/findly_campus/`).

---

## 4. Physical Device Testing & Screenshots

Tested live on **Infinix X6853 (Android 16, API 36, 1080×2436)** running the signed release APK (`build/app/outputs/flutter-apk/app-release.apk`, 59.9 MB) connected to production Firebase (`findly-campus-8ccd0`):

| Screen / Flow Verified | Result | Screenshot |
| :--- | :---: | :--- |
| Onboarding walkthrough | **PASS** | `docs/screenshots/01_onboarding.png` |
| Firebase Email/Password Login | **PASS** | `docs/screenshots/02_login.png` |
| Home hero banner, live stats & custom icons | **PASS** | `docs/screenshots/03_home.png` |
| Campus feed & recently found carousel | **PASS** | `docs/screenshots/04_home_feed.png` |
| Search, filters & custom category chips | **PASS** | `docs/screenshots/05_search.png` |
| New report form (transparent art + categories) | **PASS** | `docs/screenshots/06_new_report.png` |
| Activity tab & pending claim notification banner | **PASS** | `docs/screenshots/07_activity_posted.png` |
| Campus Leaderboard podium & karma rankings | **PASS** | `docs/screenshots/10_leaderboard.png` |
| Campus Map & live zone counts | **PASS** | `docs/screenshots/11_campus_map.png` |
| Profile, Dark Mode & Custom Icons toggles | **PASS** | `docs/screenshots/12_profile_settings.png` |
| Item Details (spacing, aligned cards, claim status) | **PASS** | `docs/screenshots/13_item_details.png` |
| Chats Inbox & real-time Firestore handover chat | **PASS** | `docs/screenshots/14_chats_inbox.png`, `docs/screenshots/15_handover_chat.png` |
| Admin Dashboard (return rate, category chart, hotspots) | **PASS** | `docs/screenshots/16_admin_dashboard.png` |
| Dark Mode theme rendering | **PASS** | `docs/screenshots/17_dark_mode.png` |

Full formatted project documentation with embedded screenshots is available in [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md).
