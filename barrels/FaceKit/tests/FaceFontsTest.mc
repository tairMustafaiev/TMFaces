import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

module FaceKit {

    (:test)
    function unknownFontGivesFallback(logger as Test.Logger) as Boolean {
        var font = FaceFonts.load("NoSuchFont", 40, Graphics.FONT_MEDIUM);
        Test.assertEqual(Graphics.FONT_MEDIUM, font);
        Test.assert(Graphics.getFontHeight(font) > 0);
        return true;
    }

    (:test)
    function knownFontGivesVectorFont(logger as Test.Logger) as Boolean {
        var font = FaceFonts.load("RobotoCondensedRegular", 40, Graphics.FONT_MEDIUM);
        Test.assert(font instanceof Graphics.VectorFont);
        return true;
    }
}
