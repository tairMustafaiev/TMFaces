import Toybox.Lang;
import Toybox.Math;

//! Changes the values of the design to the pixels of a display. Contains no system calls.
module Layout {

    //! The width of the display for which the design was made
    const DESIGN_WIDTH = 454;

    //! Get the pixels for a value of the design
    //! @param value A position or a size on a display of 454 x 454 pixels
    //! @param width The width of the display in pixels
    function scale(value as Numeric, width as Number) as Number {
        return Math.round(value.toFloat() * width / DESIGN_WIDTH).toNumber();
    }
}
