import Toybox.ActivityMonitor;
import Toybox.Application.WatchFaceConfig;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

//! Draws the Horizon design. All positions are for a display of 454 x 454 pixels.
//! Fonts, icons, and settings change in onLayout(), onShow(), and applyEdit().
class HorizonView extends WatchUi.WatchFace {

    private const CENTER = 227;
    private const SECTION_TOP = 152;
    private const SECTION_BOTTOM = 302;
    private const RIGHT_EDGE = 420;
    //! The space for the hours and the minutes, without the gap between them
    private const TIME_WIDTH = 256;
    private const TIME_GAP = 12;
    private const HOUR_HEIGHT = 84;
    private const MINUTE_HEIGHT = 68;
    private const HOUR_CENTER = 223;

    private const LINE_X = 166;
    private const LINE_Y = 286;
    private const LINE_WIDTH = 254;

    private const ARC_RADIUS = 221;
    private const ARC_WIDTH = 14;
    //! The angle between the vertical and the point where an arc goes under the time section
    private const ARC_END = 70.2f;
    private const ARC_OVERLAP = 2.0f;
    private const SHADOW_LENGTH = 36;
    //! The angle of the sun at sunrise and sunset. The sun stays above the shadow and the time section.
    private const SUN_END = 60;
    //! The length of one color step on the sun arc, in degrees
    private const DAY_STEP = 3.0f;
    //! The width that contains the last part of an arc
    private const SHADOW_WIDTH = 50;

    private const LOW_POWER_COLOR = 0xAAAAAA;

    // The index is the style ID in watchface-config.xml.
    private var _styles as Array<Style> = [
        new Style("BionicBold", 0.502f),
        new Style("RobotoCondensedBold", 0.61f),
        new Style("RobotoMedium", 0.61f),
        new Style("PridiRegular", 0.426f)
    ] as Array<Style>;

    private var _editing as Boolean;
    private var _settings as FaceKit.FaceSettings.Settings;
    private var _data as FaceKit.FieldData.Store;
    private var _colors as Theme.Colors;

    private var _hourFont as TextFont?;
    private var _minuteFont as TextFont?;
    private var _secondFont as TextFont?;
    private var _dateFont as TextFont?;
    private var _lowTimeFont as TextFont?;
    private var _lowDateFont as TextFont?;
    private var _hourX as Number = 0;
    private var _minuteX as Number = 0;
    private var _minuteCenter as Number = 0;
    private var _dateX as Number = 0;

    //! The selectable values. The index is the data field ID minus 1.
    private var _fields as Array<ValueDrawable>;
    private var _run as ValueDrawable;
    private var _sun as ValueDrawable;
    private var _weather as ValueDrawable;
    private var _steps as ValueDrawable;
    private var _weatherIcons as Array<Graphics.BitmapType> = [] as Array<Graphics.BitmapType>;
    private var _sunriseIcon as Graphics.BitmapType?;
    private var _sunsetIcon as Graphics.BitmapType?;
    private var _hiddenField as Number = -1;

    private var _minuteOfDay as Number = -1;
    private var _slowMinute as Number = -1;
    private var _hour as String = "";
    private var _minute as String = "";
    private var _weekday as String = "";
    private var _day as String = "";
    private var _battery as Number = 100;
    private var _dayProgress as Float?;
    private var _stepProgress as Float = 0.0f;

    //! The parts that change slowly, as an image in memory
    private var _layer as Graphics.BufferedBitmapReference?;
    private var _layerValid as Boolean = false;
    private var _offset as [Number, Number] = [0, 0] as [Number, Number];

    function initialize(editing as Boolean, configId as WatchFaceConfig.Id?) {
        WatchFace.initialize();
        _editing = editing;
        _settings = FaceKit.FaceSettings.load(configId, defaults());
        _data = new FaceKit.FieldData.Store(_settings.fields);
        _colors = Theme.resolve(_settings.accentColor, _battery);
        _fields = [
            new ValueDrawable(30, 179, 118, false),
            new ValueDrawable(30, 223, 118, false),
            new ValueDrawable(142, 334, 156, true),
            new ValueDrawable(312, 334, 156, true)
        ] as Array<ValueDrawable>;
        _run = new ValueDrawable(30, 267, 118, false);
        _sun = new ValueDrawable(CENTER, 66, 200, true);
        _weather = new ValueDrawable(142, 121, 156, true);
        _steps = new ValueDrawable(CENTER, 388, 200, true);
    }

    function onLayout(dc as Dc) as Void {
        for (var i = 0; i < Icons.WEATHER_ICONS.size(); i++) {
            _weatherIcons.add(loadIcon(Icons.WEATHER_ICONS[i]));
        }
        _sunriseIcon = loadIcon(Rez.Drawables.Sunrise);
        _sunsetIcon = loadIcon(Rez.Drawables.Sunset);
        _run.icon = loadIcon(Rez.Drawables.Run);
        _steps.icon = loadIcon(Rez.Drawables.Steps);

        var thin = new Style("RobotoCondensedRegular", 0.61f);
        _lowTimeFont = new TextFont(thin, 100, Graphics.FONT_NUMBER_MILD);
        _lowDateFont = new TextFont(thin, 23, Graphics.FONT_XTINY);
        applySettings(dc);
    }

    // The units, the time format, and the activity history can change while the face is not visible.
    function onShow() as Void {
        _minuteOfDay = -1;
        _slowMinute = -1;
        _run.setText(HorizonData.lastRun());
        _data.setFields(_settings.fields, !_editing);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var mode = System.getDisplayMode();
        if (mode == System.DISPLAY_MODE_OFF) {
            return;
        }
        var clock = System.getClockTime();
        updateTime(clock);
        if (mode == System.DISPLAY_MODE_LOW_POWER) {
            drawLowPower(dc);
        } else {
            updateSlowValues(dc);
            drawHighPower(dc, clock.sec);
        }
    }

    //! Read the edited configuration again and show it.
    function applyEdit(configId as WatchFaceConfig.Id?, type as WatchUi.WatchFaceConfigType?) as Void {
        _settings = FaceKit.FaceSettings.load(configId, defaults());
        _data.setFields(_settings.fields, !_editing);
        _hourFont = null;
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
            Complications.COMPLICATION_TYPE_HEART_RATE,
            Complications.COMPLICATION_TYPE_BODY_BATTERY,
            Complications.COMPLICATION_TYPE_CALORIES,
            Complications.COMPLICATION_TYPE_INTENSITY_MINUTES
        ] as Array<Complications.Type>, Theme.GRAPHITE);
    }

    private function loadIcon(id as ResourceId) as Graphics.BitmapType {
        return WatchUi.loadResource(id) as Graphics.BitmapType;
    }

    //! Load the fonts and icons for the current settings
    private function applySettings(dc as Dc) as Void {
        var styleId = _settings.styleId;
        if (styleId < 0 || styleId >= _styles.size()) {
            styleId = 0;
        }
        var style = _styles[styleId];
        loadTimeFonts(dc, style);
        _secondFont = new TextFont(style, 18, Graphics.FONT_XTINY);
        var valueFont = new TextFont(style, 23, Graphics.FONT_TINY);
        var sunFont = new TextFont(style, 25, Graphics.FONT_SMALL);
        var stepsFont = new TextFont(style, 28, Graphics.FONT_SMALL);
        var unitFont = new TextFont(style, 14, Graphics.FONT_XTINY);
        _dateFont = valueFont;
        for (var i = 0; i < _fields.size(); i++) {
            _fields[i].setFonts(valueFont, unitFont);
        }
        _run.setFonts(valueFont, unitFont);
        _weather.setFonts(valueFont, unitFont);
        _sun.setFonts(sunFont, unitFont);
        _steps.setFonts(stepsFont, unitFont);
        _slowMinute = -1;
    }

    //! Load the hour and minute fonts, and make them smaller if the widest time does not fit
    private function loadTimeFonts(dc as Dc, style as Style) as Void {
        var scale = 1.0f;
        var hourFont = new TextFont(style, HOUR_HEIGHT, Graphics.FONT_NUMBER_HOT);
        var minuteFont = new TextFont(style, MINUTE_HEIGHT, Graphics.FONT_NUMBER_MEDIUM);
        var minuteWidth = widestPair(dc, minuteFont);
        var total = widestPair(dc, hourFont) + minuteWidth;
        if (total > TIME_WIDTH) {
            scale = TIME_WIDTH.toFloat() / total;
            hourFont = new TextFont(style, HOUR_HEIGHT * scale, Graphics.FONT_NUMBER_MEDIUM);
            minuteFont = new TextFont(style, MINUTE_HEIGHT * scale, Graphics.FONT_NUMBER_MILD);
            minuteWidth = widestPair(dc, minuteFont);
        }
        _hourFont = hourFont;
        _minuteFont = minuteFont;
        _minuteX = RIGHT_EDGE - minuteWidth;
        _hourX = _minuteX - TIME_GAP;
        // The hours and the minutes stand on the same line
        _minuteCenter = HOUR_CENTER + ((HOUR_HEIGHT - MINUTE_HEIGHT) * scale / 2).toNumber();
    }

    private function widestPair(dc as Dc, font as TextFont) as Number {
        var widest = 0;
        for (var digit = 0; digit <= 9; digit++) {
            var width = dc.getTextWidthInPixels("" + digit + digit, font.font);
            widest = width > widest ? width : widest;
        }
        return widest;
    }

    private function updateTime(clock as System.ClockTime) as Void {
        var minuteOfDay = clock.hour * 60 + clock.min;
        if (minuteOfDay == _minuteOfDay) {
            return;
        }
        _minuteOfDay = minuteOfDay;
        _offset = FaceKit.BurnIn.offset(minuteOfDay);
        _hour = System.getDeviceSettings().is24Hour
            ? clock.hour.format("%02d")
            : ((clock.hour + 11) % 12 + 1).format("%d");
        _minute = clock.min.format("%02d");

        var date = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        _weekday = (date.day_of_week as String).toUpper();
        _day = date.day.format("%d");
    }

    //! Read the values that change slowly, one time each minute
    private function updateSlowValues(dc as Dc) as Void {
        if (_hourFont == null) {
            applySettings(dc);
        }
        if (_slowMinute == _minuteOfDay) {
            return;
        }
        _slowMinute = _minuteOfDay;
        _layerValid = false;
        _battery = System.getSystemStats().battery.toNumber();
        _colors = Theme.resolve(_settings.accentColor, _battery);

        var now = _minuteOfDay * 60;
        var sunrise = FaceKit.FieldData.value(Complications.COMPLICATION_TYPE_SUNRISE) as Number?;
        var sunset = FaceKit.FieldData.value(Complications.COMPLICATION_TYPE_SUNSET) as Number?;
        var isSunrise = HorizonData.isSunriseNext(now, sunrise, sunset);
        _dayProgress = Gauge.dayProgress(now, sunrise, sunset);
        _sun.icon = isSunrise ? _sunriseIcon : _sunsetIcon;
        _sun.setText(FaceKit.FieldData.read(isSunrise
            ? Complications.COMPLICATION_TYPE_SUNRISE
            : Complications.COMPLICATION_TYPE_SUNSET));

        var condition = FaceKit.FieldData.value(Complications.COMPLICATION_TYPE_CURRENT_WEATHER);
        _weather.icon = _weatherIcons[Icons.weather(condition) as Number];
        _weather.setText(FaceKit.FieldData.read(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE));

        colorValue(_sun, false);
        colorValue(_weather, false);
        colorValue(_steps, false);
        colorValue(_run, true);
        var dateFont = _dateFont as TextFont;
        var weekdayWidth = dc.getTextWidthInPixels(_weekday + " ", dateFont.font);
        _dateX = 312 - (weekdayWidth + dc.getTextWidthInPixels(_day, dateFont.font)) / 2;
    }

    private function colorValue(value as ValueDrawable, inSection as Boolean) as Void {
        value.iconColor = inSection ? _colors.sectionIcon : _colors.accent;
        value.textColor = _settings.dataColor;
    }

    private function prepareField(index as Number) as Void {
        var field = _fields[index];
        var type = _settings.fields[index].getType();
        field.setType(type);
        field.setText(HorizonData.fieldText(type, _data.text(index), ActivityMonitor.getInfo().calories));
        colorValue(field, index < 2);
        if (type == Complications.COMPLICATION_TYPE_HEART_RATE) {
            field.iconColor = index < 2 ? _colors.heart : Theme.HEART;
        }
    }

    private function drawHighPower(dc as Dc, second as Number) as Void {
        var activity = ActivityMonitor.getInfo();
        var steps = activity.steps;
        var stepProgress = Gauge.goalProgress(steps, activity.stepGoal);
        // A change of 0.5% moves the end of the arc by less than three pixels
        if ((stepProgress - _stepProgress).abs() >= 0.005 || (stepProgress >= 1 && _stepProgress < 1)) {
            _stepProgress = stepProgress;
            _layerValid = false;
        }
        drawLayer(dc);

        dc.setColor(_colors.accent, Graphics.COLOR_TRANSPARENT);
        (_secondFont as TextFont).draw(dc, RIGHT_EDGE, 174, second.format("%02d"), Graphics.TEXT_JUSTIFY_RIGHT);
        _steps.setText(steps != null ? steps.toString() : FaceKit.FieldFormat.NO_VALUE);
        _steps.draw(dc);
        for (var i = 0; i < _fields.size(); i++) {
            if (i != _hiddenField) {
                prepareField(i);
                _fields[i].draw(dc);
            }
        }
    }

    //! Show the image of the slow parts. Draw the image again only after a change.
    private function drawLayer(dc as Dc) as Void {
        var layer = _layer != null ? _layer.get() as Graphics.BufferedBitmap? : null;
        if (layer == null) {
            // The first use, or the system removed the image from memory
            _layer = Graphics.createBufferedBitmap({:width => dc.getWidth(), :height => dc.getHeight()});
            _layerValid = false;
            layer = _layer.get() as Graphics.BufferedBitmap?;
            if (layer == null) {
                drawSlowParts(dc);
                return;
            }
        }
        if (!_layerValid) {
            drawSlowParts(layer.getDc());
            _layerValid = true;
        }
        dc.drawBitmap(0, 0, layer);
    }

    private function drawSlowParts(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        dc.setPenWidth(ARC_WIDTH);
        var end = ARC_END + ARC_OVERLAP;
        // The system draws full degrees only, so the sun uses a full degree too
        var sunAngle = _dayProgress != null ? Math.round(-SUN_END + 2 * SUN_END * _dayProgress).toFloat() : -end;
        drawDay(dc, sunAngle, end, 0.3f);
        drawDay(dc, -end, sunAngle, 1.0f);
        var stepAngle = _stepProgress <= 0 ? -end : (_stepProgress >= 1 ? end : -ARC_END + 2 * ARC_END * _stepProgress);
        drawArc(dc, false, stepAngle, _colors.accent, _colors.arcTrack);
        drawShadows(dc);
        if (_dayProgress != null) {
            drawSun(dc, sunAngle);
        }

        dc.setColor(_colors.section, _colors.section);
        dc.fillRectangle(0, SECTION_TOP, 2 * CENTER, SECTION_BOTTOM - SECTION_TOP);
        dc.setColor(_colors.divider, _colors.divider);
        dc.fillRectangle(CENTER - 1, 104, 2, 38);
        dc.fillRectangle(CENTER - 1, 312, 2, 40);
        drawBattery(dc);
        dc.setAntiAlias(false);

        drawTime(dc);
        _sun.draw(dc);
        _weather.draw(dc);
        _run.draw(dc);

        var dateFont = _dateFont as TextFont;
        dc.setColor(_colors.accent, Graphics.COLOR_TRANSPARENT);
        dateFont.draw(dc, _dateX, 121, _weekday, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(_settings.dataColor, Graphics.COLOR_TRANSPARENT);
        dateFont.draw(dc, _dateX + dc.getTextWidthInPixels(_weekday + " ", dateFont.font), 121, _day,
            Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawTime(dc as Dc) as Void {
        var hourFont = _hourFont as TextFont;
        // The outline: white copies around the digits, then the digits in the background color
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        for (var dx = -1; dx <= 1; dx++) {
            for (var dy = -1; dy <= 1; dy++) {
                if (dx != 0 || dy != 0) {
                    var distance = dx == 0 || dy == 0 ? 3 : 2;
                    hourFont.draw(dc, _hourX + dx * distance, HOUR_CENTER + dy * distance, _hour,
                        Graphics.TEXT_JUSTIFY_RIGHT);
                }
            }
        }
        dc.setColor(_colors.section, Graphics.COLOR_TRANSPARENT);
        hourFont.draw(dc, _hourX, HOUR_CENTER, _hour, Graphics.TEXT_JUSTIFY_RIGHT);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        (_minuteFont as TextFont).draw(dc, _minuteX, _minuteCenter, _minute, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawBattery(dc as Dc) as Void {
        dc.setColor(_colors.lineTrack, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(LINE_X, LINE_Y, LINE_WIDTH, 8, 4);
        var length = Gauge.lineLength(_battery, LINE_WIDTH);
        if (length > 0) {
            // A rounded shape cannot be shorter than its round ends
            dc.setColor(_colors.line, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(LINE_X, LINE_Y, length < 8 ? 8 : length, 8, 4);
        }
    }

    //! Draw the sun: a round front for the bright arc, with rays around it
    private function drawSun(dc as Dc, angle as Float) as Void {
        var radians = Math.toRadians(angle);
        var x = CENTER + ARC_RADIUS * Math.sin(radians);
        var y = CENTER - ARC_RADIUS * Math.cos(radians);
        dc.setColor(dayColor(angle), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, ARC_WIDTH / 2);
        dc.setPenWidth(3);
        for (var i = -2; i <= 2; i++) {
            var ray = Math.toRadians(angle + 150 + 30 * i);
            var dx = Math.sin(ray);
            var dy = -Math.cos(ray);
            dc.drawLine(x + 11 * dx, y + 11 * dy, x + 17 * dx, y + 17 * dy);
        }
    }

    //! Draw a part of the sun arc. Each short step has the color of its time of day.
    private function drawDay(dc as Dc, from as Float, to as Float, brightness as Float) as Void {
        for (var angle = from; angle < to; angle += DAY_STEP) {
            var color = Theme.mix(Graphics.COLOR_BLACK, dayColor(angle + DAY_STEP / 2), brightness);
            // Each step continues below the next one, so there are no gaps
            var stop = angle + DAY_STEP + 1;
            drawPart(dc, true, angle, stop < to ? stop : to, color);
        }
    }

    private function dayColor(angle as Float) as Number {
        return Theme.daylight((angle + SUN_END) / (2 * SUN_END));
    }

    //! Draw one arc from the left to the right. The time section covers both ends later.
    //! @param limit The angle at which the bright part ends
    private function drawArc(dc as Dc, top as Boolean, limit as Float, color as Number, track as Number) as Void {
        var end = ARC_END + ARC_OVERLAP;
        drawPart(dc, top, limit, end, track);
        drawPart(dc, top, -end, limit, color);
    }

    //! Draw a part of an arc. The angles start at the vertical, and the right side is positive.
    private function drawPart(dc as Dc, top as Boolean, from as Float, to as Float, color as Number) as Void {
        // The system draws full degrees only, and an arc with equal angles is a full circle
        var start = Math.round(from).toNumber();
        var stop = Math.round(to).toNumber();
        if (stop <= start) {
            return;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (top) {
            dc.drawArc(CENTER, CENTER, ARC_RADIUS, Graphics.ARC_CLOCKWISE, 90 - start, 90 - stop);
        } else {
            dc.drawArc(CENTER, CENTER, ARC_RADIUS, Graphics.ARC_COUNTER_CLOCKWISE, 270 + start, 270 + stop);
        }
    }

    //! Make the arcs darker toward the time section, with one transparent black line for each pixel row
    private function drawShadows(dc as Dc) as Void {
        var right = 2 * CENTER - SHADOW_WIDTH;
        for (var distance = 0; distance < SHADOW_LENGTH; distance++) {
            var alpha = (255 * (1 - Gauge.shadow(distance.toFloat(), SHADOW_LENGTH))).toNumber();
            dc.setFill(Graphics.createColor(alpha, 0, 0, 0));
            var above = SECTION_TOP - 1 - distance;
            var below = SECTION_BOTTOM + distance;
            dc.fillRectangle(0, above, SHADOW_WIDTH, 1);
            dc.fillRectangle(right, above, SHADOW_WIDTH, 1);
            dc.fillRectangle(0, below, SHADOW_WIDTH, 1);
            dc.fillRectangle(right, below, SHADOW_WIDTH, 1);
        }
    }

    private function drawLowPower(dc as Dc) as Void {
        var x = CENTER + _offset[0];
        dc.setColor(LOW_POWER_COLOR, Graphics.COLOR_TRANSPARENT);
        (_lowTimeFont as TextFont).draw(dc, x, 215 + _offset[1], _hour + ":" + _minute, Graphics.TEXT_JUSTIFY_CENTER);
        (_lowDateFont as TextFont).draw(dc, x, 300 + _offset[1], _weekday + " " + _day, Graphics.TEXT_JUSTIFY_CENTER);

        // Cover every second pixel row, and swap the rows each minute. The offset alone does
        // not protect the display, because the strokes are wider than the movement.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        maskRows(dc, 215, 50);
        maskRows(dc, 300, 14);
    }

    private function maskRows(dc as Dc, centerY as Number, halfHeight as Number) as Void {
        var top = centerY - halfHeight - FaceKit.BurnIn.MAX_OFFSET - 2;
        var bottom = centerY + halfHeight + FaceKit.BurnIn.MAX_OFFSET + 2;
        for (var y = top + (top + _minuteOfDay) % 2; y <= bottom; y += 2) {
            dc.fillRectangle(0, y, 2 * CENTER, 1);
        }
    }
}
