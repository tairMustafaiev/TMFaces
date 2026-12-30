# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Garmin watch faces in Monkey C for round AMOLED watches with 390 to 466 pixels and the native watch face editor (SDK 9.3.1). The main device is the fēnix 8 Pro 47 mm (`fenix8pro47mm`), and it is the only one with a test on real hardware. `Horizon` supports 22 device IDs, and `Starter` supports only the main device. Battery life has priority over all other goals. `faces/Horizon` is in the Connect IQ Store with the name "Digital Horizon".

## Commands

`FACE` selects a directory in `faces/`. The default is `Starter`, so set it for `Horizon`.

```sh
make doctor               # examine Java, SDK, device files, and developer key
make build FACE=Horizon   # debug build
make run FACE=Horizon     # show in the simulator, stays in the foreground
make test FACE=Horizon    # tests of the face and of FaceKit, in the simulator
make device FACE=Horizon  # release .prg for a USB copy to the watch
make store FACE=Horizon   # .iq package for the Connect IQ Store
make build-all FACE=Horizon                # each device in the manifest, one after the other
make test FACE=Horizon DEVICE=venu445mm    # DEVICE also works with build, run, and device
```

The manifest of the face contains the permitted device IDs. Each ID must also be in `barrels/FaceKit/manifest.xml`. The build files have the name `<face>-<device>`.

To run one test, build with `make test` first, and then start the test by its function name. Tests of the library need the prefix `FaceKit.`:

```sh
SDK="$(cat ~/Library/Application\ Support/Garmin/ConnectIQ/current-sdk.cfg)"
"$SDK/bin/monkeydo" build/test/Horizon-fenix8pro47mm.prg fenix8pro47mm -t weatherConditionsHaveAnIcon
"$SDK/bin/monkeydo" build/test/Horizon-fenix8pro47mm.prg fenix8pro47mm -t FaceKit.fieldTypeTable
```

- There is no separate lint step. The compiler uses the strict type check and shows warnings (`-w`). Keep the build free of warnings.
- Run one build at a time. Parallel builds of the library can fail.
- `monkeydo` exits with 1 for a pass and for a failure. Only the line `PASSED (` shows a pass. A test name that does not exist gives `ERROR`.
- If a test run gives no result, the simulator stopped. Close it and run the command again.
- After a change in `barrels/FaceKit`, build and test each face.

## Architecture

Each face is a Connect IQ project that includes the source of the `barrels/FaceKit` library through its `monkey.jungle`. The library has no default values and no drawing code. It supplies five modules:

- `FaceSettings` reads the selections of the native watch face editor (`WatchFaceConfig`) into a `Settings` object that the face fills with its defaults.
- `FieldData.Store` subscribes to complications (Garmin data values) and keeps the last text of each field. The system has one change callback for each app, so make only one `Store`.
- `FieldFormat` changes values to text and has no system calls, so tests can cover it fully.
- `FaceFonts` loads the vector fonts of the watch.
- `BurnIn` calculates the position offset for the always-on display.

A new library module needs its annotation in `barrels/FaceKit/manifest.xml` and in `base.FaceKit.annotations` in the `monkey.jungle` file of each face. Without the second entry, the compiler does not find the module.

### Native editor

There is no settings menu. `resources/watchface-config.xml` declares the styles, colors, and data types, and the code must agree with it:

- A style ID is an ID in the `Styles` module of `Horizon`, and an index in `STYLE_FONTS` of `Starter`.
- Field IDs start at 1, and array indexes start at 0.
- In `Horizon`, the accent color identifies the theme in `Theme.resolve()`.
- Each data type needs an icon in `Icons.forType()`.

The system starts the app again for the editor with `launchedFromWatchFaceSettingsEditor`. Then `*EditDelegate` sends each edit to `applyEdit()` and gives the drawable of a field to the editor through `selectField()`. The editor can draw that object before the next `onUpdate()`, so `ValueDrawable.setType()` changes the icon and the unit together.

### Watch models in Horizon

All constants in `HorizonView` and `ValueDrawable` are pixels of a display with 454 x 454 pixels. `Layout.scale()` changes them to the pixels of the watch, and `px()` is the short form in the view. Do not draw with a constant directly. The icons in `drawables.xml` have a size in percent of the display width.

Seven models have no complete Bionic Bold font. In `monkey.jungle`, each of them has two lines. One line adds `resources-no-bionic` with its own `watchface-config.xml`, and the other line selects the default style through the `(:noBionic)` annotation. If you change a data type or a color, change both configuration files. `make build-all` compares them.

### Drawing in Horizon

`HorizonView.onUpdate()` has two paths. The low-power path draws only the time and the date, moves them each minute, and covers every second pixel row. The offset alone does not prevent burn-in.

The active path copies a `BufferedBitmap` layer and then draws only the seconds, the steps, and the four fields. The layer contains all slow parts. `_layerValid = false` makes a new layer. This occurs when the minute changes, when the step arc grows by 0.5%, or after an edit. If you add an element that changes slowly, put it in `drawSlowParts()`.

## Rules and traps

`docs/battery.md` contains the drawing rules with their Garmin sources, and the measured values. The most important rules: no timers, no partial updates, a black background, and no font loads or configuration reads in `onUpdate()`.

- A successful build does not prove that a model works. The Forerunner 70 compiles but has no `Dc.setFill()`, so the face stops. The test `faceDrawsWithoutAnError` finds such a model.
- `Dc.drawArc()` draws full degrees only, and equal start and end angles give a full circle.
- A Garmin font size is the line height, not the digit height. `Style` contains the fonts of a style with the ratio for each font, and `TextFont` uses the first font that the watch has.
- To add a directory for one model in `monkey.jungle`, start with `$(<device>.resourcePath)`. With `$(base.resourcePath)`, the build does not use `resources-round-390x390` and `resources-round-416x416`.
- Icons need `automaticPalette="false"` for `tintColor`, and `packingFormat="png"` for soft edges.
- `COMPLICATION_TYPE_CALORIES` contains only the active calories. `Horizon` shows the total from `ActivityMonitor`.
- Keep the application ID in `faces/Horizon/manifest.xml` and the developer key. Without them, a store update is not possible.

## Workflow

Changes are planned with OpenSpec: current behavior is in `openspec/specs/`, and active plans are in `openspec/changes/`. If you change behavior that a spec describes, change the spec too, and run `openspec validate <change> --strict`.

Read these guides for their tasks: `docs/new-face.md` (add a face), `docs/install.md` (copy to the watch), and `docs/store.md` (publish, store text, and pictures).
