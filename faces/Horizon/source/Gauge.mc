import Toybox.Lang;

//! Calculations for the arcs and the battery line. Contains no system calls.
module Gauge {

    //! Get the complete part of the day between sunrise and sunset, from 0.0 to 1.0
    //! @param now The time in seconds after midnight, as for sunrise and sunset
    //! @return null at night or without sun data
    function dayProgress(now as Number, sunrise as Number?, sunset as Number?) as Float? {
        if (sunrise == null || sunset == null || now < sunrise || now >= sunset) {
            return null;
        }
        return (now - sunrise).toFloat() / (sunset - sunrise);
    }

    //! Get the complete part of a goal, from 0.0 to 1.0
    function goalProgress(value as Number?, goal as Number?) as Float {
        if (value == null || goal == null || goal <= 0 || value <= 0) {
            return 0.0f;
        }
        return value >= goal ? 1.0f : value.toFloat() / goal;
    }

    //! Get the length of the bright part of the battery line
    function lineLength(level as Number, full as Number) as Number {
        if (level <= 0) {
            return 0;
        }
        return level >= 100 ? full : full * level / 100;
    }

    //! Get the brightness of an arc at a distance from the time section, from 0.0 to 1.0
    //! @param distance The distance from the edge of the time section
    //! @param length The length of the shadow
    function shadow(distance as Float, length as Number) as Float {
        var x = distance / length;
        if (x <= 0) {
            return 0.0f;
        }
        if (x >= 1) {
            return 1.0f;
        }
        // Slow at both ends, so that the shadow has no visible start
        return x * x * (3 - 2 * x);
    }
}
