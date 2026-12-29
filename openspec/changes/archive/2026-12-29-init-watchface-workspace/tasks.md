# Tasks

Groups 3 and 4 do not share files. After group 2, two subagents can do them in parallel.

## 1. Toolchain

- [x] 1.1 Install the SDK Manager with `brew install --cask connectiq-sdk-manager`, and make sure that `/Applications/SdkManager.app` exists
- [x] 1.2 Owner action: accept the Garmin license, sign in, and download SDK 9.3.1 and the `fenix8pro47mm` files. Make sure that `current-sdk.cfg` points to 9.3.1 and that the `Devices/fenix8pro47mm` directory exists
- [x] 1.3 Make a developer key at `~/.garmin/developer_key.der` with `openssl`, only if no key exists. Make sure that only the owner can read the file
- [x] 1.4 Install the `garmin.monkey-c` extension in VS Code, and make sure that `code --list-extensions` shows it

## 2. Workspace

- [x] 2.1 Run `git init`, and add a `.gitignore` file for `build/`, `*.prg`, `*.iq`, `*.der`, and `*.pem`. Make sure that `git status` does not list a test `.der` file
- [x] 2.2 Add the `Makefile` with the `doctor` target. Make sure that it exits with code 0 now, and with a different code when `CIQ_DEVELOPER_KEY` points to a missing file
- [x] 2.3 Add the `build`, `run`, `test`, and `device` targets with the `FACE` variable. Make sure that an unknown face name stops the build and lists the available faces
- [x] 2.4 Add `.vscode/extensions.json` and `.vscode/settings.json` with the key path and strict type checks. Make sure that both files are valid JSON
- [x] 2.5 Write `docs/setup.md` and a short `README.md`. Make sure that each command in them runs as written

## 3. FaceKit library

- [x] 3.1 Add the barrel manifest with the five annotations and the `ComplicationSubscriber` permission, and add its jungle file. Make sure that `barrelbuild` reports no errors
- [x] 3.2 Add `BurnIn` with unit tests. Make sure that the tests prove a four-pixel maximum and a new position each minute
- [x] 3.3 Add `FieldFormat` with unit tests. Make sure that the tests cover each Garmin unit type, metric and statute units, text values, unknown units, and `null`
- [x] 3.4 Add `FaceFonts` with a fallback font. Make sure that a unit test with an unknown font name returns a usable font
- [x] 3.5 Add `FaceSettings` with default values. Make sure that a unit test with empty settings returns steps, heart rate, white, orange, and style 0
- [x] 3.6 Add `FieldData` with subscription and error handling. Make sure that a unit test with an unavailable data type returns no value and does not stop the program
- [x] 3.7 Add readable formats for sunrise, sunset, race predictions, recovery time, and weather. Make sure that unit tests cover each format, both time formats, all weather conditions, and `null`
- [x] 3.8 Shorten the high and low temperature to a form such as `12/3`. Make sure that unit tests cover negative values, degree signs, and a missing value

## 4. Starter project files

- [x] 4.1 Add `faces/Starter/manifest.xml` with a new UUID, the `fenix8pro47mm` product, API level 5.1.0 as the minimum, and one permission. Make sure that the permission list contains only `ComplicationSubscriber`
- [x] 4.2 Add the strings, a 65 x 65 launcher icon, and `watchface-config.xml` with three styles, two data fields, and two color options. Make sure that all of the XML files are valid
- [x] 4.3 Add `monkey.jungle` with the library path and strict type checks. Make sure that the paths point to files that exist after group 3

## 5. Starter face

- [x] 5.1 Add the application class and a view that draws the time in high-power mode. Make sure that `make build` reports no warnings and that the simulator shows the correct time in 12-hour and 24-hour format
- [x] 5.2 Add the two data fields and the accent elements. Make sure that the simulator shows steps and heart rate in the default colors
- [x] 5.3 Add the low-power path and the display-off path. Make sure that the simulator shows only the light gray time after the change to low-power mode
- [x] 5.4 Add the editor delegate methods. Make sure that each style, data field, and color selection in the simulator shows immediately and stays after a restart
- [x] 5.5 Write `docs/new-face.md`. Follow its steps to make a temporary second face, make sure that it builds and that no `Starter` file changed, and then delete the temporary face

## 6. Battery and memory measurements

- [x] 6.1 Run the 24-hour burn-in simulation for the low-power display. Make sure that it reports no violation and that less than 10% of the pixels are lit
- [x] 6.2 Record the peak memory for all three styles. Make sure that the value is 98,304 bytes or less
- [x] 6.3 Record the drawing time for both modes with a timer in a measurement copy. Make sure that no font load or editor configuration read occurs in `onUpdate()`
- [x] 6.4 Write `docs/battery.md` with the drawing rules and the measured values. Make sure that each rule has a link to its Garmin source

## 7. Integration on the watch

- [x] 7.1 Run `make doctor`, `make test`, and `make device`. Make sure that each command exits with code 0
- [x] 7.2 Owner action: copy the release file to `GARMIN/APPS` on the watch. Make sure that the face starts and that the native editor changes each setting
- [x] 7.3 Write `docs/install.md` with the procedure that worked in task 7.2. Make sure that it names the copy tool and the necessary watch settings

The 24-hour battery test is now task 5.7 of the `create-horizon-face` change, because the owner wants to test the real face.
