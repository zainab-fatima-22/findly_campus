# Findly Campus — Testing & Verification Report

**Project:** Findly Campus (University Lost & Found Application)  
**Developer:** Zainab Fatima  
**Backend:** Firebase (`findly-campus-8ccd0` — Firebase Auth + Cloud Firestore)  
**Platforms:** Android APK (`59.9 MB`), Web PWA (GitHub Pages / iOS Home Screen)  
**Date:** January 2, 2027  

---

## 1. Static Analysis & Automated Flutter Tests (`flutter analyze` & `flutter test`)

| # | Suite / Test Case | Result | Details |
| :-: | :--- | :---: | :--- |
| 1 | `flutter analyze` | **PASS** | `0` errors, `0` warnings, `0` lint issues across all Dart files |
| 2 | `onboarding screen opens and skips to auth options` | **PASS** | Verifies onboarding flow and skip transition to auth |
| 3 | `auth form rejects invalid email and short password` | **PASS** | Confirms client-side validation blocks malformed emails & `< 6` char passwords |
| 4 | `report form rejects empty required fields and non-numeric reward` | **PASS** | Confirms empty Lost/Found reports cannot be submitted |
| 5 | `demo student login opens home shell and extra screens` | **PASS** | Navigates Home, Notifications, Campus Map, Activity → Chats, Profile → Help |
| 6 | `leaderboard renders rankings and badges` | **PASS** | Verifies podium, karma rankings, and badges rendering |
| 7 | `smart match engine and chat permissions enforce safety rules` | **PASS** | Verifies `matchScore` returns `0` for same-side/self items and `canChat` blocks strangers |

**Total Automated Flutter Checks:** **7 / 7 PASSED**

---

## 2. Live Firebase Functional End-to-End Tests (`findly-campus-8ccd0`)

Executed directly against the live Firebase project with production `firestore.rules` active. All temporary test documents and accounts were automatically deleted after verification.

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
| 9 | Submit claim + verification proof (`claims/{id}` & `items/{id}`) | Claim Flow | **PASS** | Claim proof stored; item transitioned to `claimed` |
| 10 | Owner reads claim proof | Claim Flow | **PASS** | Owner retrieved and verified claimer's answer |
| 11 | In-app handover chat (`chats/{itemId}/messages`) | Real-time Chat | **PASS** | Claimer sent message; Owner received it |
| 12 | Owner approves claim (`status: returned`) | Handover | **PASS** | Item marked `returned` with `returnedAt` timestamp |

**Total Live Functional E2E Tests:** **12 / 12 PASSED**

---

## 3. Live Firebase Security & Abuse-Prevention Stress Tests

Negative/adversarial tests verifying that malicious or malformed requests are caught and rejected by Firebase Auth and `firestore.rules`:

| # | Attack / Edge Case Tested | Result | Verified Defense |
| :-: | :--- | :---: | :--- |
| 1 | Weak password registration (`< 6` chars) | **PASS** | Rejected by Firebase Auth |
| 2 | Wrong password login attempt | **PASS** | Rejected by Firebase Auth (`INVALID_LOGIN_CREDENTIALS`) |
| 3 | Duplicate email account registration | **PASS** | Rejected by Firebase Auth (`EMAIL_EXISTS`) |
| 4 | Forging another user as `owner` on item create | **PASS** | Blocked (`403 Permission Denied`) |
| 5 | Karma farming (creating item pre-set to `status: returned`) | **PASS** | Blocked (`403 Permission Denied`) |
| 6 | Claim hijacking (3rd user overwriting an already-claimed item) | **PASS** | Blocked (`403 Permission Denied`) |
| 7 | Third-party reading another user's private claim proof (`claims/{id}`) | **PASS** | Blocked (`403 Permission Denied`) |
| 8 | Third-party reading or injecting into private handover chat (`chats/{id}/messages`) | **PASS** | Both read & write blocked (`403 Permission Denied`) |
| 9 | Message sender spoofing (`from != authenticated email`) | **PASS** | Blocked (`403 Permission Denied`) |

**Total Live Security & Abuse Tests:** **9 / 9 PASSED**

---

## 4. Physical Android Device Visual & Functional Verification

Tested live on **Infinix X6853 (Android 16, API 36, 1080×2436)** running the release APK (`build/app/outputs/flutter-apk/app-release.apk`, 59.9 MB) connected to production Firebase (`findly-campus-8ccd0`):

| Screen / Flow Verified | Result | Screenshot |
| :--- | :---: | :--- |
| Onboarding walkthrough | **PASS** | `docs/screenshots/01_onboarding.png` |
| Firebase Email/Password Login | **PASS** | `docs/screenshots/02_login.png` |
| Home hero banner, live stats & custom icons | **PASS** | `docs/screenshots/03_home.png` |
| Campus feed & recently found carousel | **PASS** | `docs/screenshots/04_home_feed.png` |
| Search & custom category chips | **PASS** | `docs/screenshots/05_search.png` |
| Search Filter bottom sheet (type, sort, status, location, urgent, reward) | **PASS** | `docs/screenshots/19_search_filters.png` |
| Search by Photo (Gallery & Camera) | **PASS** | `docs/screenshots/20_photo_search.png` |
| New report form (transparent art + categories) | **PASS** | `docs/screenshots/06_new_report.png` |
| Activity tab & pending claim banner | **PASS** | `docs/screenshots/07_activity_posted.png` |
| Notifications screen & unread indicator | **PASS** | `docs/screenshots/18_notifications.png` |
| Item Details (fixed top spacing & aligned info cards) | **PASS** | `docs/screenshots/13_item_details.png` |
| Item Timeline & 81% Smart Match card | **PASS** | `docs/screenshots/21_claim_screen.png` |
| Claim Request & Finder's Verification Question | **PASS** | `docs/screenshots/24_claim_screen.png` |
| Chats Inbox & real-time Firestore handover chat | **PASS** | `docs/screenshots/14_chats_inbox.png`, `docs/screenshots/15_handover_chat.png` |
| Campus Map & live zone counts | **PASS** | `docs/screenshots/11_campus_map.png` |
| Campus Leaderboard podium & karma rankings | **PASS** | `docs/screenshots/10_leaderboard.png` |
| Profile, Dark Mode & Custom Icons toggles | **PASS** | `docs/screenshots/12_profile_settings.png` |
| Account Settings (rename, change password, toggles) | **PASS** | `docs/screenshots/22_account_settings.png` |
| How It Works & FAQ | **PASS** | `docs/screenshots/23_help_screen.png` |
| Admin Dashboard (return rate, category chart, hotspots) | **PASS** | `docs/screenshots/16_admin_dashboard.png` |
| Dark Mode Home (including fixed 2-line quick action labels) | **PASS** | `docs/screenshots/17_dark_mode.png` |

Full formatted project documentation with embedded screenshots is available in [PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md).
