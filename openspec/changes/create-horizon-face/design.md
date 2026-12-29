# Design

## Context

See `proposal.md` for the motivation and `reference.png` for the approved picture. The values in the picture are examples.

These facts limit the design:

- `Starter` is the template. It has the native editor, the display modes, the line mask, and the subscriptions. `docs/new-face.md` has the steps to copy it.
- `FaceSettings.Settings` in the library contains the default values of `Starter`. A second face needs different values.
- `FieldData.Store` subscribes to each data type that it holds. The system permits a limited number of subscriptions, but the documentation does not give the number.
- Garmin supplies a data type for each of the nine values except the last run. `UserProfile.getUserActivityHistory()` supplies the type, start time, and distance of each activity.
- The native editor has one accent color and one data color. The colors in a fixed list can have a text label.
- `Dc.drawBitmap2()` draws an image in one selected color (`:tintColor`).
- Garmin has no command to draw outlined text.
- The display has 65,536 colors, so a soft color change can show visible steps.

## Goals / Non-Goals

**Goals:**

- Match the reference picture on the real display.
- Keep the battery rules of `docs/battery.md`.
- Keep calculations of the design in functions without system calls, so that unit tests can supply all input.

**Non-Goals:**

- A theme engine or a layout engine in the library.
- A pixel copy of the reference picture. The font drawing of the watch is different from the browser that made the picture.

## Decisions

### 1. Structure

```text
faces/Horizon/
  source/HorizonApp.mc            start and editor mode
  source/HorizonEditDelegate.mc   connection to the native editor
  source/HorizonView.mc           positions and drawing
  source/HorizonData.mc           the five fixed values
  source/Theme.mc                 color tables and the low battery colors
  source/Gauge.mc                 calculations for arcs, line, and shadow
  source/Icons.mc                 icon for each data type and weather group
  source/ValueDrawable.mc         one value with its icon and unit
  source/TextFont.mc              font size and position from the height of a digit
  resources/                      strings, icons, editor configuration
  tests/                          unit tests for Theme, Gauge, and Icons
```

`Theme`, `Gauge`, and `Icons` stay in the face, because only this design uses them. Move a module to the library when a second face needs it.

### 2. Default values of each face

`FaceSettings.load()` and `resolve()` get a second parameter with the default `Settings` object of the face. `Starter` supplies its current values, so its behavior does not change.

Alternative: a copy of the module in each face. Then a correction in one face does not reach the other face.

### 3. Four selectable and five fixed values

| Position | Value | Type |
| --- | --- | --- |
| Time section, left, row 1 | Heart rate | Selectable, ID 1 |
| Time section, left, row 2 | Body Battery | Selectable, ID 2 |
| Below the time section, left | Calories | Selectable, ID 3 |
| Below the time section, right | Intensity minutes | Selectable, ID 4 |
| Time section, left, row 3 | Last run | Fixed |
| Top | Next sunrise or sunset | Fixed |
| Above the time section, left | Weather and temperature | Fixed |
| Above the time section, right | Date | Fixed |
| Bottom | Steps | Fixed, belongs to the lower arc |

The calories data type of Garmin contains only the active calories. The owner confirmed this with the values on the watch. Thus, the calories field shows `ActivityMonitor.getInfo().calories`, which is the total of the day.

The last run is not a Garmin data type, so the editor cannot offer it. If the user replaced it, the editor had no entry to select it again.

Each selectable field offers the same ten data types: heart rate, Body Battery, calories, intensity minutes, floors, stress, recovery time, respiration rate, pulse oximeter, and notifications. Each type has an icon in the face. With a fixed list, the resource file can also declare the default of each field.

Alternative: `allowAny`, as in `Starter`. Many data types then have no icon, and long values do not fit in the time section.

### 4. When the face reads data

| Data | Time of the read |
| --- | --- |
| Four selectable values | By subscription, as in `Starter` |
| Steps and step goal | Each update in high-power mode, from `ActivityMonitor.getInfo()` |
| Battery, sun, weather, date | When the minute changes and the display is in high-power mode |
| Last run | In `onShow()` only |

The face reads sun and weather values with `Complications.getComplication()` and does not subscribe to them. This keeps the number of subscriptions at four. `FieldFormat` converts the units and the time format.

The order of the activity history is not documented. Thus, the face goes through the complete history and keeps the run with the latest start time. The system calls `onShow()` when the user comes back from an activity, so a new run appears without a timer.

### 5. Outlined hours

The face draws the hours in white at eight positions around the base position, with a distance of three pixels. Then it draws the hours in the color of the time section at the base position. The result is an outline of three pixels that works with each system font and each background color.

Task 1.1 tests this method first. If the outline looks rough or slow, the alternative is a custom font with outlined digits. That font needs a free font file, because the Garmin fonts are not free to copy, and one image file for each style.

### 6. Arcs and shadow

- The arcs have a radius of 221 pixels and a width of 14 pixels, so that they pass the display edge by one pixel.
- The arcs go two degrees below the time section, and the time section covers them. Thus, each end is horizontal and has no gap.
- The shadow is a black layer over the last 36 pixels of each arc end. It has one line for each pixel row, and the lines become more transparent with the distance from the time section. The lines are only 50 pixels wide, so they cover no text.

The alternative is an arc of many short parts with different colors. The system draws arcs in full degrees only, so that shadow had ten visible steps.

### 7. Colors

| Theme | Accent | Dark part of the arc | Dark part of the line | Time section |
| --- | --- | --- | --- | --- |
| Graphite (default) | `0xCEF252` | `0x37431A` | `0x4A5054` | `0x24282B` |
| Lime | `0xC6F04A` | `0x37431A` | `0x56682A` | `0x20280F` |
| Mint | `0x6FE0B0` | `0x1D4033` | `0x2F6B55` | `0x12332A` |
| Blue | `0x7FD0FF` | `0x1D3A4D` | `0x2F5C78` | `0x12283D` |

The accent color identifies the theme, so each accent must be different. Graphite uses a slightly lighter lime for this reason. Each color has a label in the editor.

| Warning | Line | Dark part of the line | Time section |
| --- | --- | --- | --- |
| 30% or less | `0xFF7A1A` | `0x7A4A1C` | `0x4D2705` |
| 15% or less | `0xFF3030` | `0x8A2C2C` | `0x5A1010` |

The sun arc has the colors of the day: `0xFF7E55` at sunrise, `0xFFC64D` in the morning and in the afternoon, `0xFFEC8A` at noon, and `0xFF6838` at sunset. The face mixes the colors between these times, in steps of three degrees. The dark part has 30% of the same colors.

Fixed colors: heart `0xFF4A5C`, units `0xB8C0C4`, time `0xFFFFFF`. The data color of the editor sets the color of the nine values, with white as the default.

### 8. Positions

All positions are for 454 x 454 pixels. The text size is the size of Bionic Bold in the reference picture. The watch counts a font size as the line height, so `TextFont` calculates it from the height of a digit. Thus, the digits have the same height in each font. Pridi is wider, so its time is approximately 10% smaller.

| Element | Position | Size |
| --- | --- | --- |
| Time section | y 152 to 302, full width | |
| Hours and minutes | right edge x 420, same baseline | 130 and 106 |
| Seconds | right edge x 420, center y 174 | 28 |
| Battery line | x 166, y 286 | 254 x 8, round ends |
| Values in the time section | x 30, center y 179, 223, and 267 | 34 |
| Sun event | center 227, 66 | 39 |
| Weather, date | center 142, 121 and 312, 121 | 36 |
| Calories, intensity minutes | center 142, 334 and 312, 334 | 36 |
| Steps | center 227, 388 | 44 |
| Sun | radius 221 from the display center, from 60 degrees left to 60 degrees right of the top | radius 7, with five rays around the front |
| Always-on time, date | center 227, 215 and 227, 300 | 140 and 32 |

### 9. Icons

Each icon is an SVG file with white lines in `resources/drawables/`. The resource compiler makes one image for each file. `drawBitmap2()` applies the color at drawing time, so one image serves all themes and the low battery warning. The command needs `automaticPalette="false"` in the resource file, because it does not accept an image with a color palette. The icons also need `packingFormat="png"`, because the default format does not keep their soft edges.

`ValueDrawable.setType()` sets the icon and the unit of a selectable field together. The editor can draw a field before the next update of the face, so a separate change of the icon shows a wrong pair. The face needs 22 icons: ten for the selectable types, four for the fixed values, and eight for the weather groups.

The icons are original drawings for this project, so no third-party license applies.

### 10. Drawing work

The first version drew all elements at each update, and one drawing took 20 to 25 ms in the simulator. The limit is 15 ms, approximately three times the value of `Starter`.

Thus, the face keeps the slow parts in a `BufferedBitmap` (an image in memory): both arcs, the time section, the time, the battery line, the date, the sun event, the weather, and the last run. The face draws this image again when the minute changes, when the step arc grows by 0.5%, or after an edit. At each other update, it copies the image and draws only the seconds, the steps, and the four selectable values. This takes 11 to 14 ms. A new drawing of the image takes 22 to 30 ms more, usually one time each minute.

The image is in the graphics memory of the system, not in the memory of the face. The system can remove it, and then the face makes it again.

### 11. Always-on display

The face uses the method of `Starter`: `RobotoCondensedRegular`, `0xAAAAAA`, the position offset, and the line mask. The date gets the same offset and mask.

## Risks / Trade-offs

- [The outline looks rough on the watch] → Task 1.1 tests it before all other work. Decision 5 has an alternative.
- [The shadow shows visible steps on the real display] → The owner looks at it on the watch. If steps are visible, use fewer and larger steps.
- [The editor shows graphite and lime as almost the same color] → Task 1.2 tests the labels. If the editor shows no labels, graphite gets white as its accent, after approval by the owner.
- [Three values change in width, for example a heart rate of 138 or a run of 21.1 km] → The unit test and the simulator use the widest values.
- [The activity history is empty after a restart or limited in length] → The face shows `--`. The documentation does not give the length of the history.
- [More lit pixels use more battery than `Starter`] → The 24-hour battery test compares `Horizon` with a Garmin face.

## Migration Plan

`Horizon` has its own application ID, so the watch can hold it together with `Starter`. To go back, select a different face on the watch and delete `Horizon`. The change of the library is compatible with `Starter` after the update in task 2.1.
