# Spec Delta

## Purpose

Defines the watches that `Horizon` supports, and what the user sees on each display size and with each set of system fonts.

## ADDED Requirements

### Requirement: Supported watches
`Horizon` SHALL support the round AMOLED watches in the product list of its manifest. Each watch in the list SHALL have the native watch face editor. The list SHALL contain the 22 device IDs that the scenarios name.

#### Scenario: Display of 454 x 454 pixels, fēnix and MARQ
- **WHEN** the owner reads the product list
- **THEN** the list contains `fenix8pro47mm`, `fenix847mm`, `fenix947mm`, `fenix9pro47mm`, and `marq3`

#### Scenario: Display of 454 x 454 pixels, other families
- **WHEN** the owner reads the product list
- **THEN** the list contains `d2mach2`, `d2mach2pro`, `venu445mm`, `fr970`, `fr57047mm`, and `approachs7247mm`

#### Scenario: Display of 466 x 466 pixels
- **WHEN** the owner reads the product list
- **THEN** the list contains `fenix9pro51mm`

#### Scenario: Display of 416 x 416 pixels
- **WHEN** the owner reads the product list
- **THEN** the list contains `fenix843mm`, `fenix943mm`, `fenix9pro43mm`, `fenixe`, and `approachs7243mm`

#### Scenario: Display of 390 x 390 pixels
- **WHEN** the owner reads the product list
- **THEN** the list contains `fr57042mm`, `fr170`, `fr170m`, `venu441mm`, and `vivoactive6`

#### Scenario: Watch that is not in the list
- **WHEN** a user opens the store page for a watch that is not in the list
- **THEN** the store does not offer the face for that watch

### Requirement: Same design on each display size
The face SHALL show the same elements in the same relative positions on each supported watch. The size of each element SHALL follow the width of the display.

#### Scenario: Smaller display
- **WHEN** the face runs on a display of 390 x 390 pixels
- **THEN** both arcs touch the edge of the display, and all nine values and the time are visible

#### Scenario: Larger display
- **WHEN** the face runs on a display of 466 x 466 pixels
- **THEN** both arcs touch the edge of the display, and no part of the display edge stays empty next to the time section

#### Scenario: Widest values
- **WHEN** the face shows the widest time and the widest values in each font style
- **THEN** no text touches another element or the edge of the display

#### Scenario: Current watch
- **WHEN** the face runs on `fenix8pro47mm` after this change
- **THEN** each element has the same position and size as in version 1.0.0

### Requirement: Sharp icons on each display size
Each icon SHALL have the correct size for the display at build time. The face SHALL NOT change the size of an icon while it draws.

#### Scenario: Icon on a smaller display
- **WHEN** the face shows an icon on a display of 390 x 390 pixels
- **THEN** the icon is smaller than on a display of 454 x 454 pixels and has soft edges

### Requirement: Font styles that the watch can show
The editor SHALL offer only font styles that look different from each other on that watch. If a watch does not have the first font of a style, the face SHALL use a similar system font with the same digit height.

#### Scenario: Watch without the default font
- **WHEN** the user opens the editor on a Forerunner 970
- **THEN** the editor offers Roboto Condensed as the default, Roboto, and Pridi, and does not offer Bionic

#### Scenario: Watch with a default font that has no letters
- **WHEN** the user opens the editor on an Approach S72
- **THEN** the editor offers Roboto Condensed as the default, Roboto, and Pridi, and does not offer Bionic

#### Scenario: Watch with a different name for the font
- **WHEN** the user selects Pridi on an Approach S72
- **THEN** the face shows the time and the values in the Pridi font of that watch

#### Scenario: Position of the digits
- **WHEN** the face uses a replacement font
- **THEN** the digits have the same height and the same center line as with the first font of the style

#### Scenario: First start without the default font
- **WHEN** the user starts the face for the first time on a watch that does not offer Bionic and made no selection
- **THEN** the face shows the time and the values in Roboto Condensed Bold

### Requirement: Always-on display on each watch
The burn-in limits of the always-on display SHALL apply to each supported display size.

#### Scenario: Simulated day on each size
- **WHEN** the owner runs the 24-hour burn-in simulation for one watch of each display size
- **THEN** each simulation reports no burn-in violation and a luminance of less than 10%

#### Scenario: Lit pixels
- **WHEN** the face stays in low-power mode for two consecutive minutes on any supported watch
- **THEN** no pixel of the time or the date stays lit for both minutes

### Requirement: Data that a watch does not have
If a supported watch does not supply a data type, the face SHALL show `--` for that value and SHALL continue to operate.

#### Scenario: Watch without floors
- **WHEN** the user selects floors on a watch that does not count floors
- **THEN** the data field shows the floors icon with `--`, and the other values do not change
