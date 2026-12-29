import Toybox.Graphics;
import Toybox.Lang;

//! A font that places digits by the center of their height. The watch counts the font size as
//! the line height, and the digits of each font fill a different part of it.
class TextFont {

    var font as Graphics.FontType;
    private var _shift as Number;

    //! @param digitHeight The height of a digit in pixels
    function initialize(style as Style, digitHeight as Numeric, fallback as Graphics.FontDefinition) {
        font = FaceKit.FaceFonts.load(style.face, (digitHeight / style.digitPart).toNumber(), fallback);
        _shift = (digitHeight / 2).toNumber() - Graphics.getFontAscent(font);
    }

    function draw(dc as Dc, x as Number, centerY as Number, text as String, justification as Graphics.TextJustification) as Void {
        dc.drawText(x, centerY + _shift, font, text, justification);
    }
}

//! A system font and the part of its line height that a digit fills
class Style {
    var face as String;
    var digitPart as Float;

    function initialize(face as String, digitPart as Float) {
        self.face = face;
        self.digitPart = digitPart;
    }
}
