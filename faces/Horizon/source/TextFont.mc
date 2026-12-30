import Toybox.Graphics;
import Toybox.Lang;

//! A font that places digits by the center of their height. The watch counts the font size as
//! the line height, and the digits of each font fill a different part of it.
class TextFont {

    var font as Graphics.FontType;
    private var _shift as Number;

    //! @param digitHeight The height of a digit in pixels
    function initialize(style as Style, digitHeight as Numeric, fallback as Graphics.FontDefinition) {
        var loaded = fallback as Graphics.FontType;
        // The parts are different, so the face must know which of the fonts it uses
        for (var i = 0; i < style.faces.size(); i++) {
            loaded = FaceKit.FaceFonts.load(style.faces[i], (digitHeight / style.digitParts[i]).toNumber(), fallback);
            if (loaded instanceof Graphics.VectorFont) {
                break;
            }
        }
        font = loaded;
        _shift = (digitHeight / 2).toNumber() - Graphics.getFontAscent(font);
    }

    function draw(dc as Dc, x as Number, centerY as Number, text as String, justification as Graphics.TextJustification) as Void {
        dc.drawText(x, centerY + _shift, font, text, justification);
    }
}
