# Spec Delta

## MODIFIED Requirements

### Requirement: Selectable data fields
The face SHALL have two or more data fields that the user can change. Each of these data fields SHALL accept any data type that the watch supplies, or a list of data types that the face defines. `Starter` has two data fields for any data type, which includes data from other Connect IQ apps. `Horizon` has four data fields with a list of ten data types.

#### Scenario: Change one data field
- **WHEN** the user selects a new data type for one data field
- **THEN** that data field shows the new data type and the other data fields do not change

#### Scenario: Select a data field by touch
- **WHEN** the user touches a data field in the editor
- **THEN** the editor selects that data field

#### Scenario: Data types with an icon
- **WHEN** the user opens the list of data types for a data field of `Horizon`
- **THEN** the list contains only data types that have an icon in this face

### Requirement: Selectable font style
The face SHALL offer three or more font styles. Each font style SHALL set the font of the time and the font of the data fields.

#### Scenario: Change the font style
- **WHEN** the user selects a different font style
- **THEN** the time and the data fields use the fonts of that style, and all text stays inside the round display

### Requirement: Default configuration
The face SHALL use its own default value for each setting that has no user selection. The default data fields of `Starter` are steps and heart rate. The default data fields of `Horizon` are heart rate, Body Battery, calories, and intensity minutes.

#### Scenario: First start
- **WHEN** the user starts the face for the first time and made no selection
- **THEN** the face shows its default data fields in the default colors and the default font style
