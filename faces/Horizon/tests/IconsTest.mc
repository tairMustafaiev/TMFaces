import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.WatchUi;
import Toybox.Weather;

(:test)
function weatherConditionsHaveAnIcon(logger as Test.Logger) as Boolean {
    // One entry for each condition except CONDITION_UNKNOWN
    Test.assertEqual(Weather.CONDITION_UNKNOWN as Number, Icons.GROUPS.size());
    Test.assertEqual(Icons.RAIN, Icons.weather(Weather.CONDITION_HEAVY_RAIN));
    Test.assertEqual(Icons.CLEAR, Icons.weather(Weather.CONDITION_FAIR));
    Test.assertEqual(Icons.WIND, Icons.weather(Weather.CONDITION_WINDY));
    Test.assertEqual(Icons.STORM, Icons.weather(Weather.CONDITION_TROPICAL_STORM));
    Test.assertEqual(Icons.SNOW, Icons.weather(Weather.CONDITION_ICE_SNOW));
    Test.assertEqual(Icons.CLOUDY, Icons.weather(Weather.CONDITION_UNKNOWN));
    Test.assertEqual(Icons.CLOUDY, Icons.weather(null));
    for (var i = 0; i < Icons.GROUPS.size(); i++) {
        Test.assert((Icons.GROUPS[i] as Number) < Icons.WEATHER_ICONS.size());
    }
    return true;
}

(:test)
function dataTypesHaveAnIcon(logger as Test.Logger) as Boolean {
    var types = [
        Complications.COMPLICATION_TYPE_HEART_RATE, Complications.COMPLICATION_TYPE_BODY_BATTERY,
        Complications.COMPLICATION_TYPE_CALORIES, Complications.COMPLICATION_TYPE_INTENSITY_MINUTES,
        Complications.COMPLICATION_TYPE_FLOORS_CLIMBED, Complications.COMPLICATION_TYPE_STRESS,
        Complications.COMPLICATION_TYPE_RECOVERY_TIME, Complications.COMPLICATION_TYPE_RESPIRATION_RATE,
        Complications.COMPLICATION_TYPE_PULSE_OX, Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT
    ] as Array<Complications.Type>;
    for (var i = 0; i < types.size(); i++) {
        Test.assertMessage(Icons.forType(types[i]) != null, "type " + types[i]);
    }
    Test.assert(Icons.forType(Complications.COMPLICATION_TYPE_ALTITUDE) == null);
    Test.assert(Icons.forType(null) == null);
    return true;
}

(:test)
function iconsAcceptAColor(logger as Test.Logger) as Boolean {
    var ids = [
        Rez.Drawables.HeartRate, Rez.Drawables.BodyBattery, Rez.Drawables.Calories, Rez.Drawables.Intensity,
        Rez.Drawables.Floors, Rez.Drawables.Stress, Rez.Drawables.Recovery, Rez.Drawables.Respiration,
        Rez.Drawables.PulseOx, Rez.Drawables.Notifications, Rez.Drawables.Run, Rez.Drawables.Steps,
        Rez.Drawables.Sunrise, Rez.Drawables.Sunset
    ] as Array<ResourceId>;
    ids.addAll(Icons.WEATHER_ICONS);
    Test.assertEqual(22, ids.size());
    var buffer = Graphics.createBufferedBitmap({:width => 40, :height => 40}).get() as BufferedBitmap;
    for (var i = 0; i < ids.size(); i++) {
        // An icon with a palette throws an exception here
        buffer.getDc().drawBitmap2(0, 0, WatchUi.loadResource(ids[i]) as Graphics.BitmapType, {:tintColor => Theme.HEART});
    }
    return true;
}

(:test)
function iconSizesFollowTheDisplay(logger as Test.Logger) as Boolean {
    var width = System.getDeviceSettings().screenWidth;
    var icons = [Rez.Drawables.HeartRate, Rez.Drawables.Stress, Rez.Drawables.WeatherRain, Rez.Drawables.Sunset, Rez.Drawables.Steps]
        as Array<ResourceId>;
    var sizes = [30, 30, 32, 33, 36] as Array<Number>;
    for (var i = 0; i < icons.size(); i++) {
        var icon = WatchUi.loadResource(icons[i]) as Graphics.BitmapType;
        Test.assertEqualMessage(Layout.scale(sizes[i], width), icon.getWidth(), "icon " + i);
        Test.assertEqual(icon.getWidth(), icon.getHeight());
    }
    return true;
}
