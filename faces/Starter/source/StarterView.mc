import Toybox.Application.WatchFaceConfig;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Draws the time and two data fields. onUpdate() only draws prepared values:
//! fonts, positions, and settings change in onLayout(), onShow(), and applyEdit().
class StarterView extends WatchUi.WatchFace {

    // Font of each style. The index is the style ID in watchface-config.xml.
    private const STYLE_FONTS = ["BionicMedium", "RobotoCondensedBold", "PridiRegular"] as Array<String>;
    private const LOW_POWER_FONT = "RobotoCondensedRegular";
    private const LOW_POWER_COLOR = 0xAAAAAA;

    private var _editing as Boolean;
    private var _settings as FaceKit.FaceSettings.Settings;
    private var _data as FaceKit.FieldData.Store;

    private var _timeFont as Graphics.FontType = Graphics.FONT_NUMBER_HOT;
    private var _lowPowerFont as Graphics.FontType = Graphics.FONT_NUMBER_MILD;
    private var _lowPowerHeight as Number = 0;
    private var _fields as Array<FieldDrawable> = [] as Array<FieldDrawable>;
    private var _hiddenField as Number = -1;

    private var _centerX as Number = 0;
    private var _timeY as Number = 0;
    private var _lineY as Number = 0;

    private var _minute as Number = -1;
    private var _time as String = "";
    private var _offset as [Number, Number] = [0, 0] as [Number, Number];

    function initialize(editing as Boolean, configId as WatchFaceConfig.Id?) {
        WatchFace.initialize();
        _editing = editing;
        _settings = FaceKit.FaceSettings.load(configId, defaults());
        _data = new FaceKit.FieldData.Store(_settings.fields);
    }

    function onLayout(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        _centerX = w / 2;
        _timeY = h * 39 / 100;
        _lineY = h * 57 / 100;

        var fieldWidth = w * 40 / 100;
        var fieldHeight = h * 20 / 100;
        var fieldY = h * 60 / 100;
        var labelOffset = h * 12 / 100;
        _fields = [
            new FieldDrawable(_centerX - fieldWidth - 4, fieldY, fieldWidth, fieldHeight, labelOffset),
            new FieldDrawable(_centerX + 4, fieldY, fieldWidth, fieldHeight, labelOffset)
        ] as Array<FieldDrawable>;

        _lowPowerFont = FaceKit.FaceFonts.load(LOW_POWER_FONT, h * 24 / 100, Graphics.FONT_NUMBER_MILD);
        _lowPowerHeight = dc.getFontHeight(_lowPowerFont);
        applyStyle();
    }

    // The system units and the 12-hour or 24-hour format can change while the face is not visible.
    function onShow() as Void {
        _minute = -1;
        _data.setFields(_settings.fields, !_editing);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var mode = System.getDisplayMode();
        if (mode == System.DISPLAY_MODE_OFF) {
            return;
        }
        updateTime();
        if (mode == System.DISPLAY_MODE_LOW_POWER) {
            drawLowPower(dc);
        } else {
            drawHighPower(dc);
        }
    }

    //! Read the edited configuration again and show it.
    function applyEdit(configId as WatchFaceConfig.Id?, type as WatchUi.WatchFaceConfigType?) as Void {
        _settings = FaceKit.FaceSettings.load(configId, defaults());
        _data.setFields(_settings.fields, !_editing);
        applyStyle();
        if (type != WatchUi.WATCH_FACE_CONFIG_TYPE_COMPLICATION) {
            _hiddenField = -1;
        }
        WatchUi.requestUpdate();
    }

    //! Give the drawable of a field to the editor. The editor animates it, so the face hides its own copy.
    function selectField(fieldId as Number?) as WatchUi.ComplicationDrawableRef? {
        if (fieldId == null || fieldId < 1 || fieldId > _fields.size()) {
            return null;
        }
        _hiddenField = fieldId - 1;
        var field = _fields[_hiddenField];
        prepareField(_hiddenField);
        WatchUi.requestUpdate();
        return new WatchUi.ComplicationDrawableRef({:drawable => field, :boundingBox => field.box()});
    }

    //! Get the ID of the field at a point, or null.
    function fieldAt(x as Number, y as Number) as Number? {
        for (var i = 0; i < _fields.size(); i++) {
            if (_fields[i].box().includesPoint(x, y)) {
                return i + 1;
            }
        }
        return null;
    }

    private function defaults() as FaceKit.FaceSettings.Settings {
        return new FaceKit.FaceSettings.Settings([
            Complications.COMPLICATION_TYPE_STEPS,
            Complications.COMPLICATION_TYPE_HEART_RATE
        ] as Array<Complications.Type>, Graphics.COLOR_ORANGE);
    }

    private function applyStyle() as Void {
        var styleId = _settings.styleId;
        if (styleId < 0 || styleId >= STYLE_FONTS.size()) {
            styleId = 0;
        }
        var face = STYLE_FONTS[styleId];
        var h = System.getDeviceSettings().screenHeight;
        _timeFont = FaceKit.FaceFonts.load(face, h * 34 / 100, Graphics.FONT_NUMBER_HOT);
        var valueFont = FaceKit.FaceFonts.load(face, h * 11 / 100, Graphics.FONT_SMALL);
        var labelFont = FaceKit.FaceFonts.load(face, h * 6 / 100, Graphics.FONT_XTINY);
        for (var i = 0; i < _fields.size(); i++) {
            _fields[i].valueFont = valueFont;
            _fields[i].labelFont = labelFont;
        }
    }

    private function updateTime() as Void {
        var clock = System.getClockTime();
        var minute = clock.hour * 60 + clock.min;
        if (minute == _minute) {
            return;
        }
        _minute = minute;
        _offset = FaceKit.BurnIn.offset(minute);

        var hour = clock.hour;
        var format = "%02d";
        if (!System.getDeviceSettings().is24Hour) {
            hour = (hour + 11) % 12 + 1;
            format = "%d";
        }
        _time = hour.format(format) + ":" + clock.min.format("%02d");
    }

    private function prepareField(index as Number) as Void {
        var field = _fields[index];
        field.value = _data.text(index);
        field.label = _data.label(index);
        field.valueColor = _settings.dataColor;
        field.labelColor = _settings.accentColor;
    }

    private function drawHighPower(dc as Dc) as Void {
        dc.setColor(_settings.accentColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(6);
        dc.setAntiAlias(true);
        dc.drawArc(_centerX, _centerX, _centerX - 8, Graphics.ARC_CLOCKWISE, 120, 60);
        dc.setAntiAlias(false);
        dc.fillRectangle(_centerX - 40, _lineY, 80, 3);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_centerX, _timeY, _timeFont, _time,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        for (var i = 0; i < _fields.size(); i++) {
            if (i != _hiddenField) {
                prepareField(i);
                _fields[i].draw(dc);
            }
        }
    }

    private function drawLowPower(dc as Dc) as Void {
        dc.setColor(LOW_POWER_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_centerX + _offset[0], _centerX + _offset[1], _lowPowerFont, _time,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Cover every second pixel row, and swap the rows each minute. The offset alone does
        // not protect the display, because the strokes are wider than the movement.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        var top = _centerX - _lowPowerHeight / 2 - FaceKit.BurnIn.MAX_OFFSET;
        var bottom = _centerX + _lowPowerHeight / 2 + FaceKit.BurnIn.MAX_OFFSET;
        for (var y = top + (top + _minute) % 2; y <= bottom; y += 2) {
            dc.fillRectangle(0, y, 2 * _centerX, 1);
        }
    }
}
