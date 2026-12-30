# face-workspace Specification

## Purpose
Gives the owner one repeatable way to build, test, and package watch faces for round Garmin AMOLED watches from the command line.

## Requirements

### Requirement: Toolchain report
The workspace SHALL supply a command that examines each required tool and reports each missing or incorrect item. The required items are Java 11 or later, the pinned SDK version, the `fenix8pro47mm` device files, and the developer key.

#### Scenario: Complete toolchain
- **WHEN** all of the required items are present and the owner runs the toolchain command
- **THEN** the command shows each item with its version or path and exits with code 0

#### Scenario: Missing item
- **WHEN** one required item is absent or has an incorrect version
- **THEN** the command names the item, gives the corrective action, and exits with a code other than 0

### Requirement: Build one selected face
The workspace SHALL build one face, selected by name, for the `fenix8pro47mm` device. The build SHALL use strict type checks.

#### Scenario: Successful build
- **WHEN** the owner builds a face that has no errors
- **THEN** the workspace writes one signed `.prg` file for that face and the compiler reports no warnings

#### Scenario: Type error
- **WHEN** the source of the face contains a type error
- **THEN** the build stops, shows the compiler error, and exits with a code other than 0

#### Scenario: Unknown face name
- **WHEN** the owner gives a face name that does not exist
- **THEN** the build stops and lists the names of the available faces

### Requirement: Independent faces
The workspace SHALL let each face have its own identity, design, and resources. The faces SHALL share common code from one library.

#### Scenario: Add a second face
- **WHEN** the owner follows the documented steps to add a face
- **THEN** the new face builds with the same commands and no file of an existing face changes

### Requirement: Automated unit tests
The workspace SHALL supply a command that runs all unit tests of the shared library and the selected face in the Garmin simulator.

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
The workspace SHALL supply a command that makes an optimized release file for the watch. The release file SHALL contain no debug information and no unit tests.

#### Scenario: Install on the watch
- **WHEN** the owner copies the release file to the `GARMIN/APPS` directory of the watch and disconnects the watch
- **THEN** the face is available in the watch face list and starts without an error

### Requirement: Developer key protection
The workspace SHALL read the developer key from a location outside the repository. The version control configuration SHALL ignore key files and build output.

#### Scenario: Key file in the repository directory
- **WHEN** a `.der` or `.pem` file is present in the repository directory
- **THEN** version control does not list the file as a file to add
