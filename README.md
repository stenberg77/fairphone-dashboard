# Fairphone Dashboard 0.3.3

A portrait dashboard for Fairphone 5 running Ubuntu Touch 24.04-2.x.

## Features

- Clock, date and week number
- Weather from Open-Meteo (default location: Härnösand, Sweden)
- Calendar events from Evolution Data Server through QtOrganizer
- A local list of calendar reminders whose calculated due time has passed, with local acknowledgement state
- No SMS or missed-call panels

## License

This project is released under GNU General Public License version 3. See [LICENSE](LICENSE).

## Build on Ubuntu Touch

The project uses the Ubuntu Touch QML framework and can be built on a device with the `click` tool:

```sh
cd ~/FairphoneDashboard
click build --no-validate .
```

The resulting `.click` package is created in the project directory. `--no-validate` skips validation; it does not grant reserved permissions.

## Calendar permission status

`apparmor.json` requests the `calendar` policy group. UBports documents this group as **reserved** because it grants access to the Evolution Data Server calendar and alarm APIs, and reserved groups require manual review. Including the group in this source tree is only a request. It does not mean the permission has been approved or that calendar access works on a device.

The app needs calendar read access to display upcoming events and derive reminder due times. It does not need to create, edit, or delete calendar events. Calendar contents are displayed locally and are not sent to a server. Networking is used separately for weather retrieval.

## Known limitations / testing needed

- Calendar access must be approved and then verified on the target Fairphone 5.
- QtOrganizer/EDS behavior, recurring events, time zones, multiple reminders, and persistence across reboot need device testing.
- A dashboard acknowledgement only dismisses the app's own reminder row; it does not acknowledge or modify the system calendar alarm.
- The weather location is configured in `qml/Main.qml`.
