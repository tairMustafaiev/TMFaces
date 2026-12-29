# Proposal

## Why

The `Starter` face proved that the native editor, the battery rules, and the installation work on the watch. The owner now has a design for the first real face. This change builds that face, with the working name `Horizon`.

## What Changes

- Add the `Horizon` watch face. The picture `reference.png` in this directory is the approved design.
- Show the time in a flat colored section across the center of the display. The hours are outlined digits and the minutes are solid digits.
- Show nine values: sunrise or sunset, weather, date, heart rate, Body Battery, last run, calories, intensity minutes, and steps.
- Show the position of the sun on the upper arc and the progress to the step goal on the lower arc. Both arcs touch the edge of the display and have a shadow where they go under the time section.
- Show the watch battery as a line below the time. At 30% the time section becomes orange, and at 15% it becomes red.
- Add four color themes: graphite with lime as the default, lime, mint, and blue.
- Add four font styles: Bionic Bold as the default, Roboto Condensed Bold, Roboto Medium, and Pridi.
- Let the user change four of the nine values in the native editor. The other five have a fixed position, because an arc or a special format belongs to them.
- Show the time and the date on the always-on display.
- Let each face set its own default values in the shared library. `Starter` keeps its current values.
- Move the 24-hour battery test from the `init-watchface-workspace` change to this change.

Out of scope:

- A settings menu on the watch or in the phone app.
- Support for other watch models.
- Publication in the Connect IQ Store.

## Capabilities

### New Capabilities

- `horizon-face`: What the `Horizon` face shows, and how its arcs, battery line, themes, and icons behave.

### Modified Capabilities

- `face-rendering`: The rules for the background, the always-on display, and the permissions become general enough for more than one design.
- `face-customization`: The number of data fields, the font styles, and the default values become a choice of each face.

These two capabilities come from the `init-watchface-workspace` change. Archive that change first.

## Impact

- New directory: `faces/Horizon/`.
- Changed library modules: `FaceSettings` (default values of each face) and `FieldData` (values without a subscription). `Starter` changes only where it uses them.
- New permission for `Horizon` only: `UserProfile`, to read the distance of the last run.
- Changed documents: `README.md`, `docs/battery.md`, and `docs/new-face.md`.
- Owner actions: the owner copies the face to the watch, looks at the shadows and colors on the real display, and records the battery level.
