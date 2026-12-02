# ZemenGo system guide (living document)

> **Read this first.** This file is the shared contract for everyone working in this
> repository: developers, designers, demo presenters and AI coding agents. It explains
> what each app is for, how the flows fit together, which vocabulary is canonical, what
> is real and what is simulated, and where the demo data lives. Update it whenever a
> flow, status, rule or fixture changes.
>
> For the current project stage, tools, work history, decision records, verification
> results and next steps, read [PROJECT_DOCUMENT.md](PROJECT_DOCUMENT.md). Update that
> journal after every change or turn as well.

Last updated: 1 December 2026

---

## 1. Purpose of the system

ZemenGo is an Ethiopian super-app demo with three separate front ends that share one
product language:

| App | Folder | Audience | Purpose |
| --- | --- | --- | --- |
| **ZemenGo** | `ZemenApp/` | Customers | Book rides, order food, preview package delivery, pay with Cash or Chapa, follow a simulated trip. |
| **Zemen Pro** | `ZemenPro/` | Drivers and restaurants | One partner app with two workspaces. Drivers accept rides, food and package jobs. Restaurants manage orders, menu, availability and earnings. |
| **Zemen Admin** | `AdminWebsite/` | ZemenGo staff | Review partner applications, monitor trips and orders, manage commissions, payouts, refunds and support. |

The apps are **independent local demos**. There is no shared backend, no real dispatch,
no real GPS movement and no money movement. Each app stores its own state on the device
and offers controls that simulate the other side of the marketplace.

The presentation target is **Monday 30 November 2026**.

---

## 2. Actors

- **Customer** - uses ZemenGo. Has a demo profile, saved places, trip history, food cart,
  payment preference and support/report actions.
- **Driver partner** - uses the driver workspace in Zemen Pro. Has a vehicle, documents,
  approval status, prepaid credit, commission rate, job history and earnings ledger.
- **Restaurant partner** - uses the restaurant workspace in Zemen Pro. Has documents,
  approval status, store hours, menu, availability, incoming orders and a weekly
  earnings statement.
- **Applicant** - a new driver or restaurant that has not been approved yet. Submits
  details and documents, then waits for a review decision.
- **Admin staff** - uses AdminWebsite to review applications and operate the network.

---

## 3. Canonical vocabulary

These names intentionally match `AdminWebsite/src/domain/model.ts` and
`AdminWebsite/src/domain/engine.ts`. Do not invent synonyms.

### 3.1 Ride lifecycle (7 states)

`Requested -> Assigned -> Accepted -> Arrived -> In progress -> Completed | Cancelled`

- ZemenApp now uses all seven states so a customer trip matches the admin trip record.
- Zemen Pro driver jobs use the same idea: offered, accepted, arrived, in progress,
  completed or cancelled.
- The customer app simulates `Requested -> Assigned -> Accepted -> Arrived`; the customer
  then taps **Start demo ride** and **Finish demo ride**.

### 3.2 Food order lifecycle (6 stages plus cancellation)

`Submitted -> Accepted -> Preparing -> Ready -> Collected -> Delivered`

- **Cancelled** is tracked separately and is only allowed before preparation starts.
- AdminWebsite, ZemenApp and Zemen Pro must all use these exact stage names.
- ZemenApp shows the same six-step tracker; its demo button advances one stage at a time.
- Zemen Pro restaurant orders expose stage actions and a **demo courier advance** so the
  restaurant can drive an order to Collected and Delivered without a second device.

### 3.3 Package lifecycle

Package delivery is a preview in ZemenApp and a working job type in Zemen Pro. The
recipient confirmation code is **4 digits**, and it is a different flow from the food
delivery code. Food codes are also 4 digits.

### 3.4 Payments

Only two methods exist everywhere: **Cash** and **Chapa**. Telebirr is removed from all
apps and from demo copy. Payments are simulated: no money is collected.

### 3.5 Partner application status

`Draft -> Submitted -> Second review -> Approved | Corrections needed | Rejected`

Documents have their own state: `Valid | Missing | Expired | Review`.

---

## 4. Driver service matrix

| Vehicle | Rides | Food | Packages |
| --- | --- | --- | --- |
| Car | Yes | Yes | Yes |
| Motorbike | No | Yes | Yes |
| Bicycle | No | Yes | Yes |

This rule lives in `VehicleKindX.services` in
`ZemenPro/lib/core/models/pro_models.dart` and is enforced by the store when a simulated
request is created. A bike or motorbike partner must never receive a ride offer.

---

## 5. Money rules

- All amounts are stored and displayed as **whole birr**, never santim integers.
- Formatting is `ETB 1,234` (or `1,234 ETB` where the layout already reads naturally).
- The demo driver has **ETB 505** prepaid credit and a **15%** commission rate.
- Cash jobs deduct commission from prepaid credit. Chapa jobs have commission withheld
  from the payout instead, so it is never charged twice.
- Every completed job writes a ledger entry; cash jobs also record the cash collected.
- Restaurants see gross sales, commission and net earnings in a weekly statement.
- No branches, settlements or payout execution exist in Zemen Pro; those stay in the
  admin scope.

---

## 6. Demo data and identifiers

The fixtures are front-end mocks only. They are aligned with the admin seed so a demo
story can refer to the same people and places across apps.

| Entity | Demo value |
| --- | --- |
| Driver | `DRV-009` Bereket Mekonnen, car, approved |
| Driver plate | `AA 42009`, Toyota Vitz 2018, silver |
| Driver credit / commission | ETB 505 / 15% |
| Restaurant | `RES-001` Kategna Restaurant, approved |
| Restaurant owner | Dawit Tadesse, Bole Atlas, Addis Ababa |
| Second food brand | Tomoca Coffee (customer discovery and admin fixtures) |
| Admin driver range | `DRV-001` onwards |
| Admin restaurant range | `RES-1` onwards; Zemen Pro displays zero-padded `RES-001` |

Driver and restaurant IDs are sequential by convention. The customer app uses `ZG-...`
trip IDs, `FOOD-...` order IDs and package preview IDs. Zemen Pro uses `ZG-...`,
`FOOD-...` and `PKG-...` job IDs plus `LED-...` / `RLED-...` ledger IDs.

A new application submitted from the onboarding flow is deliberately separate from the
seeded approved partner profile, so demonstrating an application never locks the demo
driver or restaurant workspace.

---

## 7. End-to-end flows

### 7.1 Customer ride (ZemenApp)

1. Splash -> onboarding or home (depending on saved session).
2. Home -> **Where to?** -> choose pickup and destination (saved places or map search).
3. Choose ride class, review fare, choose **Cash** or **Chapa**.
4. Request ride. The app simulates matching: Requested -> Assigned -> Accepted -> Arrived.
5. Customer taps **Start demo ride**, watches the simulated driver marker move, then
   taps **Finish demo ride**.
6. Receipt shows the booked vehicle, fare, payment method and rating. The trip stays in
   history and can be resumed while active or cancelled with confirmation.

### 7.2 Customer food (ZemenApp)

1. Food tab -> discover or search restaurants (Kategna, Savor, Tomoca, Addis Kitchen).
2. Add dishes, set quantity and notes, review cart and delivery address.
3. Choose **Cash** or **Chapa**, add courier instructions, place the order.
4. Order details show the shared six-stage tracker, a simulated courier and the 4-digit
   delivery code.
5. A demo control advances the order. Delivered orders can be rated and reordered.

### 7.3 Driver ride slice (Zemen Pro)

1. Splash (`2.6 s`) -> 3-slide Onboarding Carousel -> choose **Driver** and vehicle type
   (**Car**, **Motorbike**, or **Bicycle**).
2. Phone Login (`+251`) -> OTP Verification (`8429`) -> Partner Profile confirmation ->
   Driver workspace.
3. Home shows the driver portrait & vehicle, Gebeta map, online toggle, prepaid credit with
   **Add credit**, commission payable, today's net earnings and allowed service chips.
4. **Simulate incoming request** creates a ride offer (car only) with a countdown.
5. Offer -> accept -> **Arrived at pickup** -> **Start the ride** -> **Complete ride**.
6. Cash completion asks the driver to confirm cash collected; food and package completion
   asks for the 4-digit code.
7. Completion writes a ledger entry, updates credit (showing before -> after on the
   receipt), today's total and trip count. The job appears in the Jobs tab.

### 7.4 Driver food and package slice (Zemen Pro)

- Same offer/accept/arrive/start/complete shell, with the food or package variant.
- Package jobs require a 4-digit recipient code; food jobs require a 4-digit delivery code.
- Motorbike and bicycle partners only receive these job kinds.
- The map and movement are simulated even though tiles and routes come from Gebeta.

### 7.5 Restaurant slice (Zemen Pro)

1. Splash -> choose **Restaurant**.
2. **Orders** is the board: Submitted, Accepted, Preparing, Ready, Collected, Delivered.
   Actions are Accept/Decline, Start preparing, Mark ready, then demo courier advance.
3. **Menu** supports create, edit, availability toggle and delete.
4. **Store** controls open/closed, auto-accept, prep time and opening/closing hours.
5. **Earnings** shows the weekly statement, commission and ledger. There are no branches,
   settlements or payout actions.
6. **Profile** shows documents and approval status.

### 7.6 Partner application (Zemen Pro)

1. Splash -> choose Driver or Restaurant -> **New application**.
2. Complete details, then mark each required document as uploaded with the simulated
   upload controls.
3. Submit only when every document is valid.
4. Status screen shows Submitted / Second review / Approved / Corrections needed /
   Rejected. A **demo review** control moves the application to second review and
   then offers **approve**, **request corrections** or **reject**, so the full story
   can be shown on one device. Corrections reopen the wizard for **update and
   resubmit**; rejected applications are replaced by starting a new one.

---

## 8. Navigation maps

### ZemenApp

- Splash -> Onboarding (first run) or Home.
- Home shortcuts: ride booking, food delivery, package preview, saved places and recent
  destinations. The account menu opens Profile.
- Profile links: trips, payment methods, saved places, help, settings and reset.
- Ride flow: booking -> journey/tracking -> receipt -> rate.
- Food flow: discovery -> restaurant -> cart -> payment -> order details.
- Profile: saved places, settings, help, reset demo data.

### Zemen Pro

- Splash -> 3-slide Onboarding (first run) -> Role & Vehicle Chooser (Driver + Car/Motorbike/Bicycle | Restaurant) -> Phone Login -> OTP (`8429`) -> Profile Setup -> Workspace.
- Signed-in launches skip Onboarding/Login and open the Role & Vehicle Chooser.
- Driver tabs: Home, Jobs, Earnings, Profile (`Switch workspace`, `Sign out`, `Reset demo data`).
- Driver stack: offer -> job flow -> receipt (with prepaid credit before/after); earnings / home -> top up; profile -> documents.
- Restaurant tabs: Orders, Menu, Store, Earnings, Profile (`Switch workspace`, `Sign out`, `Reset demo data`).
- Restaurant stack: order detail -> stage actions; menu editor; store settings.
- Shared: application flow (with one-tap demo fill/upload) and application status.

### AdminWebsite

- Local staff console. Review applications, inspect trips/orders/deliveries, manage
  commissions, payouts, refunds and support. It is the vocabulary and rule reference,
  not a live backend for the mobile apps.

---

## 9. Technology

- **Flutter / Dart** for ZemenApp and Zemen Pro.
- **ChangeNotifier + SharedPreferences** for local state and persistence.
- **No backend, no authentication server, no payment gateway.**
- **Gebeta Maps** for live map tiles and routing. Driver/courier movement is simulated;
  there is no real GPS feed.
- **AdminWebsite** is a Vite/React/TypeScript local demo.
- Zemen Pro Android package: `com.zemengo.pro`; product name: **Zemen Pro**.
- Brand: royal-blue ZemenGo system with an emerald **PRO** accent; the shared ZemenGo
  logo and imagery are reused.

Common commands:

```powershell
cd ZemenApp; flutter pub get; flutter analyze; flutter test
cd ZemenPro; flutter pub get; flutter analyze; flutter test
cd ZemenPro; flutter build apk --debug
cd AdminWebsite; npm install; npm run dev
```

Reset a demo from inside the app:

- ZemenApp: Profile -> Settings -> Reset demo data. This clears the demo profile,
  rides, food orders, saved places, reports and preferences.
- Zemen Pro: Profile -> Reset demo data. This restores the seeded driver and
  restaurant datasets together.

---

## 10. Sample screens

- **ZemenApp**: splash, onboarding, phone/OTP login, super-app home, ride booking with
  live map, ride tracking, trip receipt, food discovery, restaurant menu, cart, food
  payment, order tracker, package preview, trip history, payment methods, profile.
- **Zemen Pro driver**: workspace chooser, driver home with map and credit, incoming
  offer countdown, job flow, OTP/cash confirmation, receipt, jobs list, earnings and
  ledger, top-up, profile and documents.
- **Zemen Pro restaurant**: order board, order detail with stage actions, menu editor,
  store settings and hours, weekly earnings statement, profile and documents.
- **Zemen Pro shared**: application wizard, document upload simulation, application
  status.

---

## 11. Design inspirations

- Uber and Bolt for ride hailing, offer countdowns and driver tracking.
- Deliveroo and Glovo for restaurant discovery, order stages and courier handoff.
- Ethiopian daily life: Addis Ababa place names, Kategna and Tomoca, injera and coffee,
  Cash-first habits with Chapa as the digital option.
- ZemenGo's existing royal-blue identity, photographic onboarding and polished cards.
- AdminWebsite's operational vocabulary and staff workflows.

---

## 12. Rules future agents must keep

1. **Read this file before changing a flow.** Then read the relevant app's README and the
   admin domain model.
2. **Keep vocabulary identical across apps.** Ride states and food stages are contracts.
3. **Cash and Chapa only.** Do not reintroduce Telebirr or add a third method.
4. **Whole birr only.** Do not introduce santim integers.
5. **No backend.** Demos must run independently; simulate the other side with explicit
   demo controls.
6. **Respect the service matrix.** Motorbike and bicycle never receive rides.
7. **4-digit codes.** Food and package codes are separate flows but both are 4 digits.
8. **Restaurant scope stays small.** Orders, menu, availability, hours, earnings. No
   branches, settlements or payout execution.
9. **Update fixtures carefully.** Keep `DRV-...`, `RES-...`, Kategna and Tomoca aligned
   with the admin seed when the story depends on them.
10. **Verify before finishing.** Run `flutter analyze` and `flutter test` in both Flutter
    apps, and update `PROJECT_DOCUMENT.md`, this guide and the root `README.md` when
    behavior changes.
11. **Label simulations honestly.** The UI must say when a driver, courier, payment or
    review is simulated.
12. **Protect demo flow.** A new application must not lock out the seeded approved
    driver or restaurant demo.

---

## 13. Known limitations

- No shared state between ZemenApp, Zemen Pro and AdminWebsite.
- No real dispatch, GPS, SMS, payment or document storage.
- Gebeta requires network access for tiles and routing; fallbacks are illustrative.
- Admin fixtures use `RES-1` while Zemen Pro displays `RES-001`; treat them as the same
  sequential convention until a shared API exists.
- The customer package flow is a preview, not a bookable delivery.

---

## 14. Where to look next

- Project journal, history and current stage: `PROJECT_DOCUMENT.md`
- Customer app details: `ZemenApp/README.md`
- Partner app details: `ZemenPro/README.md`
- Admin rules and fixtures: `AdminWebsite/README.md`, `AdminWebsite/src/domain/model.ts`,
  `AdminWebsite/src/domain/engine.ts`, `AdminWebsite/src/domain/seed.ts`
- Root overview: `README.md`
