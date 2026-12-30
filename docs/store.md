# Publish a face in the Connect IQ Store

Garmin examines each app before it appears in the store. The [publishing guide](https://developer.garmin.com/connect-iq/core-topics/publishing-to-the-store/) says that a review usually takes less than 72 hours.

## Before the first upload

1. Make a backup of `~/.garmin/developer_key.der` in a safe place. You sign each update with this key.
2. Select a name that no other face in the store uses.
3. Make sure that `make build-all FACE=Horizon` shows `OK` for each watch model, and that `make test FACE=Horizon` passes.
4. Read the [review guidelines](https://developer.garmin.com/connect-iq/app-review-guidelines/).

## Build the package

Run `make store FACE=Horizon`. The command writes `build/store/Horizon.iq`. The package contains a build for each product in `manifest.xml`.

## Pictures

| Picture | Size | Rule |
| --- | --- | --- |
| Store icon | 500 x 500 | Keep 10 pixels free at each edge. Do not use a black or transparent background. |
| Icon for the store on the watch | 128 x 128 | Optional |
| Hero image | 1440 x 720 | A wide picture at the top of the store page |
| Screenshots | See the upload form | Use pictures of the real face. |

The sizes come from the [brand guidelines](https://developer.garmin.com/brand-guidelines/connect-iq/). The upload form shows the limits for the file size.

The directory `faces/Horizon/store/` contains the pictures for `Horizon`:

- `store_icon.png` is the store icon.
- `store_icon_watch.png` is the icon for the store on the watch.
- `store_hero.png` is the hero image.
- The other five files are screenshots from the simulator with example values.

## Upload

1. Open the [upload page](https://apps.garmin.com/en-US/developer/upload) and sign in with your Garmin account.
2. Select `build/store/Horizon.iq`.
3. To test the store version first, select `Beta App`. Only you can see a beta app.
4. Add the text and the pictures.
5. Send the app for review.

A beta app needs its own app ID. Before you build a beta package, put a different UUID in `manifest.xml`. Before you build the public package, put the original ID back.

## Published faces

| Face | Version | Upload date | Store page |
| --- | --- | --- | --- |
| Digital Horizon | 1.0.0 | December 29, 2026 | [Store page](https://apps.garmin.com/apps/37a20212-0921-4df2-a0f1-e04d696ebdd9) |
| Digital Horizon | 1.2.0 | December 30, 2026 | [Store page](https://apps.garmin.com/apps/37a20212-0921-4df2-a0f1-e04d696ebdd9) |

To publish an update, open the store page, select `Upload New Version`, and use a higher version number. Sign the package with the same developer key.

## Text for Digital Horizon

Title: `Digital Horizon`

Description:

```text
A clean digital watch face for round AMOLED watches: fēnix 8 AMOLED, fēnix 8 Pro, fēnix E, fēnix 9, fēnix 9 Pro, D2 Mach 2, D2 Mach 2 Pro, MARQ (Gen 3), Forerunner 170, 570, and 970, Approach S72, Venu 4, and vívoactive 6.

The upper arc shows the position of the sun between sunrise and sunset. Its colors follow the day, from coral to gold and back to orange. The lower arc shows your progress to the step goal. The line under the time shows the battery level. At 30% the time section becomes orange, and at 15% it becomes red.

Always visible: time, weekday and date, steps, temperature and weather, next sunrise or sunset, distance of your last run.

Four fields that you select: heart rate, Body Battery, calories, intensity minutes, floors, stress, recovery time, respiration rate, pulse ox, notifications.

Four color themes, four font styles (three on Forerunner and Approach), and a free color for the data. Change them in the watch face editor on the watch.

The face uses the fonts of the watch and has a dark always-on display.

Permissions: the face reads complications for the field values, and your activity history for the last run. It does not store or send any data.

Free. This face is not made or supported by Garmin. The values are for information only and are not medical advice.
```
