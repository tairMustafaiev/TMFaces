# Design

## Context

See `proposal.md` for the motivation. These facts limit the design:

- The product ID is `fenix8pro47mm`. Garmin uses one ID for the 47 mm, 51 mm, and MicroLED models. ([device page][dev])
- The display is round, 454 x 454 pixels, with 65,536 colors. The API level is 6.0. The memory limit of a watch face is 131,072 bytes. ([device page][dev], [device list][compat])
- In high-power mode, the system calls `onUpdate()` each second for approximately ten seconds after a gesture. In low-power mode, it calls `onUpdate()` one time each minute. ([WatchFace][wf])
- Timers and animations are not available in low-power mode. Partial updates are not permitted on AMOLED displays. ([WatchFace][wf], [AMOLED guide][amoled])
- The native editor configures styles, data fields, one data color, and one accent color. The user can save four configurations. ([editor guide][editor])
- This Mac has Java 25, 21, 20, and 17, Homebrew, and VS Code. It has no Connect IQ SDK. The SDK needs Java 11 or later. ([command line guide][cli])

Garmin gives two different always-on rules. The [design guide][ux] says that a face can use 10% of the pixels. The [AMOLED guide][amoled] says that devices since the Venu 2 use 10% of the luminance.

## Goals / Non-Goals

**Goals:**

- Keep the drawing code of each face small and separate from the shared logic.
- Make each battery rule measurable with a Garmin tool.
- Make a new face a copy of one directory, not a change to shared build files.

**Non-Goals:**

- A general layout engine or a theme engine.
- Continuous integration. The simulator is a desktop application and needs a display.
- The watch face themes of SDK 9.3. The official pages that this research covered do not document a theme API.

## Decisions

### 1. One workspace with one library and many faces

```text
TMFaces/
  Makefile                  commands for all faces
  README.md
  .gitignore
  .vscode/                  recommended extension and Monkey C configuration
  barrels/FaceKit/          shared Monkey Barrel
    manifest.xml
    monkey.jungle
    source/                 one file for each module
    tests/                  unit tests of the library
  faces/Starter/            one Connect IQ project for each face
    manifest.xml
    monkey.jungle
    source/
    resources/              strings, launcher icon, watch face configuration
    tests/                  unit tests of the face, if it has its own logic
  docs/                     setup, installation, battery rules, new face steps
  openspec/
```

Each face links to the library project, not to an exported file: `base.barrelPath = ../../barrels/FaceKit/monkey.jungle`. Thus, a change in the library is in the next build of each face. The device-independent resources stay in `resources/`. A new watch model gets a `resources-<product id>` directory, which is the standard Garmin method.

Alternatives: One project with a build variant for each face shares one application ID, so the watch cannot install two faces together. Copied code in each face causes fixes to go missing.

### 2. Contents of the FaceKit library

| Module | Function |
| --- | --- |
| `FaceSettings` | Reads `WatchFaceConfig.getSettings()` and applies default values |
| `FieldData` | Subscribes to the selected data types and keeps the last value of each |
| `FieldFormat` | Converts a value and its unit to a short text |
| `FaceFonts` | Loads a system font by name, with a fallback |
| `BurnIn` | Calculates the position offset for each minute |

`FieldFormat` and `BurnIn` contain no system calls, so unit tests can supply all input. The library has no drawing code, because the drawing is the design of each face. Each module has an annotation in the barrel manifest, because the compiler gives a warning without one.

### 3. Native drawing calls, no images

The face draws with `Graphics.Dc` calls and system vector fonts from `Graphics.getVectorFont()`. A vector font is a font that scales to any size. The watch firmware does this drawing, and the face stores no font images or background images.

- `onLayout()` loads the fonts and calculates all positions one time.
- `onUpdate()` only reads prepared values and draws them. It creates no fonts and reads no settings.
- The face makes the time text again only when the minute changes.
- Anti-aliasing is on only for arcs and lines in high-power mode.

Alternatives: Layout XML files are correct for fixed designs, but here the fonts and colors change with each configuration. A `BufferedBitmap` (an image in memory) helps when a static background is slow to draw. This face has a black background, so the profiler must show a need first. Custom bitmap fonts stay possible for a later face, but the system calls for angled text and arc text do not support them.

### 4. Display modes

`onUpdate()` calls `System.getDisplayMode()` and selects one of three paths:

| Mode | Drawing |
| --- | --- |
| `DISPLAY_MODE_HIGH_POWER` | Time, two data fields, accent elements |
| `DISPLAY_MODE_LOW_POWER` | Time only, `0xAAAAAA`, thin font, with offset |
| `DISPLAY_MODE_OFF` | Nothing |

The low-power path uses `RobotoCondensedRegular` for all styles. The offset goes through a fixed sequence of positions, with a maximum of four pixels in each direction. The digit strokes are wider than this movement, so the offset alone leaves some pixels lit for hours. Thus, the face also draws black lines over every second pixel row and swaps the rows each minute. No pixel stays lit for two consecutive minutes. The design obeys the stricter 10% pixel rule, which also satisfies the luminance rule.

The code example in the Garmin AMOLED guide has two errors. The low-power case has no `break`, and the example calls `requiresBurnInProtection` as a function. Do not copy that example.

### 5. Customization through the native editor

The file `resources/watchface-config.xml` declares the options:

- Three `style` elements: `BionicMedium`, `RobotoCondensedBold`, and `PridiRegular`. If a font is not available, the face uses a standard system font.
- Two `complication` elements with `allowAny="true"`. A complication is one data value that the system supplies.
- `dataColors` and `accentColors` with `allowAny="true"`.

With `allowAny`, the resource file cannot declare a default data type. Thus, `FaceSettings` supplies the defaults: steps, heart rate, white data, and an orange accent.

The editor has no separate font option, so fonts are part of the style. The editor also has only two color options. If a later design needs a third color, that change can add a settings menu on the watch.

`onWatchFaceConfigEdited()` reads the settings again and requests one display update. In the editor, `onTap()` calls `setSelectedComplication()`, and `getComplicationDrawable()` returns the drawing of the selected field. In the editor, `AppBase.onStart()` receives `true` in `:launchedFromWatchFaceSettingsEditor` and the configuration ID in `:configId`.

Alternative: phone settings through `Application.Properties` need the Garmin Connect app and do not show a preview on the watch.

### 6. Data by subscription

`FieldData` subscribes only to the two selected data types. The callback stores the value and does not call `requestUpdate()`. In high-power mode, the next system update comes in one second or less. When the user changes a field, the library calls `unsubscribeFromAllUpdates()` and subscribes again.

The library catches `ComplicationNotFoundException` and shows `--`. It converts metric values to the units in `System.getDeviceSettings()`.

Some data types arrive as raw numbers without a unit, for example seconds after midnight or a weather code. `FieldFormat.formatType()` selects the format from the data type. It puts the 54 Garmin weather conditions into groups with one word of seven characters or less. It rounds the recovery time up to full hours. The high and low temperature arrive as one text, so the function reads the two numbers from the text.

Alternative: direct reads from `ActivityMonitor` and similar modules at each update do more work and support fewer data types.

### 7. Toolchain

- Install the official SDK Manager with `brew install --cask connectiq-sdk-manager`. The owner then accepts the license, signs in, and downloads SDK 9.3.1 and the `fenix8pro47mm` files.
- The `Makefile` pins the SDK version. It finds the SDK through `~/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg`.
- Each jungle file sets `project.typecheck` to strict. The build uses this value and the `-w` flag (warnings). The release build adds `-r` and `-O 2p`, which optimizes for speed.
- The developer key is `~/.garmin/developer_key.der`. The `CIQ_DEVELOPER_KEY` variable can select a different file.

| Command | Result |
| --- | --- |
| `make doctor` | Toolchain report |
| `make build FACE=Starter` | Debug file in `build/` |
| `make run FACE=Starter` | Face in the simulator |
| `make test FACE=Starter` | Library tests and face tests |
| `make device FACE=Starter` | Release file for the watch |

`make test` builds the selected face with its unit tests. This build includes the library tests. The Garmin `barreltest` command cannot build the library, because it does not permit `ComplicationSubscriber`.

`make test` reads the output of `monkeydo` and passes only if it finds the `PASSED` summary, because `monkeydo` exits with code 1 for a pass and for a failure. If no result comes in 60 seconds, the command stops `monkeydo` and reports a failure.

Run one build at a time. Parallel builds of the library write to the same temporary file and can fail.

Alternatives: The community tool `connect-iq-sdk-manager-cli` 0.8.4 can do these downloads without a window. It is not a Garmin product, and it handles the Garmin account password. VS Code alone can build a face, but its steps are not repeatable from the command line.

## Risks / Trade-offs

- [The SDK does not operate with the default Java 25] → `make doctor` compiles nothing, so the first build shows the problem. The `Makefile` accepts `JAVA_HOME`, and Java 21 is available on this Mac.
- [The native editor does not open for a face that the owner copied to the watch] → Resolved. The owner tested this on the watch on December 29, 2026, and the editor works.
- [macOS cannot read the watch storage directly] → Resolved. OpenMTP copies the file, as `docs/install.md` shows. This is not an official Garmin procedure.
- [A data type returns an unknown unit or a long text] → `FieldFormat` shows the value without conversion and limits its length.
- [The simulator does not measure real battery use] → The design limits the work that uses power. The owner records the battery level for 24 hours with the new face and with a Garmin face.
- [One library adds structure before a second face exists] → The library stays at five small modules, and the owner plans more than one face.

## Migration Plan

The project is new, so there is no migration. To go back, delete the new directories and remove the SDK Manager. On the watch, select a different face and remove `Starter`.

[dev]: https://developer.garmin.com/connect-iq/device-reference/fenix8pro47mm/
[compat]: https://developer.garmin.com/connect-iq/compatible-devices/
[wf]: https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFace.html
[amoled]: https://developer.garmin.com/connect-iq/connect-iq-faq/how-do-i-make-a-watch-face-for-amoled-products/
[ux]: https://developer.garmin.com/connect-iq/user-experience-guidelines/watch-faces/
[editor]: https://developer.garmin.com/connect-iq/core-topics/editing-watch-faces-on-device/
[cli]: https://developer.garmin.com/connect-iq/reference-guides/monkey-c-command-line-setup/
