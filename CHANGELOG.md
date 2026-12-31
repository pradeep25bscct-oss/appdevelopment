# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [8541011] - 2026-12-31 13:16:30 IST

- **Progression**: `a8e76b5` --> `7b0230a` --> `8541011`
- **Old Commit Hash**: `a8e76b5`
- **New Commit Hash**: `8541011`
- **Timestamp (IST)**: `2026-12-31 13:16:30 IST`
- **Commit Message**: `fix(test): use tall viewport for OnboardingScreen test in CI`

### Progression Summary
Fixed the sole failing test in GitHub Actions (`Onboarding form asks for family & doctor details after sign up`).
Set a tall test viewport (`1080×2600`) and pumped staggered `GlassReveal` animations so all 4 onboarding sections render cleanly without flaky scrolling.
Triggers a fresh GitHub Actions cloud build to produce the downloadable `AntenatalVault-1.0.0-apk` artifact.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [a8e76b5] - 2026-12-31 13:08:00 IST

- **Progression**: `c3a6c53` --> `ed1a8d8` --> `a8e76b5`
- **Old Commit Hash**: `c3a6c53`
- **New Commit Hash**: `a8e76b5`
- **Timestamp (IST)**: `2026-12-31 13:08:00 IST`
- **Commit Message**: `ci(android): add GitHub Actions workflow to build downloadable release APK`

### Progression Summary
Added `.github/workflows/build-apk.yml` so GitHub Actions builds the release APK in the cloud automatically on every push to `Source-Code/`.
Runs `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` on Ubuntu with Java 17 and Flutter stable.
Uploads the compiled APK as the downloadable `AntenatalVault-1.0.0-apk` artifact (14-day retention).

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [c3a6c53] - 2026-12-31 13:06:00 IST

- **Progression**: `a4b1f54` --> `2c40125` --> `c3a6c53`
- **Old Commit Hash**: `a4b1f54`
- **New Commit Hash**: `c3a6c53`
- **Timestamp (IST)**: `2026-12-31 13:06:00 IST`
- **Commit Message**: `fix(tests): fix RadialGradient, use publishableKey, and update animation tests`

### Progression Summary
Fixed `RadialGradient` parameter error in `lib/widgets/baby_growth_widget.dart` by switching to `LinearGradient`.
Replaced deprecated `anonKey:` with `publishableKey:` in `lib/main.dart` for zero analyzer issues.
Updated `test/widget_test.dart` to use `pump(Duration)` for continuous cat/baby animations and `scrollUntilVisible` for the `OnboardingScreen` list.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [a4b1f54] - 2026-12-31 13:03:00 IST

- **Progression**: `b75dc37` --> `3df2e57` --> `a4b1f54`
- **Old Commit Hash**: `b75dc37`
- **New Commit Hash**: `a4b1f54`
- **Timestamp (IST)**: `2026-12-31 13:03:00 IST`
- **Commit Message**: `chore(android): add INTERNET permission and set AntenatalVault applicationId`

### Progression Summary
Added `<uses-permission android:name="android.permission.INTERNET" />` to `AndroidManifest.xml` so release APKs can reach Supabase Auth and Postgres.
Updated `applicationId` in `android/app/build.gradle.kts` to `com.antenatalvault.app` while keeping `android:label="AntenatalVault"`.
Verified `pubspec.yaml`, signing config, and Gradle setup for release APK generation.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [b75dc37] - 2026-12-31 13:01:30 IST

- **Progression**: `1049b77` --> `cb7c6c2` --> `b75dc37`
- **Old Commit Hash**: `1049b77`
- **New Commit Hash**: `b75dc37`
- **Timestamp (IST)**: `2026-12-31 13:01:30 IST`
- **Commit Message**: `feat(home): add baby details form and growing baby glass illustration on Home`

### Progression Summary
Added `baby_nickname` and `baby_count` columns to Supabase `public.pregnancy_profiles` via migration `add_baby_details_to_profiles`.
Created `lib/widgets/baby_growth_widget.dart` (`BabyGrowthIllustration`), a soft pure-Flutter vector illustration of a growing sleeping baby inside a frosted-glass progress orb (supports Twins/Triplets too).
Added **Baby Details** (`Baby Nickname / Name` and `Single / Twins / Triplets`) to `OnboardingScreen` and `VaultScreen` profile editing.
Upgraded the `HomeScreen` hero card with the growing baby illustration on the left alongside week, trimester, baby name, days left, EDD, size comparison, and progress bar.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [1049b77] - 2026-12-31 12:44:30 IST

- **Progression**: `ecc0a96` --> `fc5b5c7` --> `1049b77`
- **Old Commit Hash**: `ecc0a96`
- **New Commit Hash**: `1049b77`
- **Timestamp (IST)**: `2026-12-31 12:44:30 IST`
- **Commit Message**: `feat(mascot): add peeking Mochi cat gliding above active bottom nav tab`

### Progression Summary
Added `PeekingNavCat` in `lib/widgets/cute_cat.dart` with pointed rosy ears, soft blinking eyes, blushing cheeks, and tiny paws resting on the top rim.
Mounted it inside `GlassBottomBar` (`lib/widgets/glass_widgets.dart`) using `AnimatedAlign` (`Curves.easeOutBack`, `340ms`).
Mochi smoothly glides directly above whichever tab is clicked or selected (`Home`, `Visits`, `Tests`, `Alerts`, or `Vault`).

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [ecc0a96] - 2026-12-31 12:39:00 IST

- **Progression**: `1f59c99` --> `cb2f288` --> `ecc0a96`
- **Old Commit Hash**: `1f59c99`
- **New Commit Hash**: `ecc0a96`
- **Timestamp (IST)**: `2026-12-31 12:39:00 IST`
- **Commit Message**: `chore(data): remove all pre-filled demo user data and start checklists clean`

### Progression Summary
Removed all fake/demo user records (`Ananya Sharma`, `Dr. Meera Nair`, sample phone numbers, fake vitals, fake lab results, and pre-checked items) from `DefaultAntenatalData`.
Kept clean WHO-aligned visit, test, supplement, and hospital bag checklist templates starting empty/unchecked, with reminders and vitals starting blank.
Updated Guest fallback name to `Guest Mom`, greeting fallback to `Mama`, and renamed Reset button to `Reset checklist progress`.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [1f59c99] - 2026-12-31 12:37:30 IST

- **Progression**: `f6138f8` --> `004137f` --> `1f59c99`
- **Old Commit Hash**: `f6138f8`
- **New Commit Hash**: `1f59c99`
- **Timestamp (IST)**: `2026-12-31 12:37:30 IST`
- **Commit Message**: `fix(auth): show onboarding details form strictly after account creation`

### Progression Summary
Updated `AuthScreen.onAuthenticated` to pass `isNewAccount` so Guest mode goes directly into the Home dashboard.
Updated `app.dart` so `OnboardingScreen` (mother, blood group, husband/partner, doctor, clinic, emergency contact) opens right after **Sign Up** or first-time Supabase login without a completed profile.
Updated `test/widget_test.dart` to test `OnboardingScreen` directly.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [f6138f8] - 2026-12-31 12:34:00 IST

- **Progression**: `d28d048` --> `56ecdae` --> `f6138f8`
- **Old Commit Hash**: `d28d048`
- **New Commit Hash**: `f6138f8`
- **Timestamp (IST)**: `2026-12-31 12:34:00 IST`
- **Commit Message**: `feat(mascot): add cute walking cat loader, login cat, and encouraging pop-ups`

### Progression Summary
Added `lib/widgets/cute_cat.dart` featuring pure-Flutter vector-drawn `CuteCatMascot`, `WalkingCatLoader` (with swinging paws & fading paw prints), and interactive `CatComfortBanner`.
Added Mochi the Care Cat to the **Sign In / Sign Up** screen (`AuthScreen`), the startup **GlassLoadingView** (walking cat animation), and the **Reminder Pop-Up Dialog**.
Added the tappable encouraging cat message banner on `HomeScreen` to cycle through comforting pregnancy tips.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [d28d048] - 2026-12-31 12:32:00 IST

- **Progression**: `a7875e2` --> `3677111` --> `d28d048`
- **Old Commit Hash**: `a7875e2`
- **New Commit Hash**: `d28d048`
- **Timestamp (IST)**: `2026-12-31 12:32:00 IST`
- **Commit Message**: `feat(account): add Log Out confirmation and Delete Account after birth`

### Progression Summary
Added `clearAllLocalData()` in `VaultStorage` and `deleteAllUserData()` in `VaultController` to delete a user's records across local storage and all 8 Supabase tables.
Added confirmation dialogs for both **Log Out** and **Delete Account & Data** inside `VaultScreen` for privacy after baby birth.
Wired `_handleDeleteAccount()` in `app.dart` to purge user data, sign out cleanly, and return to the Sign In / Sign Up screen.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [a7875e2] - 2026-12-31 12:26:00 IST

- **Progression**: `a093c27` --> `3870a22` --> `a7875e2`
- **Old Commit Hash**: `a093c27`
- **New Commit Hash**: `a7875e2`
- **Timestamp (IST)**: `2026-12-31 12:26:00 IST`
- **Commit Message**: `feat(onboarding): collect mother, partner, doctor details and add reminder pop-up`

### Progression Summary
Extended Supabase `public.pregnancy_profiles` via migration `add_family_contact_fields_to_profiles` (`account_email`, `mother_phone`, `husband_name`, `husband_phone`, `onboarding_completed`).
Updated `PregnancyProfile` and `VaultController` to save locally and upsert/pull directly from Supabase Postgres for signed-in accounts.
Added the frosted-glass `OnboardingScreen` collecting mother, blood group, LMP, husband/partner name & phone, emergency contact, doctor, clinic, and account email.
Added the frosted-glass `showReminderPopupDialog` shown for missed/due alerts after login, plus a Preview Reminder Pop-Up button in Alerts and updated tests.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [a093c27] - 2026-12-31 12:15:30 IST

- **Progression**: `51988bf` --> `6db5311` --> `a093c27`
- **Old Commit Hash**: `51988bf`
- **New Commit Hash**: `a093c27`
- **Timestamp (IST)**: `2026-12-31 12:15:30 IST`
- **Commit Message**: `feat(supabase): connect antenatalvault project, schema/RLS, and Auth`

### Progression Summary
Created the new Supabase project `antenatalvault` (`tyfemhnhvsvfjoeyaowh`) in `ap-south-1` (Mumbai).
Applied migration `create_antenatalvault_schema` creating 8 tables with strict per-user RLS policies and zero security advisor lints.
Added `supabase_flutter` to `pubspec.yaml`, created `lib/core/supabase_config.dart` (URL + publishable key only), and initialized Supabase in `main.dart`.
Switched `AuthService` to real Supabase Sign Up / Sign In / Sign Out while keeping offline Guest mode intact.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [51988bf] - 2026-12-31 12:10:00 IST

- **Progression**: `04164ee` --> `eadc391` --> `51988bf`
- **Old Commit Hash**: `04164ee`
- **New Commit Hash**: `51988bf`
- **Timestamp (IST)**: `2026-12-31 12:10:00 IST`
- **Commit Message**: `feat(auth): add glass Sign In/Sign Up flow, richer glass UI, and calm reveals`

### Progression Summary
Added a Supabase-ready `AuthService` (`AuthUser`, `AuthResult`, signIn, signUp, continueAsGuest, signOut) backed locally by `shared_preferences`.
Built a matching glassmorphism `AuthScreen` at app startup with animated Sign In / Sign Up tabs, validation, show/hide password, and Guest mode.
Deepened glass translucency/blur (`sigma: 24`) with crisper specular rim borders and added subtle `GlassReveal` entrance animations.
Added Sign Out and account display in `VaultScreen` plus widget tests covering both the auth gate and authenticated 5-tab shell.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [04164ee] - 2026-12-31 12:02:15 IST

- **Progression**: `0f59ada` --> `a41918c` --> `04164ee`
- **Old Commit Hash**: `0f59ada`
- **New Commit Hash**: `04164ee`
- **Timestamp (IST)**: `2026-12-31 12:02:15 IST`
- **Commit Message**: `fix(lint): resolve dangling library doc comment in antenatal_models.dart`

### Progression Summary
Verified AntenatalVault with Flutter 3.50.4 / Dart 3.14.4 (`flutter pub get` succeeded, all 3 tests passed).
Fixed the single `dangling_library_doc_comments` analyzer info at line 1 of `Source-Code/lib/models/antenatal_models.dart`.
Zero errors and zero warnings across all app screens, models, calculator, and state controller.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [0f59ada] - 2026-12-31 11:51:00 IST

- **Progression**: `a95a8d8` --> `0f59ada`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `0f59ada`
- **Timestamp (IST)**: `2026-12-31 11:51:00 IST`
- **Commit Message**: `feat(ui): build AntenatalVault glass UI, extras, animations, and avatar`

### Progression Summary
Built the offline-first AntenatalVault Flutter app inside `Source-Code/` with a balanced mid-tone Glass UI theme.
Added pregnancy week/EDD calculator, 10-visit antenatal schedule, 12-item test checklist, and smart-sync reminders.
Added daily supplements tracker, hospital bag checklist, vitals log, kick counter, danger signs guide, and appointment summary export.
Upgraded frosted blur sheen, added top-right user initials avatar button, startup glass loading animation, and smooth tab transitions.

### Keylogger Report
A session log file exists at `setup/keylogger/Windows/logs/2026-12-31__11-12-49.log`.
In line with repository privacy guidance, its contents were not read or committed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
