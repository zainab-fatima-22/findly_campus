# Findly Campus — Project Documentation

**Course:** Mobile Application Development (MAD) — Semester 7  
**Project Title:** Findly Campus (University Lost & Found Application)  
**Developer:** Zainab Fatima  
**Platform:** Flutter (Android APK + Web PWA for iOS & Desktop)  
**Backend:** Firebase Authentication & Cloud Firestore (`findly-campus-8ccd0`)  
**Live Web PWA:** https://zainab-fatima-22.github.io/findly_campus/  
**Repository:** https://github.com/zainab-fatima-22/findly_campus  

---

## 1. Executive Summary

**Findly Campus** is a cross-platform mobile and web application built for university students to report, discover, verify, and safely return lost and found items on campus. Instead of scattered WhatsApp messages or physical noticeboards, Findly Campus provides a centralized real-time feed with smart lost-and-found matching, photo colour similarity search, campus zone mapping, secret verification questions, private handover chat, karma/badge gamification, and an admin moderation dashboard.

---

## 2. System Architecture & Technology Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **UI Framework** | Flutter (Dart `>=3.3.0`, Material 3) | Single codebase targeting Android & Web PWA (iOS Safari Home Screen) |
| **State Management** | `ChangeNotifier` (`Store` in `lib/data.dart`) | Reactive real-time streams for feed, bookmarks, alerts, preferences, and chats |
| **Authentication** | Firebase Authentication (`firebase_auth`) | Email/Password registration, login, display name updates, password reset & change |
| **Database** | Cloud Firestore (`cloud_firestore`) | Real-time NoSQL storage for items, claims, chats, and user preferences (compressed photos stored inline as Firestore `Blob` — zero Cloud Storage cost) |
| **Visual Design** | Custom Editorial Pine/Paper/Sage/Ochre/Brick Theme | Light & Dark modes, Figtree + Bricolage typography, custom 12-icon illustrated sprite pack + live toggle to classic Material icons |
| **CI/CD** | GitHub Actions (`.github/workflows/deploy-web.yml`) | Automated Flutter Web PWA build & deployment to GitHub Pages on push to `main` |

### Cloud Firestore Data Model & Security Rules (`firestore.rules`)

| Collection / Path | Fields | Access Control |
| :--- | :--- | :--- |
| `items/{id}` | `name`, `category`, `location`, `place`, `details`, `date`, `created`, `lost`, `reward`, `urgent`, `question`, `owner`, `ownerName`, `status`, `claimedBy`, `claimedAt`, `returnedAt`, `rejected`, `flags`, `photo` (`Blob`) | Authenticated read; owner create; owner/admin delete & edit; any authenticated user may claim an `available` item (`status`, `claimedBy`, `claimedAt`) or flag it (`flags`) |
| `claims/{itemId}` | `proof`, `claimer`, `owner` | Only `claimer`, `owner`, or `admin` can read/delete; created/updated by `claimer` on `available` items |
| `chats/{itemId}/messages/{msgId}` | `from`, `text`, `at`, `owner`, `claimer` | Restricted strictly to the item `owner`, `claimer`, or `admin` |
| `users/{email}` | `bookmarks`, `customIcons`, `claimAlerts`, `matchAlerts` | Strictly private — readable and writable only by the authenticated owner (`email == me()`) |

---

## 3. Core Features Implemented

1. **Onboarding & Authentication**
   - 4-slide animated onboarding walkthrough with skip and account entry.
   - University email/password sign-up & login, password visibility toggle, forgot password email reset, profile rename, and password change.
2. **Home Dashboard & Smart Match Engine**
   - Custom campus-illustrated hero banner with live animated counters (*Still lost*, *Found items*, *Reunited*).
   - One-tap **I lost something** and **I found something** quick actions (pre-filling the report form).
   - Automatic smart match scoring (`matchScore` 0–100 based on category, campus zone, keyword overlap, and date proximity).
   - Horizontal category browser with live open-item counts, campus map entry card, recently found carousel, and segmented campus feed.
3. **Reporting (Create & Edit)**
   - Lost/Found toggle, gallery & camera photo picker, 10 item categories, 12 campus zones, exact spot, description, date picker.
   - Optional reward amount & urgent highlight for lost items; secret verification question for found items.
4. **Search, Filters, Photo Search & Campus Map**
   - Instant keyword search, scrollable category chips, and full filter bottom sheet (Report type, Sort by Newest/Oldest/Reward, Status, Location, Urgent-only, Reward-only).
   - **Search by photo**: 64-bin RGB colour histogram intersection matching against reported item photos.
   - **Campus Map / Zones**: Live active report counts per campus zone, busiest-zone highlight, zone filtering, and direct *+ Report here* shortcut.
5. **Claims, Verification & Real-Time Handover Chat**
   - Full-screen zoomable item photo preview, 3-stage status timeline (*Reported → Claimed → Returned*), 30-day admin office notice, clipboard sharing, bookmarks, and post flagging.
   - Claimer answers the finder's secret verification question; owner reviews proof and either **Approves & marks returned** or **Rejects claim**.
   - Private per-item real-time handover chat with quick-reply chips and a dedicated **Chats** inbox under **Activity** and **Profile**.
6. **Gamification, Personalization & Admin Moderation**
   - Karma points (`+2` per report, `+10` per returned item), 5 unlockable badges (*First post*, *Good Samaritan*, *Campus Hero*, *Active*, *Legend*), and **Campus Leaderboard** with top-3 podium.
   - Live **Dark Mode** toggle and live **Custom illustrated icons / Classic Material icons** switcher.
   - **Admin Dashboard** (`admin@cust.pk`): Animated return-rate gauge, category distribution bars, campus hotspots, flagged-post moderation queue (dismiss/delete), and full status filter.

---

## 4. Application Screenshots (Captured Live on Infinix X6853 — Android 16)

### Onboarding & Authentication
| Onboarding | Login (Live Firebase Mode) |
| :---: | :---: |
| ![Onboarding](docs/screenshots/01_onboarding.png) | ![Login](docs/screenshots/02_login.png) |

### Home Dashboard, Campus Feed & Dark Mode
| Home Hero & Categories | Campus Map Card & Feed | Dark Mode |
| :---: | :---: | :---: |
| ![Home](docs/screenshots/03_home.png) | ![Home Feed](docs/screenshots/04_home_feed.png) | ![Dark Mode](docs/screenshots/17_dark_mode.png) |

### Search, Filters, Photo Search & Reporting
| Search & Categories | Search Filter Sheet | Search by Photo | New Report Form |
| :---: | :---: | :---: | :---: |
| ![Search](docs/screenshots/05_search.png) | ![Filters](docs/screenshots/19_search_filters.png) | ![Photo Search](docs/screenshots/20_photo_search.png) | ![New Report](docs/screenshots/06_new_report.png) |

### Item Details, Smart Matches & Claim Verification
| Item Details | Timeline & 81% Smart Match | Claim Verification Q&A |
| :---: | :---: | :---: |
| ![Item Details](docs/screenshots/13_item_details.png) | ![Matches](docs/screenshots/21_claim_screen.png) | ![Claim Request](docs/screenshots/24_claim_screen.png) |

### Activity, Notifications & Real-Time Handover Chat
| Activity (Pending Claim) | Notifications | Chats Inbox | Handover Chat |
| :---: | :---: | :---: | :---: |
| ![Activity Posted](docs/screenshots/07_activity_posted.png) | ![Notifications](docs/screenshots/18_notifications.png) | ![Chats Inbox](docs/screenshots/14_chats_inbox.png) | ![Handover Chat](docs/screenshots/15_handover_chat.png) |

### Campus Map, Leaderboard, Profile, Settings, Help & Admin
| Campus Map | Campus Leaderboard | Profile & Toggles |
| :---: | :---: | :---: |
| ![Campus Map](docs/screenshots/11_campus_map.png) | ![Leaderboard](docs/screenshots/10_leaderboard.png) | ![Profile](docs/screenshots/12_profile_settings.png) |

| Account Settings | How It Works & FAQ | Admin Dashboard |
| :---: | :---: | :---: |
| ![Account Settings](docs/screenshots/22_account_settings.png) | ![How It Works](docs/screenshots/23_help_screen.png) | ![Admin Dashboard](docs/screenshots/16_admin_dashboard.png) |

---

## 5. Testing & Security Verification Summary

Detailed test logs are recorded in [TESTING.md](TESTING.md):
- **Flutter Static Analysis (`flutter analyze`)**: **0 issues**
- **Automated Widget & Unit Edge-Case Tests (`flutter test`)**: **6 / 6 passed** (including invalid email/short password rejection, empty report form rejection, smart match boundary checks, and chat permission enforcement)
- **Live Firebase Auth & Firestore Functional E2E**: **12 / 12 passed**
- **Live Firebase Security & Abuse-Prevention Stress Tests**: **9 / 9 passed** (weak password, wrong password, duplicate email, owner forging, pre-set `returned` karma farming, hijacking an already-claimed item, third-party claim proof leak, third-party chat read/write, and message sender spoofing — all cleanly blocked)
- **Physical Android Device Testing**: Installed and visually verified **100% of screens (20+ views)** on **Infinix X6853 (Android 16, API 36)** running the release APK (`59.9 MB`) connected live to Firebase `findly-campus-8ccd0`.
