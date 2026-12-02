# OpenStore manual review request — Fairphone Dashboard

Hello OpenStore admins,

Please review **Fairphone Dashboard** (`se.fairphone.dashboard`), version **0.3.3**, for use of the reserved Ubuntu Touch AppArmor policy group **`calendar`**.

## Why the reserved permission is required

The app's core purpose is to show the user's upcoming calendar events and a local dashboard list of calendar reminders whose calculated due time has passed. It reads event dates, titles, and reminder details through QtOrganizer / Evolution Data Server. Without the `calendar` policy group, this core feature cannot access the device calendar.

## Scope and data handling

- Read-only calendar use: the app does not create, edit, or delete events.
- It does not change calendar accounts or synchronization settings.
- Calendar data is displayed locally and is not transmitted to any server.
- The separate `networking` policy is used to retrieve weather data from Open-Meteo.
- Acknowledging a reminder changes only the dashboard's local acknowledgement state; it does not alter the system calendar alarm.

## Build instructions

On an Ubuntu Touch device with the `click` build tool:

```sh
cd FairphoneDashboard
click build --no-validate .
```

The project targets `ubuntu-touch-24.04-2.x-qml`. The QML source is in `qml/Main.qml`. The project declares GPL-3.0-only licensing.

Repository: **https://github.com/stenberg77/fairphone-dashboard**

Thank you for reviewing the request.
