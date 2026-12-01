# ZemenGo workspace

ZemenGo is a three-app local demo: a customer super-app, a partner app for drivers and
restaurants, and a staff admin console. The apps are independent front ends with local
demo data; there is no shared backend.

**Start here:** read [PROJECT_DOCUMENT.md](PROJECT_DOCUMENT.md) for the current stage,
tools, work log, decision records and next steps, then [PROJECT_GUIDE.md](PROJECT_GUIDE.md)
for the canonical system contract: actors, statuses, money rules, demo fixtures,
navigation, technology and the rules future developers or AI agents must keep.

`PROJECT_DOCUMENT.md` is a living journal and must be updated after every change or turn.
`PROJECT_GUIDE.md` is the stable behavioral contract and must be updated whenever a flow,
status, rule or fixture changes.

- **ZemenApp**: Flutter customer application. Rides, food ordering, package preview,
  Cash/Chapa payments, trip history and profile. See [ZemenApp/README.md](ZemenApp/README.md).
- **ZemenPro**: Flutter partner application (`com.zemengo.pro`, product name **Zemen Pro**)
  with driver and restaurant workspaces, onboarding applications, simulated jobs, menu,
  orders, credit, commission, ledger and earnings. See [ZemenPro/README.md](ZemenPro/README.md).
- **AdminWebsite**: local staff administration demo. Start with
  [AdminWebsite/README.md](AdminWebsite/README.md) or double-click
  `AdminWebsite\Start-Admin.cmd`.

Canonical vocabulary shared across the apps:

- Rides: `Requested -> Assigned -> Accepted -> Arrived -> In progress -> Completed | Cancelled`
- Food: `Submitted -> Accepted -> Preparing -> Ready -> Collected -> Delivered`, with
  cancellation only before preparation.
- Payments: **Cash** or **Chapa** only.
- Money: whole birr, never santim integers.

The separate RestaurantWebsite directory was removed because restaurants use Zemen Pro.
