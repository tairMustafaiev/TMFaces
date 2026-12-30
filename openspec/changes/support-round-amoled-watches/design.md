# Design

## Context

See `proposal.md` for the motivation and the list of models. The analysis used SDK 9.3.1 and the device files of December 2026. These facts limit the design:

- All 22 models have API level 6.0, 16-bit color, a touch display, and a memory limit of 131,072 bytes for a watch face.
- An unchanged copy of `Horizon` compiled for all 22 models and for the Forerunner 70. On the Forerunner 70, the face stopped with the error `Could not find symbol 'setFill'`. Thus, a build does not prove that a model works.
- `HorizonView` and `ValueDrawable` contain fixed pixel values for a display of 454 x 454 pixels.
- `RobotoCondensedBold`, `RobotoCondensedRegular`, and `RobotoRegular` are available on all 22 models. The other fonts are not, as the table in decision 4 shows.
- The two Approach S72 models have a `BionicBold` font that contains digits only, without letters.
- The graphics memory is 2 MB on `fr170` and `fr170m`. It is 3 MB or more on the other models.
- The owner has one watch, the fēnix 8 Pro 47 mm. All other models are tested only in the simulator.

## Goals / Non-Goals

**Goals:**

- Keep one drawing path for all display sizes.
- Keep the picture on the current watch identical.
- Make a new round display size a change of the product list, not of the drawing code.

**Non-Goals:**

- A layout engine for rectangular displays.
- A different design for small displays.
- A change of `Starter`, which already calculates its positions from the display size.

## Decisions

### 1. Two releases

Release 1.1.0 needs no change of the drawing code, because its seven models have the same display size and the same fonts. Release 1.2.0 contains the scale and the fonts. Thus, a problem in the new layout cannot delay the first group.

Alternative: one release with all models. It is less work in the store, but the users of the first group wait longer.

### 2. One scale factor

A new module, `Layout`, changes a design value to pixels: `value * width / 454`, rounded to the nearest whole number. The constants in `HorizonView` keep their current values and become design values. The view calculates the values that it needs each second one time, before the first drawing. The slow parts and the always-on display calculate their values while they draw, one time each minute.

The scale applies to all positions, widths, and digit heights. It also applies to the time outline, the shadow, the rays of the sun, and the gaps in `ValueDrawable`. At a width of 454, each result is equal to the design value. A unit test proves this, so the current watch keeps its picture. The radius of the arcs comes from the center and the line width, so rounding cannot make a gap at the edge.

`Layout` contains no system calls, so unit tests can supply each display width. It stays in the face, because only this design uses it.

Alternatives: One source file with constants for each size gives four copies of the same design. Values in percent are difficult to compare with the reference picture.

### 3. Always-on display

The position offset stays at a maximum of four pixels on each display, because Garmin gives this limit in pixels. The row mask uses the scaled height of the digits plus the offset. Thus, the mask always covers the full text.

### 4. Fonts with a replacement

| Style ID | Style | First font | Replacement | Models that use the replacement |
| --- | --- | --- | --- | --- |
| 0 | Bionic | `BionicBold` | None. The editor does not offer the style | The five Forerunner models and the two Approach S72 models |
| 1 | Condensed | `RobotoCondensedBold` | None | None |
| 2 | Roboto | `RobotoMedium` | `RobotoRegular` | Forerunner, Approach S72, `venu441mm`, `vivoactive6` |
| 3 | Pridi | `PridiRegular` | `PridiRegularGarmin` | The two Approach S72 models |

Each font has its own ratio between the digit height and the line height. Thus, `Style` contains a list of fonts, each with its ratio, and `TextFont` tries them in this order. `getVectorFont()` also accepts a list of names, but it does not tell the face which font it selected. The face then cannot know the ratio.

The font files of Garmin give the ratios. `RobotoRegular` has the ratio 0.61, the same as the other Roboto fonts. `PridiRegularGarmin` has the ratio 0.491.

If no font of the list is available, the system font stays as the last fallback. No supported model needs it, and a unit test proves this for each model.

### 5. Style list for watches without Bionic Bold

The five Forerunner models do not have `BionicBold`. On the two Approach S72 models, the font has no letters, so it cannot show the weekday and the units. A second `watchface-config.xml` for these models leaves out style 0 and makes style 1 the default. The file is in one shared directory, and `monkey.jungle` adds this directory to the resource path of the seven models. A test build showed that the compiler uses the file only for the models that name the directory.

The style IDs keep their meaning on each watch. If the system supplies no selection, the style ID is 0. The `Styles` module then uses the default style of the watch. Annotations in `monkey.jungle` select this default for each model.

The two configuration files contain the same data types and colors. A change in one file also needs a change in the other file, so `make build-all` compares them before the first build.

Alternative: a `resources-<device ID>` directory for each model needs seven copies of the file.

### 6. Icons

The resource compiler makes each icon in the correct size from the same SVG file. The attributes `scaleX` with a percentage and `scaleRelativeTo="screen"` set the size relative to the display width. A test build accepted a percentage and rejected a decimal number such as `0.066`.

| Size at 454 pixels | Percentage |
| --- | --- |
| 30 | 6.61% |
| 32 | 7.05% |
| 33 | 7.27% |
| 36 | 7.93% |

A unit test compares the result with `Layout.scale()` on each model, because the compiler can round the size in a different way.

Alternative: scale the icon while the face draws. This is more work at each update, and the edges lose quality.

The launcher icon needs 65, 60, or 54 pixels. The compiler scales a wrong size, but it shows a warning, and the build must have no warnings. Thus, the directories `resources-round-416x416` and `resources-round-390x390` contain their own launcher icon.

### 7. Commands

`DEVICE` becomes a public option of the `Makefile`, with `fenix8pro47mm` as the default. The commands read the permitted device IDs from the manifest of the face, so there is no second list. The output names contain the device ID, for example `build/device/Horizon-fr970.prg`. The new command `make build-all` builds each model one after the other, because parallel builds of the library can fail.

### 8. Test models

A complete simulator test for each of the 22 models repeats the same result many times. These seven models cover each combination of display size and fonts:

| Model | Display | Reason |
| --- | --- | --- |
| `fenix8pro47mm` | 454 | Current watch, all fonts |
| `fr970` | 454 | No Bionic Bold |
| `approachs7247mm` | 454 | Different name for Pridi, Bionic Bold without letters |
| `fenix9pro51mm` | 466 | Largest display |
| `fenix843mm` | 416 | All fonts |
| `fr170` | 390 | No Bionic Bold, smallest graphics memory |
| `venu441mm` | 390 | Bionic Bold, but no Roboto Medium |

The examination of the picture and of the data types uses these models. The build and the unit tests run for all 22 models. One unit test draws the complete face, because the compiler does not find a missing drawing command.

The terminal cannot make pictures of the simulator. Thus, a measurement copy of the face records each drawing command with its position, size, color, and text. This comparison is more exact than a picture. The drawing commands of two versions must be equal.

### 9. Data that is not available

The face keeps the same ten data types on each watch. The library already shows `--` for a data type that the watch does not supply. A list of data types for each model needs information that the device files do not contain.

### 10. Promise to the user

The store text and the README name the supported watches. The README also says which watch the owner tested with the real hardware, and that the other watches were tested in the simulator.

## Risks / Trade-offs

- [The face is different on a real watch than in the simulator] → The README asks users to open an issue. If a problem has no quick solution, the owner removes the model from the next version.
- [Small text is difficult to read on 390 pixels] → The digits are 20 pixels high, and the units are 12 pixels high. The owner examines the pictures from the simulator. If the unit is too small, it gets a minimum size.
- [Rounding moves elements by one pixel, for example a gap at an arc end] → The arcs continue below the time section. The owner compares each display size with the reference picture.
- [The image in memory does not fit in 2 MB of graphics memory] → The image needs approximately 0.3 MB at 390 pixels. If the system supplies no image, the face already draws without it.
- [A user sees `--` for a data type that the watch never supplies] → The user can select a different data type.
- [The change `create-horizon-face` is still open] → This change does not modify the requirements that the open change modifies. Archive the open change first.

## Migration Plan

1. Wait until Garmin completes the review of version 1.0.0.
2. Upload 1.2.0 as a new version of the same app, with the same application ID and key.

The owner did not upload 1.1.0. The simulator tests of 1.2.0 were complete before the review of 1.0.0 ended, and 1.2.0 contains all models of 1.1.0.

Users keep their configuration, because the application ID and the style IDs do not change. To go back, upload a new version without the models that have a problem.
