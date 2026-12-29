# face-rendering Specification

## Purpose
Defines what a watch face draws in each display mode, and sets the limits that keep battery use low and prevent damage to the AMOLED display.

## Requirements

### Requirement: Active display
When the display is in high-power mode, the face SHALL show the time and each data field that has a value. The face SHALL use a black background.

#### Scenario: Wrist gesture
- **WHEN** the user raises the wrist and the display enters high-power mode
- **THEN** the next system update shows the current time and the current data field values

#### Scenario: Time format
- **WHEN** the watch uses the 12-hour format or the 24-hour format
- **THEN** the face shows the time in the same format

### Requirement: Always-on display
When the display is in low-power mode, the face SHALL show only the time, in light gray and with a thin font, on a black background.

#### Scenario: Change to low-power mode
- **WHEN** the display changes from high-power mode to low-power mode
- **THEN** the next system update shows only the time and no data field

#### Scenario: Display off
- **WHEN** the display mode is off
- **THEN** the face draws nothing

### Requirement: Burn-in protection
In low-power mode, the face SHALL light less than 10% of the display pixels. The face SHALL move the time by a maximum of four pixels in each direction from its base position, and the position SHALL change each minute.

#### Scenario: Simulated day
- **WHEN** the owner runs the 24-hour burn-in simulation of the Garmin simulator
- **THEN** the simulation reports no burn-in violation

#### Scenario: Widest time
- **WHEN** the face shows the time that lights the most pixels
- **THEN** less than 10% of the display pixels are lit

### Requirement: No work between system updates
The face SHALL draw only when the system requests an update or when the user edits the face. The face SHALL NOT start timers or animations, and SHALL NOT use partial updates.

#### Scenario: Low-power mode
- **WHEN** the display stays in low-power mode for five minutes
- **THEN** the face draws a maximum of one time each minute

#### Scenario: New data in low-power mode
- **WHEN** a data field value changes in low-power mode
- **THEN** the face stores the value and does not request a display update

### Requirement: Minimum permissions
The face SHALL request only the permission to read data fields from the system. The face SHALL NOT use the network, GPS, sensors, or background processes.

#### Scenario: Permission list
- **WHEN** the owner reads the permission list of the face
- **THEN** the list contains only `ComplicationSubscriber`

### Requirement: Memory limit
The peak memory use of the face SHALL be 98,304 bytes or less. This is 75% of the 131,072 bytes that the watch permits for a watch face.

#### Scenario: Peak memory
- **WHEN** the face runs in the simulator, changes display mode, and goes through each font style
- **THEN** the simulator shows a peak memory of 98,304 bytes or less
