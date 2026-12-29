# Tasks

Run one build at a time. Parallel builds of the library can fail.

## 1. Tests of the open technical points

- [x] 1.1 Copy `Starter` to `faces/Horizon` with the steps in `docs/new-face.md`. Draw the outlined hours in all four fonts. Make sure that `make build FACE=Horizon` reports no warnings and that the owner accepts the outline in the simulator
- [x] 1.2 Declare the four accent colors with labels in `watchface-config.xml`. Make sure that the owner can identify graphite and lime in the simulator editor, and that the face receives two different color values
- [x] 1.3 Read the activity history with the `UserProfile` permission. Make sure that the build passes the strict type check and that the face shows `--` if the simulator supplies no run

## 2. Shared library

- [x] 2.1 Add the default values of the face as a parameter of `FaceSettings`, and update `Starter` and the tests. Make sure that `make test FACE=Starter` passes and that the default values of `Starter` do not change
- [x] 2.2 Add a function to `FieldData` that reads one formatted value without a subscription. Make sure that a unit test covers a data type that is not available
- [x] 2.3 Update `docs/new-face.md` with the new parameter. Make sure that the documented steps build a temporary face

## 3. Design modules

- [x] 3.1 Write `Theme` with the four themes and the two warnings. Make sure that unit tests cover the levels 31%, 30%, 16%, and 15%, and an unknown accent color
- [x] 3.2 Write `Gauge` for the sun arc, the step arc, the battery line, and the shadow colors. Make sure that unit tests cover day, night, no sun data, no step goal, and more steps than the goal
- [x] 3.3 Draw the 22 icons as SVG files and write `Icons`. Make sure that a unit test covers each of the weather conditions and each of the ten data types
- [x] 3.4 Write `HorizonData` for the five fixed values. Make sure that unit tests cover the next sun event and the selection of the most recent run

## 4. Face

- [x] 4.1 Draw the time section, the time, the seconds, and the battery line. Make sure that the widest time fits in all four fonts
- [x] 4.2 Draw both arcs with the shadow and the sun. Make sure that no gap is visible at the display edge and at the time section
- [x] 4.3 Draw the nine values with icons. Make sure that the widest values do not touch another element in all four fonts
- [x] 4.4 Add the always-on display with the time and the date. Make sure that only gray text is visible in low-power mode
- [x] 4.5 Connect the editor: four styles, four data fields, four accent colors, and the data color. Make sure that each selection shows immediately and that a touch selects each data field
- [ ] 4.6 Set the name and a launcher icon for the face. Make sure that the owner confirms the name and that both are visible in the simulator
- [x] 4.7 Add `Horizon` to `README.md`. Make sure that each command in the text works as written

## 5. Integration checks

- [x] 5.1 Compare the simulator with `reference.png` for each theme, both warnings, night, and the always-on display. Make sure that the owner accepts the result
- [x] 5.2 Measure the drawing time and the peak memory. Make sure that one drawing takes 15 ms or less and that the peak memory is 98,304 bytes or less, or use the image in memory from design decision 10
- [x] 5.3 Run the 24-hour burn-in simulation. Make sure that the simulator reports no burn-in and a luminance of less than 10%
- [x] 5.4 Add the values of tasks 5.2 and 5.3 to `docs/battery.md`. Make sure that the document gives the method for each value
- [x] 5.5 Run `make doctor`, `make test`, and `make device` for `Horizon`, and `make test` for `Starter`. Make sure that each command exits with code 0
- [x] 5.6 Owner action: copy the face to the watch with `docs/install.md`. Make sure that the shadows, the outline, the editor, and the last run are correct on the real display
- [ ] 5.7 Owner action: record the battery level for 24 hours with `Horizon` and for 24 hours with a Garmin face, with the same display settings. Make sure that `docs/battery.md` contains both values

## Workflow follow-up

- Archive `init-watchface-workspace` before this change, because this change modifies two of its specs.
