import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

(:test)
function offeredStylesHaveASystemFont(logger as Test.Logger) as Boolean {
    for (var id = Styles.DEFAULT_ID; id < Styles.COUNT; id++) {
        var font = new TextFont(Styles.get(id), 23, Graphics.FONT_TINY).font;
        Test.assertMessage(font instanceof Graphics.VectorFont, "style " + id);
    }
    Test.assert(new TextFont(Styles.lowPower(), 23, Graphics.FONT_TINY).font instanceof Graphics.VectorFont);
    return true;
}

(:test)
function unknownStyleGivesTheDefault(logger as Test.Logger) as Boolean {
    var face = Styles.get(Styles.DEFAULT_ID).faces[0];
    Test.assertEqual(face, Styles.get(0).faces[0]);
    Test.assertEqual(face, Styles.get(-1).faces[0]);
    Test.assertEqual(face, Styles.get(Styles.COUNT).faces[0]);
    return true;
}

(:test)
function defaultStyleHasLetters(logger as Test.Logger) as Boolean {
    // Some watches have Bionic Bold with digits only. They must start with a different style.
    var style = Styles.get(Styles.DEFAULT_ID);
    var font = new TextFont(style, 23, Graphics.FONT_TINY).font;
    var dc = (Graphics.createBufferedBitmap({:width => 10, :height => 10}).get() as Graphics.BufferedBitmap).getDc();
    Test.assert(dc.getTextWidthInPixels("W", font) > dc.getTextWidthInPixels("I", font));
    return true;
}
