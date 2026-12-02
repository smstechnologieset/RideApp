# Zemen Pro partner app

Zemen Pro is the ZemenGo partner application for **drivers** and **restaurants**. It is a
separate Flutter app from the customer app (`ZemenApp`) and the staff console
(`AdminWebsite`). The Android package is `com.zemengo.pro` and the product name is
**Zemen Pro**.

Read the root [PROJECT_GUIDE.md](../PROJECT_GUIDE.md) first for the shared vocabulary,
flows, money rules and demo fixtures.

## What is inside

One app, two workspaces, chosen after the splash:

- **Driver** - car, motorbike or bicycle. Car partners receive rides, food and packages.
  Motorbike and bicycle partners receive food and packages only.
- **Restaurant** - orders, menu, availability, store hours and a weekly earnings
  statement. No branches, settlements or payout execution.

Both workspaces support a new-partner application with simulated document uploads and a
review status screen. The seeded approved profiles (`DRV-009`, `RES-001`) stay available
for demos even after a new application is submitted.

## Demo features

- Driver home with a live Gebeta map, online toggle, prepaid credit, commission payable,
  today's earnings and service chips.
- **Simulate incoming request** creates a ride, food or package offer with a countdown.
- Job flow: accept -> arrived -> start -> complete. Cash completion confirms cash
  collected; food and package completion require the 4-digit code.
- Receipt, jobs list, earnings ledger and top-up.
- Restaurant order board using the shared stages `Submitted -> Accepted -> Preparing ->
  Ready -> Collected -> Delivered`, with a demo courier advance.
- Menu create/edit/availability/delete, store open state, auto-accept, prep time and hours.
- Weekly earnings statement with gross, commission and net.
- Profile and documents for both roles.

Everything is local and simulated. There is no backend, real dispatch, GPS movement,
payment gateway or document storage. Gebeta provides live map tiles and routing; the
driver marker is simulated.

## Money

- Whole birr only, displayed as `ETB 1,234`; never santim integers.
- Demo driver: **ETB 505** credit and **15%** commission.
- Completed cash jobs deduct commission from prepaid credit; Chapa jobs have commission
  withheld from the payout. Both write a ledger entry.
- Cash and Chapa are the only payment methods.

## Run

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Build an Android APK:

```powershell
flutter build apk --debug
# or
flutter build apk --release --dart-define=GEBETA_API_KEY=YOUR_GEBETA_KEY
```

The debug APK is written to `build/app/outputs/flutter-apk/app-debug.apk`.

## Reset a demo

Open **Profile** in either workspace and use **Reset demo data**. This restores the
seeded driver and restaurant profiles, jobs, orders, menu and ledger, and returns to the
workspace chooser.

## Demo script (short)

1. Splash -> 3-slide Onboarding -> choose **Driver** and pick **Car** (all 3 services) or
   **Motorbike** / **Bicycle** (Food & Packages only).
2. Complete **Phone Login** (`+251`), **OTP** (`8429` or tap **Fill 8429**), and **Partner
   Profile** confirmation -> Driver workspace.
3. Show map, prepaid credit (**Add credit**), commission payable, today's net and service chips.
4. **Simulate incoming request** -> accept -> arrived -> start -> complete (cash).
5. Show the receipt (including working prepaid credit before -> after), then Jobs and Earnings/ledger.
6. Profile -> **Switch workspace** -> **Restaurant**.
7. Open Orders -> accept -> preparing -> ready -> demo courier to collected and delivered.
8. Show Menu, Store hours and the Earnings statement.
9. Optional: open **New driver/restaurant application** and use **Fill demo** + **Upload all**
   (or individual upload buttons), then demo review controls (Submitted -> Second review ->
   Approve / Request corrections / Reject). Use **Profile -> Sign out** to replay login, or
   **Profile -> Reset demo data** to reset everything back to Onboarding.
