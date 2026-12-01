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

1. Splash -> choose **Driver**.
2. Show map, credit, commission, today's total and service chips.
3. **Simulate incoming request** -> accept -> arrived -> start -> complete (cash).
4. Show the receipt, then Jobs and Earnings/ledger.
5. Back to the chooser -> **Restaurant**.
6. Open Orders -> accept -> preparing -> ready -> demo courier to collected and delivered.
7. Show Menu, Store hours and the Earnings statement.
8. Optional: open **New application** and walk through documents and application status.
   Use the demo review controls to move Submitted -> Second review, then approve, request
   corrections or reject; corrections reopen the wizard for **update and resubmit**.
