# Spec Delta

## Purpose

Defines what the `Horizon` watch face shows, and how its arcs, battery line, color themes, and icons react to the data of the watch.

## ADDED Requirements

### Requirement: Time section
The face SHALL show the time in a flat section of one color that goes across the full width of the display. The hours SHALL be outlined digits and the minutes SHALL be solid digits.

#### Scenario: Time in the active display
- **WHEN** the display is in high-power mode at 10:41
- **THEN** the time section shows `10` as an outline and `41` as solid digits

#### Scenario: Widest time
- **WHEN** the face shows the widest time in each font style
- **THEN** the digits do not touch the values on the left side or the edge of the display

### Requirement: Seconds
The face SHALL show the seconds in the time section only while the display is in high-power mode.

#### Scenario: Seconds after a wrist gesture
- **WHEN** the display is in high-power mode
- **THEN** the seconds change with each system update

### Requirement: Nine values
The face SHALL show sunrise or sunset, weather, date, heart rate, Body Battery, last run, calories, intensity minutes, and steps, each at the position in the reference picture. Each value except the date SHALL have an icon. The calories SHALL be the total of the day, with the resting calories.

#### Scenario: First start
- **WHEN** the user starts the face for the first time
- **THEN** all nine values are visible and no text touches another element

#### Scenario: No value
- **WHEN** the watch supplies no data for one of the values
- **THEN** that value shows `--` and the other values do not change

### Requirement: Next sun event
The face SHALL show the time of the next sunrise or sunset, with an icon that identifies the event.

#### Scenario: Day
- **WHEN** the time is between sunrise and sunset
- **THEN** the face shows the time of the sunset with the sunset icon

#### Scenario: Night
- **WHEN** the time is after sunset or before sunrise
- **THEN** the face shows the time of the sunrise with the sunrise icon

### Requirement: Sun arc
The upper arc SHALL show the part of the day between sunrise and sunset that is complete. A small sun SHALL show the current position. The sun SHALL be the round front of the bright part of the arc, with the same width as the arc. Its rays SHALL go around the front. The sun SHALL be fully visible at each time between sunrise and sunset.

#### Scenario: Middle of the day
- **WHEN** half of the time between sunrise and sunset is complete
- **THEN** the left half of the arc is bright, the right half is dark, and the sun is at the top

#### Scenario: Night or no data
- **WHEN** the time is not between sunrise and sunset, or the watch has no sun data
- **THEN** the full arc is dark and the sun is not visible

### Requirement: Colors of the day
Each part of the sun arc SHALL have the color of its time of day: coral at sunrise, gold in the morning, light yellow at noon, gold in the afternoon, and orange at sunset. The sun SHALL have the color of its position.

#### Scenario: Noon
- **WHEN** the time is in the middle between sunrise and sunset
- **THEN** the sun is light yellow, and the bright part of the arc changes from coral on the left to light yellow at the top

### Requirement: Step arc
The lower arc SHALL show the progress to the step goal of the watch, from left to right.

#### Scenario: Part of the goal
- **WHEN** the user has 7,500 steps and the goal is 10,000 steps
- **THEN** 75% of the arc is bright

#### Scenario: Goal reached
- **WHEN** the number of steps is equal to or more than the goal
- **THEN** the full arc is bright

#### Scenario: No goal
- **WHEN** the watch supplies no step goal
- **THEN** the full arc is dark and the face shows the number of steps

### Requirement: Arc shape
Both arcs SHALL touch the edge of the display and SHALL end exactly on the edge of the time section. Each arc end SHALL become darker toward the time section. The time section SHALL stay flat, without a gradient or a shadow.

#### Scenario: Arc ends
- **WHEN** the face is visible in high-power mode
- **THEN** no black gap is visible between an arc and the display edge, and each arc end becomes dark at the time section

### Requirement: Battery line
The face SHALL show the battery level of the watch as a line below the time. The face SHALL NOT show the battery level as a number.

#### Scenario: Normal level
- **WHEN** the battery level is 78%
- **THEN** 78% of the line is bright, in the color of the theme

### Requirement: Low battery warning
The battery line and the time section SHALL be orange at a level of 30% or less, and red at a level of 15% or less. During a warning, the icons in the time section SHALL be white.

#### Scenario: Orange warning
- **WHEN** the battery level is 30%
- **THEN** the battery line and the time section are orange

#### Scenario: Red warning
- **WHEN** the battery level is 15%
- **THEN** the battery line and the time section are red, and the heart icon is white

#### Scenario: End of the warning
- **WHEN** the user charges the watch to 31%
- **THEN** the battery line and the time section have the colors of the theme

### Requirement: Color themes
The face SHALL offer the themes graphite, lime, mint, and blue as accent colors in the native editor. The theme SHALL set the color of the time section, the step arc, the battery line, the icons, the weekday, and the seconds. The default theme is graphite.

#### Scenario: Change the theme
- **WHEN** the user selects blue in the editor
- **THEN** the time section is dark blue, and the step arc, battery line, icons, weekday, and seconds are light blue

#### Scenario: Two themes with lime
- **WHEN** the user opens the accent colors in the editor
- **THEN** the user can identify graphite and lime as two different selections

### Requirement: Heart icon
The heart icon SHALL be an empty red heart in each theme. All other icons SHALL use the color of the theme.

#### Scenario: Normal battery level
- **WHEN** the battery level is more than 30%
- **THEN** the heart icon is red and no other icon is red

### Requirement: Last run
The face SHALL show the distance of the most recent run in the distance unit of the watch, with one decimal.

#### Scenario: Run in the history
- **WHEN** the most recent run in the activity history has a distance of 8,240 meters and the watch uses metric units
- **THEN** the face shows `8.2`

#### Scenario: Newer activity of a different type
- **WHEN** the user completes a bicycle ride after the run
- **THEN** the face continues to show the distance of the run

#### Scenario: No run
- **WHEN** the activity history contains no run
- **THEN** the face shows `--`

### Requirement: Weather icon
The face SHALL show the current temperature with an icon for the current weather. The icon SHALL be one of eight groups: clear, partly cloudy, cloudy, rain, snow, storm, fog, or wind.

#### Scenario: Rain
- **WHEN** the current weather is heavy rain and the temperature is 8 °C
- **THEN** the face shows the rain icon and `8°`

#### Scenario: Unknown weather
- **WHEN** the watch supplies a temperature but the weather is unknown
- **THEN** the face shows the temperature with the cloudy icon
