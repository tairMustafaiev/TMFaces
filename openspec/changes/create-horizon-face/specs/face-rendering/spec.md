# Spec Delta

## MODIFIED Requirements

### Requirement: Active display
When the display is in high-power mode, the face SHALL show the time and each data field that has a value. The face SHALL use a black background. A design can put a dark color behind one section of the display.

#### Scenario: Wrist gesture
- **WHEN** the user raises the wrist and the display enters high-power mode
- **THEN** the next system update shows the current time and the current data field values

#### Scenario: Time format
- **WHEN** the watch uses the 12-hour format or the 24-hour format
- **THEN** the face shows the time in the same format

### Requirement: Always-on display
When the display is in low-power mode, the face SHALL show only the time, in light gray and with a thin font, on a black background. A design can also show the weekday and the day of the month in the same color and font.

#### Scenario: Change to low-power mode
- **WHEN** the display changes from high-power mode to low-power mode
- **THEN** the next system update shows only the time, or the time and the date, and no data field, arc, or colored section

#### Scenario: Display off
- **WHEN** the display mode is off
- **THEN** the face draws nothing

### Requirement: Minimum permissions
The face SHALL request the permission to read data fields from the system. The face SHALL request one more permission only if a value of its design needs it. The face SHALL NOT use the network, GPS, sensors, or background processes.

#### Scenario: Permission list
- **WHEN** the owner reads the permission list of `Starter`
- **THEN** the list contains only `ComplicationSubscriber`

#### Scenario: Permission list with the last run
- **WHEN** the owner reads the permission list of `Horizon`
- **THEN** the list contains only `ComplicationSubscriber` and `UserProfile`
