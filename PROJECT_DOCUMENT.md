# ZemenGo project document (living)

> **Read this file before changing anything.** It is the project brain: what exists,
> which tools are used, what stage the work is at, why decisions were made, what has
> been verified, what is still risky, and what a new developer or AI agent should do
> next. It is not a replacement for the code or for the system contract in
> [PROJECT_GUIDE.md](PROJECT_GUIDE.md).
>
> **Last updated:** 2 December 2026
> **Repository:** `D:\SMS\RideApp`
> **Branch:** `main`
> **Current phase:** three independent local demos are feature-complete for the
> presentation; automated checks are green for both Flutter apps; the owner still
> performs the final emulator walkthrough. There is no backend.

**Contents:** [0. Maintenance protocol](#0-how-to-use-and-maintain-this-document) ·
[1. Current snapshot](#1-current-snapshot) · [2. What the system is](#2-what-the-system-is) ·
[3. Repository map](#3-repository-map) · [4. Tools and environment](#4-tools-and-environment) ·
[5. Product contracts](#5-product-contracts-that-must-not-be-broken) ·
[6. Fixtures and numbers](#6-demo-fixtures-and-expected-numbers) ·
[7. Architecture](#7-architecture-and-data-flow) · [8. Decision records](#8-decision-records) ·
[9. Work log](#9-work-log-newest-first) · [10. Verification](#10-verification-log) ·
[11. Traps](#11-known-issues-traps-and-historical-artifacts) ·
[12. Next work](#12-next-recommended-work) · [13. Entry template](#13-work-log-entry-template) ·
[14. Glossary](#14-glossary)

---

## 0. How to use and maintain this document

### Read order

0. If you are an AI agent, start at [AGENTS.md](AGENTS.md); it points here.
1. **This file** — current state, history, decisions, traps, next steps.
2. [PROJECT_GUIDE.md](PROJECT_GUIDE.md) — canonical vocabulary, flows, money rules and
   non-negotiable system contracts.
3. The app-specific README:
   [ZemenApp/README.md](ZemenApp/README.md),
   [ZemenPro/README.md](ZemenPro/README.md),
   [AdminWebsite/README.md](AdminWebsite/README.md).
4. The code. Start with the stores and domain models listed in section 3.

If this document and the code disagree, **the code plus `PROJECT_GUIDE.md` win** — then
fix this document as part of the same change.

### Update protocol (mandatory after every change or turn)

1. Change `Last updated` at the top.
2. Update **Current snapshot** if the stage, verification status or app versions change.
3. Prepend a new entry to the **Work log** (newest first). Do not delete or rewrite old
   entries; correct history with a new entry.
4. Add a **Decision record** when a contract, flow, fixture, accounting rule or scope
   changes. State the decision, why it was made, what was rejected and the consequence.
5. Update the **Verification log** with the exact commands and results.
6. Update **Known issues / traps** and **Next recommended work**.
7. If behavior, vocabulary, fixtures or money rules changed, also update
   `PROJECT_GUIDE.md` and the affected app README.
8. Keep file paths and class names exact so a new agent can jump straight to the code.

### Definition of done for a code change

- `flutter analyze --no-pub` is clean in every affected Flutter app.
- `flutter test --no-pub` passes in every affected Flutter app.
- New behavior has a store/widget test where practical.
- Demo copy, fixtures, READMEs and this document match the new behavior.
- No real backend, real payment, real GPS or real document storage was introduced.

---

## 1. Current snapshot

| App | Folder | Platform | Audience | Status |
| --- | --- | --- | --- | --- |
| **ZemenGo** | `ZemenApp/` | Flutter, Android package `com.zemengo.ride_app`, version `1.0.0+4` | Customers | Feature-complete local demo: rides, food, package preview, Cash/Chapa, history, profile. |
| **Zemen Pro** | `ZemenPro/` | Flutter, Android package `com.zemengo.pro`, version `1.0.0+1` | Drivers and restaurants | Feature-complete local partner demo with two workspaces, onboarding and simulated work. |
| **Zemen Admin** | `AdminWebsite/` | Vite + React 19 + TypeScript, local browser app on port `5173` | ZemenGo staff | Implemented local admin demo and vocabulary reference; dependencies/build are currently absent from this checkout (see section 11). |

**What is real:** UI, navigation, local persistence, seeded data, money arithmetic,
application/document state machines, Gebeta map tiles and routing.

**What is simulated:** dispatch, the other side of the marketplace, driver/courier
movement, payments, document uploads, review decisions, SMS/OTP delivery and all
cross-app data sharing.

**Presentation target:** Monday 30 November 2026 has passed. The apps are now in
post-presentation stabilization. The owner runs the emulator verification; this
document does not claim that the final physical-device/emulator walkthrough is complete.

### Automated verification at the time of writing

| Check | Result |
| --- | --- |
| `ZemenPro`: `flutter analyze --no-pub` | No issues |
| `ZemenPro`: `flutter test --no-pub` | 14/14 passed |
| `ZemenApp`: `flutter analyze --no-pub` | No issues |
| `ZemenApp`: `flutter test --no-pub` | 37/37 passed |
| `AdminWebsite`: `npm test` | Not rerun here: `node_modules` was missing and `npm install` failed with `ECONNRESET`. The previous handoff records 25/25 domain tests passing. |

---

## 2. What the system is

ZemenGo is an Ethiopian super-app demo made of **three separate front ends** that share
one product language but **no shared backend or live data**.

- **ZemenApp** is the customer app. A customer books a ride, orders food, previews a
  package delivery, pays with Cash or Chapa and follows a simulated trip.
- **Zemen Pro** is one partner app with two workspaces:
  - **Driver:** car, motorbike or bicycle. Car partners receive rides, food and package
    jobs. Motorbike and bicycle partners receive only food and package jobs.
  - **Restaurant:** incoming orders, menu management, availability, opening hours and a
    weekly earnings statement. No branches, settlements or payout execution.
- **AdminWebsite** is the staff console. It is the canonical source for vocabulary and
  accounting rules and demonstrates application review, trips, orders, commissions,
  payouts, refunds and support with its own local dataset.

Each app stores its own state on the device. A demo control on one side simulates the
missing side; nothing is sent over a network. This isolation is deliberate: each app must
be presentable on its own without a server, account or second device.

---

## 3. Repository map

```text
D:\SMS\RideApp\
├─ README.md                     Root orientation and app links
├─ AGENTS.md                     Entry point that points AI agents at the living docs
├─ PROJECT_GUIDE.md              Canonical system contract (vocabulary, flows, rules)
├─ PROJECT_DOCUMENT.md           This living project journal
├─ .github/                      Repository automation/metadata (not app runtime)
├─ ZemenApp/                     Flutter customer app
│  ├─ lib/main.dart              App bootstrap, stores, splash/session routing
│  ├─ lib/core/models/           Ride/trip and food/customer domain types
│  ├─ lib/core/state/            DemoStore, FoodStore (ChangeNotifier + SharedPreferences)
│  ├─ lib/core/services/         Gebeta Maps client
│  ├─ lib/screens/               Onboarding, home, ride, food, delivery, history, profile
│  ├─ lib/widgets/               Map, brand, polished components
│  ├─ test/                      Store and widget tests
│  └─ README.md                  Customer app run/reset/demo script
├─ ZemenPro/                     Flutter partner app
│  ├─ lib/main.dart              Splash, workspace chooser, ProScope, application guard
│  ├─ lib/core/models/pro_models.dart
│  │                             Domain types, seed fixtures, money/date helpers,
│  │                             service matrix, initials
│  ├─ lib/core/state/pro_store.dart
│  │                             Single source of truth for both workspaces
│  ├─ lib/core/services/         Gebeta Maps client
│  ├─ lib/core/theme/            Royal-blue + emerald Pro theme
│  ├─ lib/screens/driver/        Home, offer, job flow, jobs, earnings, profile
│  ├─ lib/screens/restaurant/    Orders, menu, store, earnings, profile
│  ├─ lib/screens/onboarding/    Pro splash, 3-slide carousel, phone/OTP/profile setup,
│  │                             application wizard, uploads, status/review
│  ├─ lib/widgets/               Pro UI kit, logo, Gebeta map wrapper, artwork
│  ├─ test/                      Store and widget tests
│  └─ README.md                  Partner app run/reset/demo script
└─ AdminWebsite/                 Vite/React/TypeScript staff demo
   ├─ src/domain/model.ts        Canonical records/statuses
   ├─ src/domain/engine.ts       Canonical rules and accounting
   ├─ src/domain/seed.ts         Admin sample dataset
   ├─ src/domain/domain.test.ts  25 domain tests (documented)
   ├─ src/                       UI, views, local IndexedDB persistence
   ├─ Start-Admin.cmd            Presentation launcher
   └─ README.md                  Admin run/reset/integration boundaries
```

### Highest-value files for a new agent

| If you need to change... | Open first |
| --- | --- |
| Partner money, job/order transitions, applications, reset | `ZemenPro/lib/core/state/pro_store.dart` |
| Partner vocabulary, seed jobs/orders/ledger, service matrix | `ZemenPro/lib/core/models/pro_models.dart` |
| Partner entry, chooser, application overwrite guard | `ZemenPro/lib/main.dart` |
| Driver job UI and OTP/cash confirmation | `ZemenPro/lib/screens/driver/job_flow_screen.dart` |
| Restaurant order board and stage actions | `ZemenPro/lib/screens/restaurant/restaurant_orders.dart` |
| Customer ride lifecycle/payment updates | `ZemenApp/lib/core/state/demo_store.dart`, `ZemenApp/lib/core/models/demo_trip.dart` |
| Customer food cart/orders/reset | `ZemenApp/lib/core/state/food_store.dart` |
| Admin accounting contract | `AdminWebsite/src/domain/engine.ts`, `AdminWebsite/src/domain/model.ts` |

---

## 4. Tools and environment

### Verified on this machine (1 December 2026)

| Tool | Version / location |
| --- | --- |
| OS | Windows, PowerShell |
| Flutter | `3.35.4` stable, framework revision `d693b4b9db` |
| Dart | `3.9.2` |
| Node.js | `v22.13.0` |
| npm | `10.9.2` |
| Android SDK | `D:\Android\Sdk` (requires `ANDROID_HOME` / `ANDROID_SDK_ROOT` for builds) |
| Git branch | `main`; latest commits `a19a6f0`, `eb7967c`, `dc395de`, `c939173` |

### Flutter dependencies

- Both apps: `shared_preferences 2.5.5`, `gebeta_gl ^0.22.4`, `http ^1.6.0`,
  `package_info_plus 8.3.1`, `flutter_lints ^5.0.0`.
- ZemenApp also uses `google_fonts ^8.1.0`.
- Zemen Pro declares the branding, vehicle, food, service, place and people asset folders.
- State is `ChangeNotifier` + `SharedPreferences`; there is no database, server or auth
  service.

### Admin stack

- React `19.2.0`, React DOM `19.2.0`, Vite `^6.3.0`, TypeScript `^5.9.0`,
  MapLibre GL `^5.0.0`, Lucide icons, `tsx` for tests.
- Local persistence is browser IndexedDB; the map key lives in ignored
  `.env.local` (`VITE_...`-style; see `.env.example`).
- The launcher serves the compiled `dist/` build on `http://127.0.0.1:5173/`.

### Commands

```powershell
# Customer app
cd D:\SMS\RideApp\ZemenApp
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run

# Partner app
cd D:\SMS\RideApp\ZemenPro
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run

# Partner debug APK (slow; previous build took about 36 minutes)
flutter build apk --debug
# Release build needs the map key:
flutter build apk --release --dart-define=GEBETA_API_KEY=YOUR_KEY

# Admin website
cd D:\SMS\RideApp\AdminWebsite
npm.cmd ci        # requires internet the first time
npm.cmd run dev   # http://127.0.0.1:5173/
npm.cmd test
npm.cmd run build
# or double-click Start-Admin.cmd
```

### Environment caveats

- `flutter test` without `--no-pub` failed once in Zemen Pro with
  `Failed host lookup: 'pub.dev'`. Use `--no-pub` when dependencies are already resolved.
- PowerShell may report exit code 1 for a ZemenApp test run even when the output ends
  with "All tests passed!"; trust the test summary, then re-check with `$LASTEXITCODE` if
  automating.
- Admin `node_modules` and `dist` are not present in this checkout. `npm install` failed
  with `ECONNRESET` and `npm ci --offline` could not find `maplibre-gl`. The admin app
  therefore cannot run here until dependencies are restored with working network.
- Gebeta needs network access and a valid key for tiles/routing. The service has a
  key fallback plus a retry/error UI; the demo must still explain the map if offline.
- Do not rebuild APKs unless the owner asks. The verified artifacts and emulator check
  are the owner's responsibility; previous builds are expensive.

---

## 5. Product contracts that must not be broken

These are summarized here for fast orientation. `PROJECT_GUIDE.md` is authoritative.

### 5.1 Ride lifecycle (7 states)

`Requested -> Assigned -> Accepted -> Arrived -> In progress -> Completed | Cancelled`

ZemenApp uses all seven states; Zemen Pro's driver job uses offered/accepted/arrived/
in-progress/completed/cancelled and must remain compatible in meaning. Do not add a
parallel vocabulary.

### 5.2 Food lifecycle (6 stages + cancellation)

`Submitted -> Accepted -> Preparing -> Ready -> Collected -> Delivered`

**Cancelled** is separate and only allowed before preparation. ZemenApp, Zemen Pro and
AdminWebsite must use these exact stage names. Zemen Pro exposes restaurant stage actions
and a demo courier advance so one device can reach Delivered.

### 5.3 Package and food codes

Both are **4-digit** codes but are separate flows. Package jobs confirm the recipient
code; food jobs confirm the delivery code. Never merge them into one generic OTP screen
without preserving the distinction.

### 5.4 Payments

Only **Cash** and **Chapa** exist everywhere. Telebirr was removed from live UI/code.
Payments are simulated; no gateway or money movement exists. Saved legacy orders that
contain an unknown method normalize to Cash (`DemoTrip.fromJson`, `FoodOrder.fromJson`).

### 5.5 Money

- Store and display **whole Ethiopian birr**, never santim integers.
- Format as `ETB 1,234` (or `1,234 ETB` where a layout reads naturally).
- Driver: ETB 505 prepaid credit, 15% commission.
- **Cash job:** driver collects the fare; commission is deducted from prepaid credit.
- **Chapa job:** ZemenGo collects the fare; commission is withheld from the payout, so
  the driver receives `fare - commission` as payable. Do **not** also deduct commission
  from prepaid credit.
- Restaurant statement: gross food sales, ZemenGo commission and net earnings. The
  restaurant ledger's `restaurant` entries already store net; `commission` entries are
  informational negative values.
- No branches, settlements, payout execution or refunds in Zemen Pro.

### 5.6 Driver service matrix

| Vehicle | Rides | Food | Packages |
| --- | --- | --- | --- |
| Car | Yes | Yes | Yes |
| Motorbike | No | Yes | Yes |
| Bicycle | No | Yes | Yes |

Enforced in `VehicleKindX.services` and by `ProStore.simulateIncoming`. Bike/motorbike
partners must never receive a ride offer.

### 5.7 Partner application status

`Draft -> Submitted -> Second review -> Approved | Corrections needed | Rejected`

Documents: `Valid | Missing | Expired | Review`. Submission requires every required
document to be valid. Corrections reopen the wizard for update/resubmit; a decided
application cannot be silently reopened.

### 5.8 Restaurant scope

Orders, menu CRUD/availability, open state, auto-accept, prep time, opening hours, weekly
earnings statement, profile/documents. Nothing else. Branches, settlements and payout
execution stay in admin scope.

### 5.9 Brand and packages

- Product: **Zemen Pro**; Android application ID `com.zemengo.pro`.
- Royal-blue ZemenGo base with emerald “PRO” accent; shared ZemenGo logo and imagery.
- Customer app: `com.zemengo.ride_app`; keep the two packages distinct.

### 5.10 Demo honesty

Every simulated thing must be labelled: request offers, courier movement, payments,
document uploads, admin review and GPS. Never claim a live integration that does not exist.

---

## 6. Demo fixtures and expected numbers

Fixtures live in `ZemenPro/lib/core/models/pro_models.dart` (and separate customer/admin
seed files). They are front-end mocks, aligned by convention with the admin seed when the
story needs the same person or place.

| Entity | Value |
| --- | --- |
| Driver | `DRV-009` Bereket Mekonnen, car, approved, `AA 42009`, Toyota Vitz 2018, silver |
| Driver credit / commission | ETB 505 / 15% |
| Restaurant | `RES-001` Kategna Restaurant, approved; owner Dawit Tadesse, Bole Atlas |
| Other food brands | Tomoca Coffee, Savor Addis, Addis Kitchen |
| Admin driver range | `DRV-001` onwards |
| Admin restaurant range | `RES-1` onwards; Zemen Pro displays `RES-001` |

### Seeded driver ledger

| Entry | Amount | Account |
| --- | --- | --- |
| Opening prepaid credit `LED-001` | +505 | none (credit metadata) |
| Cash collected `ZG-24001` | +185 | collection |
| Commission `ZG-24001` | -28 | commission |
| Chapa earning `FOOD-24002` (net) | +50 | payable |
| Commission `FOOD-24002` | -9 | commission |
| Cash collected `PKG-24003` | +165 | collection |
| Commission `PKG-24003` | -25 | commission |
| Chapa earning `ZG-24004` (net) | +205 | payable |
| Commission `ZG-24004` | -36 | commission |

Totals across the seed: **payable ETB 255** (50 + 205), **net job earnings ETB 552**
(157 + 50 + 140 + 205), **commission ETB 98**. Cash commission would have reduced credit
in a live session; the seeded profile intentionally keeps credit at **505** as a
presentation starting balance. The ledger is a list of informational entries, not a
running account balance; UI totals sum specific `account` values.

`topUp()` adds a ledger entry with **no account** and increases `driver.creditBirr`
directly, so top-ups never change `payableBirr`.

### Seeded restaurant ledger

| Entry | Amount | Account |
| --- | --- | --- |
| `RLED-001` Order `FOOD-1004` Chapa (net) | +552 | restaurant |
| `RLED-002` Commission `FOOD-1004` | -98 | commission |
| `RLED-003` Order `FOOD-1005` Cash (net) | +357 | restaurant |
| `RLED-004` Commission `FOOD-1005` | -63 | commission |
| `RLED-005` Order `FOOD-0997` Cash (net) | +646 | restaurant |
| `RLED-006` Commission `FOOD-0997` | -114 | commission |

Across all entries: **net ETB 1,555**, **commission ETB 275**, **gross ETB 1,830**.
The screen filters by the current Monday-to-today week, so visible totals change with the
weekday on which the seed is created. Do not hardcode 1,555 as the always-visible value.

### Seed timing note

Seed jobs/orders/ledger dates are relative to `DateTime.now()`:

- newest driver jobs (`ZG-24001`, `FOOD-24002`) are 2–5 hours old (today), while `PKG-24003`
  and `ZG-24004` are 1–2 days old;
- restaurant orders are minutes to 1 day old;
- restaurant ledger entries are 2 hours to 2 days old;
- opening credit is 6 days old.

Because `ZG-24001` and `FOOD-24002` fall within today, the driver's “today net” (`ETB 207`)
and “week net” show non-zero presentation activity immediately on startup regardless of the
weekday, while preserving opening credit (`505`), Chapa payable (`255`) and commission (`98`).

### Application demo is separate from profiles

`startApplication` creates a standalone `PartnerApplication`; submitting it never changes
the seeded approved driver/restaurant profile. The chooser therefore always keeps both
workspaces available for the demo.

---

## 7. Architecture and data flow

### Zemen Pro

```text
main()
  └─ ProStore.instance.init()
       └─ ProScope (InheritedNotifier)
            └─ MaterialApp
                 └─ ProSplashScreen (2.6 s, radial rings)
                      ├─ (if not signed in) ProOnboardingScreen (3 slides)
                      └─ RoleChooserScreen (Driver + Car/Motorbike/Bicycle | Restaurant | New application)
                           ├─ (if not signed in) ProPhoneLoginScreen -> ProOtpScreen (8429) -> ProProfileSetupScreen
                           ├─ Driver → DriverShell (Home, Jobs, Earnings, Profile)
                           ├─ Restaurant → RestaurantShell (Orders, Menu, Store, Earnings, Profile)
                           └─ New application → ApplicationFlow / ApplicationStatus
```

- `ProStore` is the single state owner for both workspaces. Screens call store methods;
  there is no per-screen persistence.
- Persistence keys are versioned: `zemenpro.driver.v1`, `zemenpro.restaurant.v1`,
  `zemenpro.jobs.v1`, `zemenpro.orders.v1`, `zemenpro.ledger.v1`,
  `zemenpro.restaurantLedger.v1`, `zemenpro.application.v1`, `zemenpro.role.v1`,
  `zemenpro.signedIn.v1`, `zemenpro.sessionPhone.v1`, `zemenpro.seeded.v1`.
- `_seedFresh()` is the canonical first-run/reset state. `resetAll()` clears this app's
  SharedPreferences, reseeds both workspaces, sets `signedIn = false` and restarts from
  `ProOnboardingScreen`. `signOut()` sets `signedIn = false` and returns to `RoleChooserScreen`.
- `_commit()` notifies listeners then persists. Job and order transitions update the
  state, ledger/credit and job count in one place.
- The workspace chooser does not auto-resume the last role; it always shows both cards.
  `lastRole` is stored for context but the user chooses explicitly each launch.
- The application overwrite guard lives in `main.dart` `_apply`:
  - an editable same-role application continues;
  - an in-review same-role application opens its status and cannot be replaced;
  - an editable/rejected application for the other role prompts before replacement.
- Simulated offers: `ProStore.simulateIncoming` chooses from the driver's allowed service
  set, generates deterministic customer/route data, and pushes `OfferScreen`. The offer
  expires after 30 seconds and declines the job. Home blocks simulation when the partner
  is offline, has an active job, or is blocked by status/documents/credit.
- Driver completion: cash asks for collection confirmation; food/package require the
  correct 4-digit code. Completion writes the receipt/ledger and updates credit,
  earnings and trips.
- Restaurant: `simulateOrder` requires at least one available menu item. Stage actions
  advance the shared lifecycle; the demo courier control can take it through
  Collected/Delivered on the same device.

### ZemenApp

- `DemoStore` (`zemengo.customer.demo.v1`) owns profile, session, saved places, reports
  and rides. Demo OTP is **8429**.
- `FoodStore` (`zemengo.food.demo.v1`) owns cart, restaurant/cart metadata, orders,
  favourites, address and preference. It normalizes unknown saved methods to Cash.
- `main()` initializes both stores before the app; damaged storage is tolerated and
  surfaced as a storage warning rather than a crash.
- Reset from Profile -> Settings clears both stores (rides, food orders/cart, saved
  places, reports, preferences) and returns to phone login.
- Ride lifecycle is simulated in `RideFlowScreen`; payment can change only while the ride
  is active (`DemoStore.updatePaymentMethod`). Receipts, history and resume behavior use
  the same `DemoTrip` record.

### AdminWebsite

- `src/domain/model.ts`, `engine.ts` and `seed.ts` are the canonical reference for
  vocabulary, permissions and accounting. Its dataset (60 drivers, 800 customers, 1,200
  trips, 12 restaurants, 200 food orders, 100 package deliveries) lives in browser
  IndexedDB, not in the Flutter apps.
- It does not receive live records from ZemenApp/Zemen Pro. Cross-app consistency is by
  convention only (`DRV-...`, `RES-...`, Kategna/Tomoca, Cash/Chapa).
- `Start-Admin.cmd` serves the compiled build; after source changes run
  `npm.cmd run build`.

### Maps

Gebeta supplies live tiles and route geometry in both Flutter apps. The driver/courier
marker is moved by simulated progress, not GPS. The map widget keeps a retry/error state
so an offline presentation can explain the failure without crashing.

---

## 8. Decision records

Each record explains **why** the current shape exists. Treat the “Do not regress” line as
a review checklist item.

### D-001 — Three independent front ends, no shared backend

- **Decision:** ZemenApp, Zemen Pro and AdminWebsite each keep their own local data and
  simulate the other side.
- **Why:** The demo must run without a server, accounts, payment credentials or a second
  device. A fake “backend” would add failure modes without proving anything.
- **Consequence:** No live sync; IDs and fixtures are aligned manually. Every cross-side
  action is an explicit demo control.
- **Do not regress:** Do not add network calls for state, auth or dispatch “to make it
  realistic” without an owner decision and a migration plan.

### D-002 — Rename `CustomerApp` to `ZemenApp`

- **Decision:** The customer folder/repo path is now `ZemenApp`.
- **Why:** The product is ZemenGo; “CustomerApp” was a generic working name and made
  cross-app docs ambiguous.
- **Consequence:** Docs and scripts refer to ZemenApp; Git records the rename. Some old
  historical docs still use the old name.
- **Do not regress:** Do not recreate `CustomerApp/`.

### D-003 — One partner app, two workspaces

- **Decision:** Zemen Pro contains both driver and restaurant experiences behind a
  workspace chooser.
- **Why:** The owner asked for one partner product with distinct permissions and
  navigation, not two separate installs.
- **Consequence:** Shared theme/onboarding/UI kit; separate shells and stores inside the
  same `ProStore`. Product name is Zemen Pro; package `com.zemengo.pro`.
- **Do not regress:** Keep driver and restaurant navigation/permissions separate even
  though they share a binary.

### D-004 — Ride lifecycle mirrors the admin’s seven states

- **Decision:** Use Requested, Assigned, Accepted, Arrived, In progress, Completed and
  Cancelled exactly.
- **Why:** The admin website is the contract; divergent ride words would make the demo
  story inconsistent.
- **Consequence:** ZemenApp animates matching through four states before manual start and
  finish. Zemen Pro maps these to driver job states without inventing a second lifecycle.
- **Do not regress:** Keep all seven states and valid transitions/tests.

### D-005 — Six food stages plus a separate cancellation

- **Decision:** Submitted, Accepted, Preparing, Ready, Collected, Delivered; Cancelled is
  a separate flag/state only before preparation.
- **Why:** Customer, restaurant and admin must describe the same order identically.
- **Consequence:** Zemen Pro exposes stage actions plus a demo courier advance; customer
  food details show the same tracker.
- **Do not regress:** Do not add “On the way” or other synonyms as stages.

### D-006 — Cash and Chapa only

- **Decision:** Remove Telebirr and every other method from live UI and copy.
- **Why:** The owner standardized on Cash or Chapa everywhere; extra methods expanded the
  demo surface and confused the payment story.
- **Consequence:** Payment pickers, previews, receipts and tests only know Cash/Chapa.
  Unknown legacy stored values normalize to Cash.
- **Do not regress:** Do not reintroduce Telebirr or add a third method.

### D-007 — Store and display whole birr

- **Decision:** All money is integer birr, formatted as `ETB 1,234`.
- **Why:** Santim integers made the demo harder to read and added irrelevant precision.
- **Consequence:** Fares, commissions, credit, ledger and statements are whole birr;
  rounding uses `.round()` where a percentage produces a fraction.
- **Do not regress:** Do not introduce santim fields or divide by 100 in UI.

### D-008 — Commission accounting differs for cash and Chapa

- **Decision:** Cash commission is deducted from prepaid credit. Chapa commission is
  withheld from the payout, and the payable entry stores the **net** earning.
- **Why:** Deducting Chapa commission from credit as well would charge the driver twice;
  the admin engine’s rule is “withhold from payout, not credit.”
- **Consequence:** `completeJob` branches on payment method. Seeded Chapa payables are
  net (50 and 205), and the regression test asserts payable == sum of Chapa job nets.
- **Do not regress:** Never deduct Chapa commission from credit; never store a gross
  Chapa payable and then subtract commission again in the UI.

### D-009 — Surface prepaid credit, commission and ledger in Zemen Pro

- **Decision:** The driver workspace shows available payable, prepaid credit, commission
  this week, today/week net, top-up and ledger entries.
- **Why:** The partner must understand why they can or cannot go online and how money is
  settled, not just see a fare.
- **Consequence:** Credit below ETB 50 blocks online work and forces the driver offline
  immediately after a cash job drops the balance.
- **Do not regress:** Keep the ETB 50 rule and the cash/Chapa explanation card.

### D-010 — Keep restaurant scope deliberately small

- **Decision:** Orders, menu, availability, hours, earnings statement and profile only.
- **Why:** Branches, settlements and payouts belong to admin; duplicating them would
  create conflicting sources of truth.
- **Consequence:** No branch switcher, payout button or settlement screen in Zemen Pro.
- **Do not regress:** Do not add finance execution without an owner decision.

### D-011 — Demo data is simulated, not shared

- **Decision:** Provide “Simulate incoming request/order” and demo courier/review
  controls instead of a fake live connection.
- **Why:** A single-device presentation needs a reliable way to create the other side’s
  action.
- **Consequence:** The store generates deterministic offers/orders; controls are labelled
  as demo. The restaurant blocks simulation when every dish is paused.
- **Do not regress:** Keep the controls honest and usable offline.

### D-012 — Gebeta for live tiles/routes, simulated movement

- **Decision:** Use Gebeta for map tiles and route geometry; animate the vehicle marker
  locally.
- **Why:** A real basemap makes the demo credible; real GPS is out of scope and unreliable
  indoors.
- **Consequence:** Network/key required for the map; retry UI exists; movement/progress is
  driven by timers or manual advances.
- **Do not regress:** Do not claim live GPS; keep the map failure path graceful.

### D-013 — Fixtures align with the admin seed by convention

- **Decision:** Use `DRV-009` Bereket, `RES-001` Kategna, Tomoca, the same places and
  Cash/Chapa.
- **Why:** The presenter can tell one coherent story across apps even without shared data.
- **Consequence:** Admin uses `RES-1` unpadded; Zemen Pro displays `RES-001`. Treat them
  as the same sequential convention until a real API exists.
- **Do not regress:** Keep identifiers/names consistent when editing fixtures.

### D-014 — Reset restores the full demo and returns to the chooser

- **Decision:** Zemen Pro reset reseeds both workspaces, clears the application and
  returns to the workspace chooser. ZemenApp reset clears both ride and food state.
- **Why:** A presenter must recover from any state quickly without reinstalling.
- **Consequence:** Reset is destructive and confirmed; it does not touch other apps.
- **Do not regress:** Keep reset complete and documented; do not leave stale food/order
  data behind in the customer app.

### D-015 — Guard application replacement

- **Decision:** Continue an editable same-role application, open status for in-review/
  approved same-role applications, block replacing in-review applications, and confirm
  before replacing another role’s editable/rejected application.
- **Why:** A presenter must be able to show the application flow without accidentally
  losing a submitted application or locking the seeded profiles.
- **Consequence:** Guard logic lives in `main.dart` `_apply`; application creation is
  separate from seeded profiles.
- **Do not regress:** Never let a new application overwrite an in-review one silently or
  replace the demo profiles.

### D-016 — Demo review controls mirror a real review

- **Decision:** Submitted -> Second review -> Approve / Request corrections / Reject;
  corrections reopen the wizard; decided applications cannot be silently reopened.
- **Why:** The full application story must be demonstrable on one device.
- **Consequence:** `decideApplication` only accepts decisions from submitted/second-review.
- **Do not regress:** Keep review transitions guarded and status copy accurate.

### D-017 — 4-digit food and package codes, separate flows

- **Decision:** Both are four digits but remain distinct confirmation flows.
- **Why:** They represent different handoffs (customer vs recipient) and should not be
  collapsed into one generic OTP concept.
- **Consequence:** Job UI knows which code to request; tests cover food-code failure.
- **Do not regress:** Do not unify the copy or the validation path without a product
  decision.

### D-018 — Royal-blue ZemenGo + emerald PRO accent

- **Decision:** Reuse the ZemenGo logo/imagery with an emerald partner accent.
- **Why:** Zemen Pro should read as part of the same family while remaining visually
  distinct.
- **Consequence:** `ProColors`, `ProTheme`, launcher icons, splash and Windows runner
  branding are Pro-specific.
- **Do not regress:** Keep the package/label “Zemen Pro” and `com.zemengo.pro`.

### D-019 — ChangeNotifier + SharedPreferences, no database

- **Decision:** Use singleton stores with explicit `commit/save` and versioned local keys.
- **Why:** Small demo state, fast startup, no server or migration infrastructure.
- **Consequence:** Stores own transitions and persistence; damaged JSON falls back to
  seed rather than crashing.
- **Do not regress:** Keep state transitions in stores (not scattered across widgets) and
  version keys when the shape changes.

### D-020 — Assistant codes, owner verifies in the emulator

- **Decision:** The coding agent focuses on source, tests and docs; the owner runs the
  app/emulator and builds APKs when needed.
- **Why:** Emulator/device verification and expensive builds are the owner’s workflow.
- **Consequence:** Do not spend turns on screenshots or APK rebuilds unless asked.
- **Do not regress:** Report test results honestly; do not claim an emulator walkthrough
  that was not performed.

### D-021 — Ledger UI is informational, totals are account-specific

- **Decision:** Show payable, credit, commission and net from account-specific sums; the
  ledger list is not a running balance.
- **Why:** Mixing cash collections, Chapa payables and commission deductions into one
  running total would misrepresent what the partner can withdraw.
- **Consequence:** `payableBirr` sums only `account == 'payable'`; commission is shown as
  negative informational entries; top-ups change credit directly.
- **Do not regress:** Do not turn the ledger into a single running balance without
  redesigning the money model and docs.

### D-022 — Chooser identity comes from the active profiles

- **Decision:** Workspace cards derive avatar initials from `driver.name` and
  `restaurant.name`.
- **Why:** Hardcoded initials drift when fixtures or profiles are edited.
- **Consequence:** `DriverProfile.initials` and `RestaurantProfile.initials` are the
  display source.
- **Do not regress:** Do not reintroduce hardcoded initials in the chooser.

### D-023 — Zemen Pro onboarding, role-first auth, and ZemenApp UI parity

- **Decision:** Align Zemen Pro's splash (`ProSplashScreen`, 2.6 s radial rings), 3-slide
  onboarding (`ProOnboardingScreen`), role/vehicle chooser (`RoleChooserScreen`), phone
  login (`ProPhoneLoginScreen`), OTP (`ProOtpScreen`, 8429), profile setup
  (`ProProfileSetupScreen`), input/card/button theme, and demo notices with `ZemenApp`,
  while keeping emerald `PRO` branding and role-first Car vs Motorbike/Bicycle selection.
- **Why:** Customer, Partner, and Admin demos must look and feel like one cohesive product
  family, and the partner entry flow must show vehicle service differences and profile
  setup before entering the workspace.
- **Consequence:** Signed-out sessions walk the full onboarding + role/vehicle + OTP +
  profile setup flow; signed-in sessions skip to `RoleChooserScreen`; Profile offers
  explicit `Switch workspace`, `Sign out`, and `Reset demo data`.
- **Do not regress:** Keep all login/profile steps visible (do not skip `ProProfileSetupScreen`),
  and preserve Car-only ride access vs Motorbike/Bicycle food+package restriction.

---

## 9. Work log (newest first)

### 2026-12-02 — Wire live Gebeta Directions and map framing into Zemen Pro

- **Change:** Wired `GebetaMapsService.getDirections(...)` into `ProStore.simulateIncoming`
  and `ProStore.refreshJobRoute(jobId)` so simulated and resumed driver jobs fetch real
  Addis Ababa road polylines, distance, and duration instead of keeping `route: const []`.
  Increased `DriverHomeScreen`'s Gebeta map card height from `168` to `220` with
  `showDriverPin: true` and `quietMap: true`. Updated `OfferScreen` (`height: 205`,
  `quietMap: true`) and `JobFlowScreen` (`bottomPadding: 260/295`, floating recenter
  button, `quietMap: true`) so the route and markers stay framed above the bottom sheet.
- **Why:** `ZemenPro` previously mounted `GebetaMapWidget` without fetching road routes,
  leaving empty polylines and bottom-sheet occlusion on active jobs.
- **Files:** `ZemenPro/lib/core/models/pro_models.dart`,
  `ZemenPro/lib/core/state/pro_store.dart`, `ZemenPro/lib/screens/driver/driver_home.dart`,
  `ZemenPro/lib/screens/driver/offer_screen.dart`,
  `ZemenPro/lib/screens/driver/job_flow_screen.dart`, `PROJECT_DOCUMENT.md`.
- **Verification:** `ZemenPro`: `flutter analyze --no-pub` clean, `flutter test --no-pub --reporter expanded` 14/14 passed.
- **Follow-up:** Owner walkthrough on Android Studio emulator with network enabled to confirm live Gebeta tiles and road polylines.

### 2026-12-01 — Zemen Pro visual parity, partner onboarding/auth flow, and credit visibility

- **Change:** Replaced Zemen Pro's splash, chooser, theme/inputs/cards, and application upload
  UI to match `ZemenApp`'s visual polish while retaining the emerald `PRO` identity. Added
  3-slide `ProOnboardingScreen`, role-first `RoleChooserScreen` with Car/Motorbike/Bicycle
  vehicle selection, `ProPhoneLoginScreen`, `ProOtpScreen` (`8429` + one-tap `Fill 8429`),
  and `ProProfileSetupScreen`. Generated missing `bicycle.jpg` and `restaurant_front.jpg`
  assets and surfaced photography across chooser, driver/restaurant headers, and profiles.
  Added a Home `Add credit` action, custom Birr top-up input, and before/after working credit
  breakdown on `ReceiptScreen`. Updated `seedJobs`/`seedLedger` timestamps so today/week
  driver metrics start non-zero, and fixed Splash pill + offline `GebetaMapWidget` error
  layout overflows caught at 412dp portrait viewport.
- **Why:** Prepare `ZemenPro` for the client presentation so it shares `ZemenApp`'s polish,
  demonstrates Car vs Motorbike/Bicycle service differences upfront, and makes prepaid
  credit top-ups and per-job deductions immediately visible.
- **Files:** `ZemenPro/lib/main.dart`, `ZemenPro/lib/core/theme/pro_colors.dart`,
  `ZemenPro/lib/core/theme/pro_theme.dart`, `ZemenPro/lib/widgets/pro_ui.dart`,
  `ZemenPro/lib/widgets/gebeta_map_widget.dart`, `ZemenPro/lib/core/models/pro_models.dart`,
  `ZemenPro/lib/core/state/pro_store.dart`, `ZemenPro/lib/screens/onboarding/pro_splash_screen.dart` (new),
  `ZemenPro/lib/screens/onboarding/pro_onboarding_screen.dart` (new),
  `ZemenPro/lib/screens/onboarding/pro_phone_login_screen.dart` (new),
  `ZemenPro/lib/screens/onboarding/pro_otp_screen.dart` (new),
  `ZemenPro/lib/screens/onboarding/pro_profile_setup_screen.dart` (new),
  `ZemenPro/lib/screens/onboarding/application_flow.dart`,
  `ZemenPro/lib/screens/driver/driver_home.dart`,
  `ZemenPro/lib/screens/driver/driver_earnings.dart`,
  `ZemenPro/lib/screens/driver/job_flow_screen.dart`,
  `ZemenPro/lib/screens/driver/driver_profile.dart`,
  `ZemenPro/lib/screens/restaurant/restaurant_orders.dart`,
  `ZemenPro/lib/screens/restaurant/restaurant_profile.dart`,
  `ZemenPro/assets/images/vehicles/bicycle.jpg` (new),
  `ZemenPro/assets/images/food/restaurant_front.jpg` (new),
  `ZemenPro/test/widget_test.dart`, `ZemenPro/test/pro_store_test.dart`,
  `PROJECT_DOCUMENT.md`, `PROJECT_GUIDE.md`, `ZemenPro/README.md`.
- **Decisions:** `D-023`
- **Verification:** `ZemenPro`: `flutter analyze --no-pub` clean, `flutter test --no-pub` 14/14 passed; `ZemenApp`: `flutter analyze --no-pub` clean, `flutter test --no-pub` 37/37 passed.
- **Follow-up:** Run owner walkthrough in Android Studio emulator before tomorrow's client presentation.

### 2026-12-01 — Living project document added; final partner polish

- **Change:** Created this document as the canonical project journal next to `README.md`
  and added a minimal `AGENTS.md` entry point so Codex/Claude/Gemini-style agents discover
  the living docs before editing. Removed an unused `ProStore.previewIncoming` helper
  that implied an offline preview path that did not exist. Confirmed the chooser uses
  profile-derived initials.
- **Why:** A new developer/AI agent needs one place that explains stage, tools, history,
  decisions, invariants and next steps without reconstructing the conversation.
- **Files:** `PROJECT_DOCUMENT.md` (new), `AGENTS.md` (new), `README.md`,
  `PROJECT_GUIDE.md`, `AdminWebsite/README.md` (dependency claim corrected),
  `ZemenPro/lib/core/state/pro_store.dart` (dead helper removed).
- **Verification:** Zemen Pro analyze clean; 11/11 tests. ZemenApp analyze clean;
  37/37 tests. Admin tests not rerun (missing dependencies/network failure).
- **Follow-up:** Owner emulator walkthrough; commit the current working tree; restore
  AdminWebsite dependencies when network is available.

### 2026-11-30 to 2026-12-01 — Presentation-day audit and consistency fixes

- **Change:** Application demo review became explicit (second review, approve, request
  corrections, reject); decided applications are guarded. Restaurant order simulation is
  blocked when every dish is paused, with test. Customer “Reset demo data” now also
  clears food orders/cart/favourites. Application/status copy, ledger seed values,
  restaurant/driver totals and docs were reconciled. Chooser initials were aligned with
  the active profiles. ZemenApp payment storage normalizes legacy methods to Cash.
- **Why:** The final presentation must tell one coherent story and recover cleanly; the
  accounting shown in Pro must match the admin rules and the live completion code.
- **Files:** `ZemenPro/lib/core/state/pro_store.dart`,
  `ZemenPro/lib/screens/onboarding/application_flow.dart`,
  `ZemenPro/lib/screens/restaurant/restaurant_orders.dart`,
  `ZemenPro/lib/main.dart`, `ZemenPro/lib/core/models/pro_models.dart`,
  `ZemenApp/lib/screens/profile/settings_screen.dart`,
  `ZemenApp/lib/core/state/food_store.dart`,
  `ZemenApp/lib/core/state/demo_store.dart`,
  `ZemenApp/test/food_store_test.dart`, `PROJECT_GUIDE.md`, app READMEs and admin docs.
- **Verification:** Both Flutter apps analyze clean; Zemen Pro 11 tests, ZemenApp 37
  tests. Seeded ledger regression tests added.

### 2026-11-29 — Zemen Pro feature completion and shared contracts

- **Change:** Built the partner app end to end: splash/chooser, driver home/offer/job
  flow/receipt/jobs/earnings/top-up/profile, restaurant orders/menu/store/earnings/
  profile, application wizard/status/uploads, seeded fixtures, Pro theme/assets and
  Android branding. Adopted the admin’s 7-state ride and 6-stage food vocabulary,
  Cash/Chapa only, whole-birr money, service matrix and ETB 50 credit rule.
- **Why:** This was the missing partner product in the three-app demo.
- **Files:** `ZemenPro/` (whole app), `PROJECT_GUIDE.md`, root/app READMEs, admin docs.
- **Verification:** `flutter analyze` clean; store tests cover lifecycle, commission
  accounting, OTP, restaurant delivery, service restrictions and applications.

### 2026-11-26 — ZemenApp polish handoff

- **Change:** Polished customer UI/map/sheets, restored the live map through the ride
  flow, saved addresses/preferences, ratings, receipt parity and Cash/Chapa payments.
  Documented the polish handoff and imagery.
- **Why:** The customer app is the first thing the audience sees; it needed a coherent
  presentation-quality flow and persisted state.
- **Files:** `ZemenApp/lib/`, `ZemenApp/test/`, `ZemenApp/README.md`,
  `ZemenApp/docs/ui-polish-handoff.md`, `ZemenApp/docs/generated-imagery.md`.
- **Verification:** Analyze clean; 35 tests at that point (now 37 after food-store tests).

### Earlier — AdminWebsite and initial customer app

- Built the local staff admin demo with typed domain model/engine/seed, IndexedDB
  persistence, permissions, application review, dispatch, finance, support and domain
  tests. The customer app existed as `CustomerApp/` and was later renamed `ZemenApp/`.
- The admin website is the canonical vocabulary/accounting reference and remains an
  independent browser-local demo.

---

## 10. Verification log

| Date | App | Command | Result |
| --- | --- | --- | --- |
| 2026-12-02 | Zemen Pro | `flutter analyze --no-pub` | No issues |
| 2026-12-02 | Zemen Pro | `flutter test --no-pub --reporter expanded` | 14/14 passed |
| 2026-12-01 (latest) | Zemen Pro | `flutter analyze --no-pub` | No issues |
| 2026-12-01 (latest) | Zemen Pro | `flutter test --no-pub --reporter expanded` | 14/14 passed |
| 2026-12-01 (latest) | ZemenApp | `flutter analyze --no-pub` | No issues |
| 2026-12-01 (latest) | ZemenApp | `flutter test --no-pub --reporter expanded` | 37/37 passed |
| 2026-12-01 | AdminWebsite | `npm test` | Blocked: `tsx`/`node_modules` missing; `npm install` hit `ECONNRESET` |
| 2026-11-30 | Both Flutter apps | analyze + test | Clean; 11/11 and 37/37 |
| Earlier | AdminWebsite | `npm test` (previous handoff) | 25/25 domain tests documented |
| Earlier | ZemenApp | release APK verification | APK Signature Scheme v2 passed; exact phone installation still owner-owned |

What the Flutter tests cover (high level):

- **Zemen Pro:** full driver lifecycle and settlement, Chapa-vs-cash commission
  regression, seeded ledger reconciliation, food OTP, restaurant delivery/statement,
  paused-menu order guard, bike/motorbike service restriction, application document
  requirements/expiry, corrections/resubmission and decided-application guard, chooser
  smoke test.
- **ZemenApp:** phone validation, duplicate request/idempotent quote, payment changes only
  while active, cancellation race, valid transitions/one completion, persistence/reload,
  rating guard, reset completeness, damaged storage tolerance, saved places, food
  order/cart/reset and legacy payment normalization.

---

## 11. Known issues, traps and historical artifacts

### Active operational issues

1. **AdminWebsite cannot run in this checkout yet.** `node_modules` and `dist` are
   missing. `npm install` failed with `ECONNRESET`; offline `npm ci` lacked cached
   `maplibre-gl`. Restore dependencies with working network, then run
   `npm.cmd test` and `npm.cmd run build`. Do not claim the admin app was re-verified here.
2. **Git working tree is intentionally dirty and contains the project.** The
   `CustomerApp` → `ZemenApp` rename is staged; `ZemenPro/`, `PROJECT_GUIDE.md` and
   `PROJECT_DOCUMENT.md` are untracked. Do not run destructive resets, checkouts or
   clean commands. A commit is recommended once the owner approves.
3. **Seed week totals depend on the weekday.** See the timing trap in section 6.
4. **Admin IDs are unpadded (`RES-1`), Zemen Pro shows `RES-001`.** Treat them as the same
   sequence until a shared API exists.

### Money/ledger traps

- Driver `payableBirr` is **Chapa-only net** (currently 255), not total earnings (552)
  and not prepaid credit (505).
- The ledger is an entry list, not a running balance. Commission entries are negative and
  informational; collection entries record cash the driver already holds; top-ups change
  credit directly and have no account.
- Restaurant `restaurantWeekNet` sums already-net `restaurant` entries; commission is a
  separate positive display of the absolute negative entries.
- Rounding uses `.round()` for percentage commission. Keep it consistent in seeds and
  live settlement.

### Historical or unreachable artifacts

- `ZemenApp/Design.md` is an archived HTML design mock with a warning header; it is not
  the live UI.
- `ZemenApp/docs/two-day-client-demo-plan.md` is a dated historical plan; it can mention
  old Telebirr gaps that no longer apply.
- `ZemenApp/lib/screens/ride/trip_receipt_screen.dart` and
  `ZemenApp/lib/screens/dev/screen_gallery_drawer.dart` are legacy/dev-only paths, not
  part of the main presentation flow.
- `ZemenApp/README.md` still points to earlier polish handoff documents; they are useful
  history, not current contracts.

### Tooling traps

- Use `--no-pub` for tests when dependencies are already resolved; pub.dev access has
  failed in this environment.
- A PowerShell test command may exit 1 despite “All tests passed!”; verify the printed
  summary.
- Android builds need `ANDROID_HOME`/`ANDROID_SDK_ROOT` and take a long time; do not
  rebuild unless asked.
- Gebeta needs network/key; demonstrate the retry/fallback if offline.

### Scope traps

- No backend, auth server, payment gateway, SMS/push, real GPS or document storage.
- No restaurant branches, settlements or payout execution.
- Do not reintroduce Telebirr or santim.
- Do not let a new application replace an in-review application or the seeded demo
  profiles.
- Motorbike/bicycle never receive rides.

---

## 12. Next recommended work

These are suggestions, not commitments. Confirm with the owner before changing contracts.

1. **Owner emulator walkthrough.** Run Zemen Pro and ZemenApp, exercise the demo scripts
   in both READMEs, verify Cash and Chapa paths, reset, application review and airplane/
   offline map behavior.
2. **Commit the current working tree.** Preserve the staged rename and untracked apps/docs
   in a coherent commit (or a small series). Do not commit `build/`, `.dart_tool/`,
   `node_modules/` or generated APKs.
3. **Restore AdminWebsite dependencies** with working network, then run `npm.cmd test`
   and `npm.cmd run build`; confirm the 25 domain tests and regenerate `dist/` for the
   launcher.
4. **Optional seed improvement:** if the owner wants non-zero driver weekly earnings
   before any action on a Monday, move seed job completions into the current week
   deliberately and update the seed-ledger test expectations. Keep the current behavior
   if realistic “past week” history is preferred.
5. **Optional docs pass:** reconcile historical docs (`two-day-client-demo-plan.md`,
   `Design.md`) or mark them clearly as archived if they are still confusing readers.

---

## 13. Work-log entry template

Copy this when updating the document:

```markdown
### YYYY-MM-DD — Short title

- **Change:** What changed, in user-visible terms.
- **Why:** The problem or requirement that caused it.
- **Files:** Exact paths touched.
- **Decisions:** New decision-record IDs, if any.
- **Verification:** Commands and results (analyze/test/build/manual check).
- **Follow-up:** Anything the next agent must know or do.
```

---

## 14. Glossary

| Term | Meaning |
| --- | --- |
| **ZemenGo** | The overall Ethiopian super-app demo/product language. |
| **ZemenApp** | The Flutter customer app. |
| **Zemen Pro** | The Flutter partner app with driver and restaurant workspaces. |
| **AdminWebsite** | The Vite/React staff demo and canonical rules reference. |
| **Workspace** | Driver or restaurant experience inside Zemen Pro. |
| **Offer** | A simulated incoming driver job that expires after 30 seconds. |
| **Prepaid credit** | Driver balance used to cover cash commission; below ETB 50 blocks online work. |
| **Payable** | Chapa earnings owed to the driver (already net of commission). |
| **Ledger** | Informational list of collection/payable/commission/top-up entries. |
| **Statement** | Restaurant weekly gross/commission/net view. |
| **Second review** | The stage after initial submission where the demo can approve, request corrections or reject. |
| **Demo control** | A clearly labelled button that simulates the other side of the marketplace. |
