# Tasks

Run one build at a time. Parallel builds of the library can fail. The seven test models are in decision 8 of `design.md`, and the fonts are in decision 4.

## 1. Release 1.1.0: models with the same display and fonts

- [x] 1.1 Make `DEVICE` a public option of the `Makefile`, and add the device ID to the output names. Read the permitted IDs from the manifest of the face. Make sure that `make build FACE=Starter DEVICE=fr970` stops and lists the device IDs of `Starter`
- [x] 1.2 Extend `make doctor` to the device files of each model of the selected face. Make sure that it names a device ID with missing files and exits with a code other than 0
- [x] 1.3 Add `make build-all`, which builds each model one after the other. Make sure that a warning for one model gives a code other than 0 and that the other models still build
- [x] 1.4 Update `docs/setup.md`, `docs/install.md`, `docs/new-face.md`, and `CLAUDE.md` for the new option and file names. Make sure that each command in them runs as written
- [x] 1.5 Add the seven models of release 1.1.0 to the manifests of `Horizon` and `FaceKit`. Make sure that `make build-all FACE=Horizon` reports no warnings
- [x] 1.6 Run `make test FACE=Horizon` for each of the eight models. Make sure that each run shows `PASSED (`
- [ ] 1.7 Examine the four styles, a second theme, the always-on display, and the editor on `venu445mm`. On the other six new models, examine the default style, one edit, and the always-on display. Make sure that the measured fonts, sizes, and positions are identical on all eight models
- [x] 1.8 Add the supported watches to `README.md` and to the store text in `docs/store.md`, and name the watch with the hardware test. Make sure that the list agrees with the manifest
- [x] 1.9 Owner decision: do not upload version 1.1.0, because version 1.2.0 contains all of its models. Make sure that `README.md` names 1.2.0 as the first version for these models

## 2. Layout that scales

- [x] 2.1 Record the drawing commands of `Horizon` 1.1.0 on `fenix8pro47mm` for each style, each theme, and the always-on display. Make sure that the recording uses fixed example values, so that a later comparison is possible
- [x] 2.2 Add the `Layout` module. Make sure that unit tests cover the widths 390, 416, 454, and 466, and that each design value stays the same at 454
- [x] 2.3 Use `Layout` for all positions and sizes in `HorizonView` and `ValueDrawable`, and for the row mask. Make sure that the drawing commands on `fenix8pro47mm` are identical to the recording of task 2.1
- [x] 2.4 Set the icon sizes as a percentage of the display. Make sure that a unit test finds the sizes 30, 32, 33, and 36 at 454 pixels, and smaller icons at 390 pixels
- [x] 2.5 Add the launcher icons with 60 and 54 pixels. Make sure that a build for a 416 and a 390 model shows no launcher icon warning

## 3. Fonts

- [x] 3.1 Measure the ratio between the digit height and the line height for `RobotoRegular` and `PridiRegularGarmin`. Make sure that the measured digit height is within one pixel of the requested height
- [x] 3.2 Give each style a list of fonts with their ratios, and use the first font that the watch has. Make sure that a unit test finds a system vector font for each style on the seven test models
- [x] 3.3 Add the shared style list for the five Forerunner models and the two Approach S72 models. Make sure that the simulator editor for `fr970` offers three styles, with Roboto Condensed as the default
- [x] 3.4 Add a comparison of the two configuration files to `make build-all`. Make sure that a different data type in one file stops the command

## 4. Release 1.2.0: other display sizes and fonts

- [x] 4.1 Add the fourteen models of release 1.2.0 to the manifests of `Horizon` and `FaceKit`. Make sure that `make build-all FACE=Horizon` reports 22 models and no warnings
- [x] 4.2 Run the unit tests of `Horizon` on each of the 22 models. Make sure that each run shows `PASSED (`
- [x] 4.3 Examine the widest time and the widest values in each style on the seven test models. Make sure that no text touches another element and that no gap is visible at the arcs
- [x] 4.4 Select each of the ten data types on the seven test models. Make sure that an unavailable data type shows `--` and that the face continues to operate
- [x] 4.5 Owner action: compare the simulator pictures of the four display sizes with the reference picture. Make sure that the owner accepts the text size at 390 pixels
- [x] 4.6 Run the 24-hour burn-in simulation for one model of each display size. Make sure that it reports no burn-in and a luminance of less than 10%
- [x] 4.7 Measure the peak memory and the drawing time on `fr170` and `fenix9pro51mm`. Make sure that the peak memory is 98,304 bytes or less, and add the values to `docs/battery.md`
- [x] 4.8 Update `README.md`, `CLAUDE.md`, the store text, and the purpose in `openspec/specs/face-workspace/spec.md` for the 22 models. Make sure that no text says that the face supports one watch only

## 5. Integration checks

- [x] 5.1 Run `make doctor`, `make build-all`, and `make store` for `Horizon`, and `make test` for `Starter`. Make sure that each command exits with code 0
- [ ] 5.2 Owner action: install version 1.2.0 on the fēnix 8 Pro. Make sure that the face looks the same as version 1.1.0 and that the saved configuration is still there
- [ ] 5.3 Owner action: upload version 1.2.0. Make sure that the store page lists all supported watches, and add the version to `docs/store.md`

## Workflow follow-up

- Archive `create-horizon-face` before this change, because `device-support` extends the face that `create-horizon-face` defines.
