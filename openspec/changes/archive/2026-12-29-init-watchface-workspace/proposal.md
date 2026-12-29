# Proposal

## Why

The project directory is empty, and this Mac has no Garmin SDK. The owner wants to design personal watch faces for a fēnix 8 Pro 47 mm AMOLED watch. The faces must let the user change data fields, colors, and fonts, and they must use little battery power. This change creates the workspace and one small face that proves each of these points before design work starts.

## What Changes

- Add a workspace that holds many watch faces and one shared library. A shared library in Connect IQ is a Monkey Barrel.
- Set up the toolchain: Connect IQ SDK 9.3.1 (the latest release, December 8, 2026), the `fenix8pro47mm` device files, and the Monkey C extension for VS Code.
- Add commands to examine the toolchain, build a face, run it in the simulator, run the unit tests, and make a file for the watch.
- Add a `Starter` watch face that shows the time and two data fields.
- Connect the `Starter` face to the native watch face editor on the watch. The user selects data fields, a data color, an accent color, and a font style there.
- Add an always-on mode that obeys the Garmin rules for AMOLED displays.
- Add documentation for setup, installation on the watch, battery rules, and the steps to add a new face.

The project needs no third-party libraries. The SDK supplies all of the APIs that the faces use.

Out of scope:

- The final visual design of any face.
- Support for other watch models.
- Publication in the Connect IQ Store.
- Settings in the Garmin Connect phone app.

## Capabilities

### New Capabilities

- `face-workspace`: The commands and structure that build, test, and package one or more watch faces.
- `face-rendering`: What a watch face draws in each display mode, and the limits that protect the battery and the display.
- `face-customization`: How the user changes data fields, colors, and font styles on the watch, and how the face applies the selection.

### Modified Capabilities

None. The project has no specs yet.

## Impact

- New directories: `faces/`, `barrels/`, `docs/`, and `.vscode/`, plus a `Makefile`, a `README.md`, and a `.gitignore` file.
- New software on this Mac: the Connect IQ SDK Manager, SDK 9.3.1, the device files, and the Monkey C extension.
- New secret: a developer key that signs each build. The key stays outside the repository.
- Owner actions: the owner accepts the Garmin license agreement, signs in to the SDK Manager with a Garmin account, and copies the file to the watch.
