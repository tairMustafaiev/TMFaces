<h1 align="center">Digital Horizon</h1>

<p align="center"><b>Your whole day on one horizon.</b><br>
A free watch face for round Garmin AMOLED watches, such as the fēnix 8 and the fēnix 9.</p>

<p align="center"><a href="https://apps.garmin.com/apps/37a20212-0921-4df2-a0f1-e04d696ebdd9"><b>Get it in the Connect IQ Store</b></a></p>

<p align="center"><img src="faces/Horizon/store/store_hero.png" alt="Digital Horizon in the blue, graphite, and mint themes" width="900"></p>

> Version 1.0.0 is in the store. Garmin is reviewing version 1.2.0 now. The watches of version 1.2.0 can install the face after the approval.

## Look up, see your day

The sun moves along the top of the display from sunrise to sunset. Its arc changes color with the day: coral in the morning, bright yellow at noon, and orange in the evening. One look shows how much daylight is left for your run.

The arc at the bottom fills as you walk. When it is full, you reached your step goal.

Between the two arcs, the time is large and easy to read. The line below it is your battery. At 30% the whole time section becomes orange, and at 15% it becomes red, so a low battery does not surprise you.

## Make it yours

<p align="center">
<img src="docs/images/graphite.png" alt="Graphite theme" width="200">
<img src="docs/images/lime.png" alt="Lime theme" width="200">
<img src="docs/images/mint.png" alt="Mint theme" width="200">
<img src="docs/images/blue.png" alt="Blue theme" width="200">
</p>

<p align="center">Graphite, Lime, Mint, and Blue</p>

<img src="docs/images/lime-pridi.png" alt="Lime theme with the Pridi font" width="240" align="right">

- Select one of four color themes, and any color for the data.
- Select one of four font styles. The picture on the right shows Pridi. The Forerunner and Approach watches have three styles, because they do not have the complete Bionic font.
- Fill four fields with the values that matter to you: heart rate, Body Battery, calories, intensity minutes, floors, stress, recovery time, respiration rate, pulse ox, or notifications.
- Change everything directly on the watch, in the normal watch face editor. You do not need a phone.

These values are always visible: time, date, steps, weather, the next sunrise or sunset, and the distance of your last run.

<br clear="right">

## Made for the AMOLED display

- The background is black, because black pixels use no power.
- The always-on display shows only the time and the date in a thin, dim style.
- The face uses the fonts of the watch and the drawing functions of Garmin. The download is less than 50 KB.
- The face does not use the internet, and it does not store or send your data.
- It is free, and it has no ads.

## Install

1. Open the Connect IQ Store app on your phone.
2. Search for "Digital Horizon", or open the [store page](https://apps.garmin.com/apps/37a20212-0921-4df2-a0f1-e04d696ebdd9).
3. Install the face, and select it on your watch.
4. To change colors, fonts, and fields, open the watch face editor on the watch.

## Supported watches

| Watch | Since version |
| --- | --- |
| fēnix 8 Pro 47 mm, 51 mm, and MicroLED, quatix 8 Pro | 1.0.0 |
| fēnix 8 AMOLED 47 mm and 51 mm, tactix 8 AMOLED, quatix 8 | 1.2.0 |
| fēnix 9 47 mm and 51 mm, fēnix 9 Pro 47 mm | 1.2.0 |
| D2 Mach 2, D2 Mach 2 Pro | 1.2.0 |
| MARQ (Gen 3) | 1.2.0 |
| Venu 4 45 mm, D2 Air X15 | 1.2.0 |
| fēnix 8 43 mm, fēnix E | 1.2.0 |
| fēnix 9 43 mm, fēnix 9 Pro 43 mm and 51 mm | 1.2.0 |
| Forerunner 970, Forerunner 570 42 mm and 47 mm | 1.2.0 |
| Forerunner 170, Forerunner 170 Music | 1.2.0 |
| Approach S72 43 mm and 47 mm | 1.2.0 |
| Venu 4 41 mm, vívoactive 6 | 1.2.0 |

The face was tested on a real fēnix 8 Pro 47 mm. The other watches were tested only in the Garmin simulator. If the face looks wrong on your watch, or if you want a different watch, [open an issue](https://github.com/tairMustafaiev/TMFaces/issues).

The pictures show example values. This face is not made or supported by Garmin. The values are for information only and are not medical advice.

## For developers

This repository also contains the workspace that builds the face: a shared library, a small template, tests, and guides.

### Start

Prepare the tools as shown in [docs/setup.md](docs/setup.md). Then run these commands in this directory:

```sh
make doctor               # examine the tools
make build FACE=Starter   # build a debug file
make run FACE=Starter     # show the face in the simulator
make test FACE=Starter    # run the unit tests in the simulator
make device FACE=Starter  # build the release file for the watch
make store FACE=Starter   # build the package for the Connect IQ Store
make build-all FACE=Horizon                # build the face for each of its watch models
make build FACE=Horizon DEVICE=venu445mm   # select one watch model
```

`DEVICE` also works with `run`, `test`, and `device`. The default is `fenix8pro47mm`. To see the watch models of a face, run `make help FACE=Horizon`.

To copy the release file to the watch, follow [docs/install.md](docs/install.md). To add a face, follow [docs/new-face.md](docs/new-face.md). To publish a face, follow [docs/store.md](docs/store.md).

### Faces

| Name | Content |
| --- | --- |
| `Starter` | A small template with the time and two data fields. Copy it to make a new face. |
| `Horizon` | The name on the watch and in the store is Digital Horizon. Nine values, a sun arc, a step arc, a battery line, four color themes, and four font styles |

To use a different face in the commands, change the value of `FACE`.

### Structure

| Path | Content |
| --- | --- |
| `faces/` | One project for each watch face |
| `barrels/FaceKit/` | The library that all faces share |
| `docs/` | Setup, installation, battery rules, and the steps to add a face |
| `openspec/` | Specifications and change plans |
