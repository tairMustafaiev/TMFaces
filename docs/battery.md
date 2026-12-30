# Battery and display rules

These rules apply to each watch face in this workspace.

## Rules

| Rule | Garmin source |
| --- | --- |
| Draw only when the system calls `onUpdate()`. This is each second for approximately ten seconds after a gesture, and then one time each minute. | [WatchFace](https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFace.html) |
| Do not start timers or animations. They are not available in low-power mode. | [WatchFace](https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFace.html) |
| Do not use partial updates. They are not permitted on AMOLED displays. | [AMOLED guide](https://developer.garmin.com/connect-iq/connect-iq-faq/how-do-i-make-a-watch-face-for-amoled-products/) |
| Use a black background. A black pixel uses no power. | [AMOLED guide](https://developer.garmin.com/connect-iq/connect-iq-faq/how-do-i-make-a-watch-face-for-amoled-products/) |
| In low-power mode, light less than 10% of the pixels, and keep no pixel lit for more than three updates. | [DeviceSettings](https://developer.garmin.com/connect-iq/api-docs/Toybox/System/DeviceSettings.html) |
| In low-power mode, use light gray and a thin font. Move static elements by a maximum of four pixels each minute. | [Watch face guidelines](https://developer.garmin.com/connect-iq/user-experience-guidelines/watch-faces/) |
| Get data by subscription, not by a read at each update. | [Complications](https://developer.garmin.com/connect-iq/core-topics/complications/) |
| Use the system fonts that scale. The face then stores no font images. | [Graphics](https://developer.garmin.com/connect-iq/core-topics/graphics/) |

This workspace adds two rules. Load fonts and read the configuration outside `onUpdate()`. Request only the permissions that the face needs. Each face needs `ComplicationSubscriber`. `Horizon` also needs `UserProfile`, to read the distance of the last run.

## Measured values for Starter

These values are from December 29, 2026, with SDK 9.3.1 and the `fenix8pro47mm` device files.

| Measurement | Value | Method |
| --- | --- | --- |
| 24-hour burn-in simulation | No burn-in detected | Screen Heat Map window of the simulator |
| Peak luminance in low-power mode | 0.71%, with a limit of 10% | Screen Heat Map window of the simulator |
| Most lit pixels in low-power mode | 1.3% | Calculation for all 1,440 minutes, with the Garmin font file |
| Longest time that a pixel stays lit | 1 minute | Same calculation |
| Same time without the line mask | 241 minutes | Same calculation |
| Peak memory | 18.7 kB of 123.8 kB | Active Memory window of the simulator |
| Difference in memory between the three styles | Less than 100 bytes | Samples in a measurement copy of the face |
| New resources in the last `onUpdate()` | 0 | Active Memory window of the simulator |
| Drawing time, active display | 4 to 6 ms | Average of 20 drawings in the simulator |
| Drawing time, low-power mode | 1.8 ms | Average of 20 drawings in the simulator |

The first drawing after the start took 9 ms on average. The drawing times come from a Mac, and the watch is slower. Use them only to compare two versions of a face.

`onUpdate()` loads no fonts and does not read the editor configuration. It reads the 12-hour or 24-hour setting of the watch one time each minute.

## Measured values for Horizon

These values are from December 29, 2026, with SDK 9.3.1 and the `fenix8pro47mm` device files.

| Measurement | Value | Method |
| --- | --- | --- |
| 24-hour burn-in simulation | No burn-in detected | Screen Heat Map window of the simulator |
| Peak luminance in low-power mode | 1.73%, with a limit of 10% | Screen Heat Map window of the simulator |
| Most lit pixels in low-power mode | 4.0% | Calculation for all 1,440 minutes, with the Garmin font file |
| Longest time that a pixel stays lit | 1 minute | Same calculation |
| Peak memory | 38.8 kB of 123.8 kB | Active Memory window of the simulator |
| New resources in the last `onUpdate()` | 0 | Active Memory window of the simulator |
| Drawing time, active display | 11 to 14 ms | Average of 10 drawings for each font style in the simulator |
| Drawing time, new background image | 22 to 30 ms | Average of 3 drawings for each font style in the simulator |
| Drawing time, low-power mode | 6 ms | Average of 10 drawings in the simulator |

The background image contains the arcs, the time section, the time, the date, the sun event, the weather, and the last run. The face draws it again when the minute changes, when the step arc grows by 0.5%, or after an edit. At each other update, the face copies the image and draws only the values that change.

## Horizon on other display sizes

These values are from December 29, 2026, with SDK 9.3.1 and the code for version 1.2.0. A measurement copy of the face read the used memory after each drawing. The method is different from the method in the table for `Horizon`, so compare only the columns of this table.

| Measurement | `fr170` (390 pixels) | `fenix8pro47mm` (454 pixels) | `fenix9pro51mm` (466 pixels) |
| --- | --- | --- | --- |
| Highest used memory | 39.0 kB of 123.8 kB | 39.0 kB of 123.8 kB | 39.0 kB of 123.8 kB |
| Drawing time, active display | 10 to 13 ms | 13 ms | 13 to 15 ms |
| Drawing time, new background image | 115 to 127 ms | 162 to 170 ms | 172 to 179 ms |
| Drawing time, low-power mode | 6 ms | 7 ms | 7 ms |
| Lit pixels in low-power mode | 3.1% | 3.0% | 3.1% |
| Luminance in low-power mode | 1.8% | 1.8% | 1.8% |

With this method, the code without the scale needed 164 to 173 ms for a new background image on `fenix8pro47mm`. Thus, the scale does not make the face slower. It uses 1.1 kB more memory.

The Active Memory window of the simulator showed a peak memory of 39.5 kB of 123.8 kB on `fr170`. It also showed 0 new resources in the last `onUpdate()`. The date of this measurement is December 30, 2026.

The last two rows of the table are a calculation for two consecutive minutes with the time 20:08 and the Garmin font file. No pixel stayed lit for both minutes.

The 24-hour burn-in simulation in the Screen Heat Map window found no burn-in on any display size. The limit for the peak luminance is 10%.

| Display | Device ID | Peak luminance | Date |
| --- | --- | --- | --- |
| 390 pixels | `fr170` | 1.72% | December 30, 2026 |
| 416 pixels | `fenix843mm` | 1.75% | December 30, 2026 |
| 454 pixels | `fenix8pro47mm` | 1.73% | December 29, 2026 |
| 466 pixels | `fenix9pro51mm` | 1.74% | December 30, 2026 |

The value for 454 pixels is from version 1.0.0. The always-on display of version 1.2.0 uses the same drawing commands on that model.
