import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Colors of the four themes and of the low battery warning
module Theme {

    const GRAPHITE = 0xCEF252;
    const LIME = 0xC6F04A;
    const MINT = 0x6FE0B0;
    const BLUE = 0x7FD0FF;


    // The colors of the sun arc, and the part of the day at which each color is complete
    const DAY_COLORS = [0xFF7E55, 0xFFC64D, 0xFFEC8A, 0xFFC64D, 0xFF6838] as Array<Number>;
    const DAY_TIMES = [0.0f, 0.22f, 0.5f, 0.78f, 1.0f] as Array<Float>;
    const HEART = 0xFF4A5C;
    const UNIT = 0xB8C0C4;

    const LOW_LEVEL = 30;
    const CRITICAL_LEVEL = 15;

    class Colors {
        var accent as Number;
        //! The dark part of the step arc
        var arcTrack as Number;
        //! The battery line and its dark part
        var line as Number;
        var lineTrack as Number;
        //! The background of the time section, and the icons in it
        var section as Number;
        var sectionIcon as Number;
        var heart as Number = HEART;
        //! The thin lines between the values
        var divider as Number;

        function initialize(accent as Number, arcTrack as Number, lineTrack as Number, section as Number) {
            self.accent = accent;
            self.arcTrack = arcTrack;
            self.line = accent;
            self.lineTrack = lineTrack;
            self.section = section;
            self.sectionIcon = accent;
            self.divider = lineTrack;
        }
    }

    //! Get all colors for a theme and a battery level
    //! @param accent The accent color that identifies the theme. An unknown color gives graphite.
    //! @param battery The battery level in full percent
    function resolve(accent as Number, battery as Number) as Colors {
        var colors;
        switch (accent) {
            case LIME:
                colors = new Colors(LIME, 0x37431A, 0x56682A, 0x20280F);
                break;
            case MINT:
                colors = new Colors(MINT, 0x1D4033, 0x2F6B55, 0x12332A);
                break;
            case BLUE:
                colors = new Colors(BLUE, 0x1D3A4D, 0x2F5C78, 0x12283D);
                break;
            default:
                colors = new Colors(GRAPHITE, 0x37431A, 0x4A5054, 0x24282B);
                break;
        }
        if (battery <= LOW_LEVEL) {
            var critical = battery <= CRITICAL_LEVEL;
            colors.line = critical ? 0xFF3030 : 0xFF7A1A;
            colors.lineTrack = critical ? 0x8A2C2C : 0x7A4A1C;
            colors.section = critical ? 0x5A1010 : 0x4D2705;
            // The red heart is almost invisible on the red section
            colors.sectionIcon = Graphics.COLOR_WHITE;
            colors.heart = Graphics.COLOR_WHITE;
        }
        return colors;
    }

    //! Get the color of the sun for a part of the day, from 0.0 at sunrise to 1.0 at sunset
    function daylight(progress as Float) as Number {
        for (var i = 1; i < DAY_TIMES.size(); i++) {
            if (progress < DAY_TIMES[i]) {
                var part = (progress - DAY_TIMES[i - 1]) / (DAY_TIMES[i] - DAY_TIMES[i - 1]);
                return mix(DAY_COLORS[i - 1], DAY_COLORS[i], part < 0 ? 0.0f : part);
            }
        }
        return DAY_COLORS[DAY_COLORS.size() - 1];
    }

    //! Mix two colors
    //! @param part 0.0 gives the first color, 1.0 gives the second color
    function mix(first as Number, second as Number, part as Float) as Number {
        var color = 0;
        for (var shift = 16; shift >= 0; shift -= 8) {
            var from = (first >> shift) & 0xFF;
            var to = (second >> shift) & 0xFF;
            color |= Math.round(from + (to - from) * part).toNumber() << shift;
        }
        return color;
    }
}
