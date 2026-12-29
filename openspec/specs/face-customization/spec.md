# face-customization Specification

## Purpose
Lets the user change the data fields, colors, and font style of a face on the watch itself, with the same editor that Garmin faces use.

## Requirements

### Requirement: Native editor support
The face SHALL be editable in the native watch face editor of the watch. The face SHALL NOT supply a separate settings screen.

#### Scenario: Open the editor
- **WHEN** the user selects the face in the watch face list and starts the editor
- **THEN** the editor offers the font style, the data fields, the data color, and the accent color

### Requirement: Selectable data fields
The face SHALL have two data fields. Each data field SHALL accept any data type that the watch supplies, which includes data from other Connect IQ apps.

#### Scenario: Change one data field
- **WHEN** the user selects a new data type for one data field
- **THEN** that data field shows the new data type and the other data field does not change

#### Scenario: Select a data field by touch
- **WHEN** the user touches a data field in the editor
- **THEN** the editor selects that data field

### Requirement: Selectable colors
The face SHALL apply the data color to the data field values. The face SHALL apply the accent color to the accent elements of the design.

#### Scenario: Change the data color
- **WHEN** the user selects a new data color
- **THEN** the data field values use the new color and the accent elements do not change

#### Scenario: Change the accent color
- **WHEN** the user selects a new accent color
- **THEN** the accent elements use the new color and the data field values do not change

### Requirement: Selectable font style
The face SHALL offer three font styles. Each font style SHALL set the font of the time and the font of the data fields.

#### Scenario: Change the font style
- **WHEN** the user selects a different font style
- **THEN** the time and the data fields use the fonts of that style, and all text stays inside the round display

### Requirement: Default configuration
The face SHALL use a default value for each setting that has no user selection. The default data fields are steps and heart rate.

#### Scenario: First start
- **WHEN** the user starts the face for the first time and made no selection
- **THEN** the face shows steps and heart rate in the default colors and the default font style

### Requirement: Immediate and permanent selection
The face SHALL show each edit immediately. The face SHALL use the saved selection after a restart.

#### Scenario: Preview during an edit
- **WHEN** the user changes a setting in the editor
- **THEN** the next display update shows the change

#### Scenario: Restart
- **WHEN** the user saves the selection and then starts a different face and comes back
- **THEN** the face shows the saved selection

### Requirement: Units and missing data
The face SHALL show each value in the units that the user selected on the watch. If a data field has no value, the face SHALL show two hyphens.

#### Scenario: Statute units
- **WHEN** the watch uses statute units and a data field shows a distance of 1,609 meters
- **THEN** the data field shows the distance as 1.0 miles

#### Scenario: No value
- **WHEN** the system supplies no value for a data field
- **THEN** the data field shows `--` and the face continues to operate

#### Scenario: Removed data source
- **WHEN** the user removes the app that supplies the data of a data field
- **THEN** the data field shows `--` and the face continues to operate

### Requirement: Readable times and weather
The face SHALL show sunrise and sunset as a time of day in the time format of the watch. The face SHALL show a race prediction as a duration, the recovery time in hours, and the weather as one short English word.

#### Scenario: Sunset
- **WHEN** a data field shows a sunset that is 63,000 seconds after midnight
- **THEN** the data field shows `17:30` in the 24-hour format and `5:30` in the 12-hour format

#### Scenario: Race prediction
- **WHEN** a data field shows a race prediction of 6,727 seconds
- **THEN** the data field shows `1:52:07`

#### Scenario: Recovery time
- **WHEN** a data field shows a recovery time of 290 minutes
- **THEN** the data field shows `5h`

#### Scenario: Weather
- **WHEN** a data field shows the current weather or a forecast, and the condition is heavy rain
- **THEN** the data field shows `Rain`

#### Scenario: Unknown weather
- **WHEN** the weather condition is unknown
- **THEN** the data field shows `--`

### Requirement: Short high and low temperature
The face SHALL show the high and low temperature as two numbers with a slash between them. If one of the two numbers is missing, the face SHALL show two hyphens.

#### Scenario: High and low temperature
- **WHEN** the system supplies the text `H 12 / L -3`
- **THEN** the data field shows `12/-3`

#### Scenario: Missing low temperature
- **WHEN** the text from the system contains only one number
- **THEN** the data field shows `--`
