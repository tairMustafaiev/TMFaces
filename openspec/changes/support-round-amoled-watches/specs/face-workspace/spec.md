# Spec Delta

## MODIFIED Requirements

### Requirement: Toolchain report
The workspace SHALL supply a command that examines each required tool and reports each missing or incorrect item. The required items are Java 11 or later, the pinned SDK version, and the developer key. The device files for each model of the selected face are also required.

#### Scenario: Complete toolchain
- **WHEN** all of the required items are present and the owner runs the toolchain command
- **THEN** the command shows each item with its version or path and exits with code 0

#### Scenario: Missing item
- **WHEN** one required item is absent or has an incorrect version
- **THEN** the command names the item, gives the corrective action, and exits with a code other than 0

#### Scenario: Missing device files
- **WHEN** the selected face supports a model and the device files of that model are absent
- **THEN** the command names the device ID and exits with a code other than 0

### Requirement: Build one selected face
The workspace SHALL build one face, selected by name, for one model, selected by device ID. If the owner gives no device ID, the workspace SHALL use `fenix8pro47mm`. The build SHALL use strict type checks.

#### Scenario: Successful build
- **WHEN** the owner builds a face that has no errors
- **THEN** the workspace writes one signed `.prg` file for that face and the compiler reports no warnings

#### Scenario: Different model
- **WHEN** the owner builds `Horizon` with the device ID `fr970`
- **THEN** the workspace writes a file for that model, and the file name contains the face name and the device ID

#### Scenario: Type error
- **WHEN** the source of the face contains a type error
- **THEN** the build stops, shows the compiler error, and exits with a code other than 0

#### Scenario: Unknown face name
- **WHEN** the owner gives a face name that does not exist
- **THEN** the build stops and lists the names of the available faces

#### Scenario: Unsupported model
- **WHEN** the owner gives a device ID that is not in the product list of the face
- **THEN** the build stops and lists the device IDs of that face

### Requirement: Automated unit tests
The workspace SHALL supply a command that runs all unit tests of the shared library and the selected face. The tests SHALL run in the Garmin simulator for the selected model.

#### Scenario: All tests pass
- **WHEN** each unit test passes
- **THEN** the command shows the test results and exits with code 0

#### Scenario: One test fails
- **WHEN** one or more unit tests fail
- **THEN** the command shows the failed test and exits with a code other than 0

#### Scenario: No test result
- **WHEN** the simulator stops or returns no test summary
- **THEN** the command reports a failure and exits with a code other than 0

### Requirement: File for the watch
The workspace SHALL supply a command that makes an optimized release file for the selected model. The release file SHALL contain no debug information and no unit tests.

#### Scenario: Install on the watch
- **WHEN** the owner copies the release file to the `GARMIN/APPS` directory of the watch and disconnects the watch
- **THEN** the face is available in the watch face list and starts without an error

## ADDED Requirements

### Requirement: Build for all models of a face
The workspace SHALL supply a command that builds the selected face for each model in its product list.

#### Scenario: All builds pass
- **WHEN** the face builds without errors and without warnings for each model
- **THEN** the command shows each device ID with its result and exits with code 0

#### Scenario: One build fails
- **WHEN** the build for one model reports an error or a warning
- **THEN** the command names the device ID, continues with the other models, and exits with a code other than 0
