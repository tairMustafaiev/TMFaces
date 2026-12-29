import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! One data field: the value with a short label below it.
class FieldDrawable extends WatchUi.Drawable {

    // The view sets these values before each drawing.
    var value as String = "";
    var label as String = "";
    var valueColor as Number = Graphics.COLOR_WHITE;
    var labelColor as Number = Graphics.COLOR_WHITE;
    var valueFont as Graphics.FontType = Graphics.FONT_SMALL;
    var labelFont as Graphics.FontType = Graphics.FONT_XTINY;

    private var _centerX as Number;
    private var _labelY as Number;

    function initialize(x as Number, y as Number, w as Number, h as Number, labelOffset as Number) {
        Drawable.initialize({:locX => x, :locY => y, :width => w, :height => h});
        _centerX = x + w / 2;
        _labelY = y + labelOffset;
    }

    function box() as Graphics.BoundingBox {
        var box = new Graphics.BoundingBox();
        box.addRectangle(locX.toNumber(), locY.toNumber(), width.toNumber(), height.toNumber());
        return box;
    }

    function draw(dc as Dc) as Void {
        if (!isVisible) {
            return;
        }
        dc.setColor(valueColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_centerX, locY, valueFont, value, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(labelColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_centerX, _labelY, labelFont, label, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
