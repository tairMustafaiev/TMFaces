# Proposal

## Why

`Horizon` supports one device ID, `fenix8pro47mm`. Garmin sells more round AMOLED watches with the same native watch face editor, and the owners of those watches cannot install the face.

## What Changes

The change adds 21 device IDs in two releases. One device ID often covers more than one watch.

Release 1.1.0 adds the seven models that have the same display size and the same fonts as the current watch:

- `fenix847mm`, `fenix947mm`, `fenix9pro47mm`
- `d2mach2`, `d2mach2pro`
- `marq3`
- `venu445mm`

Release 1.2.0 adds the fourteen models that need a layout that scales, a replacement font, or both:

- 454 x 454 pixels: `fr970`, `fr57047mm`, `approachs7247mm`
- 466 x 466 pixels: `fenix9pro51mm`
- 416 x 416 pixels: `fenix843mm`, `fenix943mm`, `fenix9pro43mm`, `fenixe`, `approachs7243mm`
- 390 x 390 pixels: `fr57042mm`, `fr170`, `fr170m`, `venu441mm`, `vivoactive6`

Other changes:

- The positions, line widths, fonts, and icons of `Horizon` scale with the width of the display.
- If the watch does not have the first font of a style, the face uses a replacement font.
- The build, run, test, and release commands accept a device ID. A new command builds a face for all of its models.
- The README, the guides, and the store text name the supported watches.

Out of scope:

- The Venu X1. Its display is rectangular, so the arcs need a different design.
- The Forerunner 70 (`fr70`). It does not have the drawing commands `setFill()` and `setStroke()` and the PNG icon format, so the shadows and the icons need different code.
- The solar models. They have a different display type with 240 to 280 pixels.
- Watches without the native editor, for example the epix (Gen 2) and the Forerunner 965. They need a separate settings menu.
- The Bounce 2. Its device files were not available for the analysis.
- More models for `Starter`.

## Capabilities

### New Capabilities

- `device-support`: The watches that a face supports, and what stays the same on each display size and with each set of fonts.

### Modified Capabilities

- `face-workspace`: The toolchain report, the build, the tests, and the release file apply to a selected model, not only to `fenix8pro47mm`.

## Impact

- Face code: `HorizonView`, `ValueDrawable`, and `TextFont`, plus a new module for the scale calculation.
- Face resources: the icon sizes, two more launcher icons, a second style list, `monkey.jungle`, and `manifest.xml`.
- Library: the product list in `barrels/FaceKit/manifest.xml`. The library code does not change.
- Workspace: `Makefile`, and the names of the build files.
- Documents: `README.md`, `CLAUDE.md`, and the files in `docs/`.
- Store: two updates of the current app, with the same application ID and the same developer key.
- Owner actions: download the device files, accept the pictures from the simulator, and upload each release.
