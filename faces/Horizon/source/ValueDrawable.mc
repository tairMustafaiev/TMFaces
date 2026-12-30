import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! One value: an icon, a text, and an optional unit
class ValueDrawable extends WatchUi.Drawable {

    private const ICON_GAP = 7;
    private const UNIT_GAP = 3;

    // The view sets these values before each drawing.
    var icon as Graphics.BitmapType?;
    var iconColor as Number = Graphics.COLOR_WHITE;
    var textColor as Number = Graphics.COLOR_WHITE;

    private var _width as Number;
    private var _halfHeight as Number;
    private var _centered as Boolean;
    private var _text as String = "";
    private var _unit as String = "";
    private var _type as Complications.Type?;
    private var _font as TextFont?;
    private var _unitFont as TextFont?;
    private var _textWidth as Number = -1;

    //! The position and the width are values of the design.
    //! @param x The center of the value, or its left edge
    //! @param displayWidth The width of the display in pixels
    function initialize(x as Number, centerY as Number, w as Number, centered as Boolean, displayWidth as Number) {
        var halfHeight = Layout.scale(21, displayWidth);
        Drawable.initialize({
            :locX => Layout.scale(centered ? x - w / 2 : x, displayWidth),
            :locY => Layout.scale(centerY, displayWidth) - halfHeight,
            :width => Layout.scale(w, displayWidth),
            :height => 2 * halfHeight
        });
        _width = displayWidth;
        _halfHeight = halfHeight;
        _centered = centered;
    }

    function setFonts(font as TextFont, unitFont as TextFont) as Void {
        _font = font;
        _unitFont = unitFont;
        _textWidth = -1;
    }

    //! Show a different data type. The icon and the unit always change together, because the
    //! editor can draw this object before the next update of the face.
    function setType(type as Complications.Type?) as Void {
        if (type == _type) {
            return;
        }
        _type = type;
        _unit = Icons.unit(type);
        var id = Icons.forType(type);
        icon = id != null ? WatchUi.loadResource(id) as Graphics.BitmapType : null;
    }

    function setText(text as String) as Void {
        // The unit has its own small font
        var end = text.length() - _unit.length();
        if (_unit.length() > 0 && end > 0 && _unit.equals(text.substring(end, text.length()))) {
            text = text.substring(0, end) as String;
        }
        if (!text.equals(_text)) {
            _text = text;
            _textWidth = -1;
        }
    }

    //! Get the unit to show, or an empty text if there is no value
    function unit() as String {
        return _text.equals(FaceKit.FieldFormat.NO_VALUE) ? "" : _unit;
    }

    function text() as String {
        return _text;
    }

    function box() as Graphics.BoundingBox {
        var box = new Graphics.BoundingBox();
        box.addRectangle(locX.toNumber(), locY.toNumber(), width.toNumber(), height.toNumber());
        return box;
    }

    function draw(dc as Dc) as Void {
        var font = _font;
        var unitFont = _unitFont;
        if (!isVisible || font == null || unitFont == null) {
            return;
        }
        if (_textWidth < 0) {
            _textWidth = dc.getTextWidthInPixels(_text, font.font);
        }
        var unit = unit();
        var hasUnit = unit.length() > 0;
        var iconSize = icon != null ? icon.getWidth() : 0;
        var x = locX.toNumber();
        var centerY = locY.toNumber() + _halfHeight;
        var iconGap = Layout.scale(ICON_GAP, _width);
        if (_centered) {
            var total = iconSize + iconGap + _textWidth;
            if (hasUnit) {
                total += UNIT_GAP + dc.getTextWidthInPixels(unit, unitFont.font);
            }
            x += (width.toNumber() - total) / 2;
        }
        if (icon != null) {
            dc.drawBitmap2(x, centerY - iconSize / 2, icon, {:tintColor => iconColor});
        }
        x += iconSize + iconGap;
        dc.setColor(textColor, Graphics.COLOR_TRANSPARENT);
        font.draw(dc, x, centerY, _text, Graphics.TEXT_JUSTIFY_LEFT);
        if (hasUnit) {
            dc.setColor(Theme.UNIT, Graphics.COLOR_TRANSPARENT);
            // The unit stands on the same line as the digits
            unitFont.draw(dc, x + _textWidth + UNIT_GAP, centerY + Layout.scale(4, _width), unit, Graphics.TEXT_JUSTIFY_LEFT);
        }
    }
}
