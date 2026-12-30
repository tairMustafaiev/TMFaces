# Install a face on the watch

macOS cannot open the storage of the watch, so these steps use the free tool OpenMTP. This procedure worked on a fēnix 8 Pro 47 mm on December 29, 2026.

## Prepare the Mac one time

Install OpenMTP: `brew install --cask openmtp`.

## Copy the face

1. Build the release file: `make device FACE=Starter`. If your watch is not a fēnix 8 Pro, add its device ID, for example `make device FACE=Horizon DEVICE=venu445mm`.
2. Close Garmin Express, also in the menu bar. It can block the connection to the watch.
3. Connect the watch to the Mac with the USB cable.
4. Start OpenMTP: `open -a OpenMTP`.
5. On the Mac side of the window, open the `build/device` directory of this project.
6. On the watch side, open `GARMIN`, then `APPS`.
7. Drag `Starter-fenix8pro47mm.prg` to the watch side.
8. When the copy is complete, close OpenMTP and disconnect the watch.
9. On the watch, open the watch face list and select `Starter`.

Do not change other files in the `GARMIN` directory, because the watch needs them.

## Change the data fields, colors, and font style

Use the editor in the watch face list of the watch, as for a Garmin face. The editor also works for a face that you copied yourself.

## If a step fails

- If OpenMTP does not find the watch, set the USB mode of the watch to MTP. The option is in the system settings of the watch. Then connect the cable again.
- If the face is not in the list, restart the watch.
- If the face is still not in the list, read `GARMIN/APPS/LOGS/CIQ_LOG.YML` on the watch. This file shows the errors of Connect IQ apps.

Garmin describes the copy to `GARMIN/APPS` in [Your First App](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/).
