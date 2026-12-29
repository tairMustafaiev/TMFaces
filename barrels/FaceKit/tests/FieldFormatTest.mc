import Toybox.Complications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.Weather;

module FaceKit {

    //! One table, because a shared helper function would stay in the release build of a face
    (:test)
    function fieldFormatTable(logger as Test.Logger) as Boolean {
        var m = System.UNIT_METRIC;
        var s = System.UNIT_STATUTE;
        var metric = new FieldFormat.Units(m, m, m, m, m, m);
        var statute = new FieldFormat.Units(s, s, s, s, s, s);
        // Value, unit, metric text, statute text
        var cases = [
            [1609, Complications.UNIT_DISTANCE, "1.6", "1.0"],
            [12345.0, Complications.UNIT_DISTANCE, "12.3", "7.7"],
            [100, Complications.UNIT_ELEVATION, "100", "328"],
            [-50.6, Complications.UNIT_ELEVATION, "-51", "-166"],
            [1.8, Complications.UNIT_HEIGHT, "2", "6"],
            [3.0, Complications.UNIT_SPEED, "10.8", "6.7"],
            [21.4, Complications.UNIT_TEMPERATURE, "21°", "71°"],
            [-5.6, Complications.UNIT_TEMPERATURE, "-6°", "22°"],
            [-40, Complications.UNIT_TEMPERATURE, "-40°", "-40°"],
            [-0.4, Complications.UNIT_TEMPERATURE, "0°", "31°"],
            [70500, Complications.UNIT_WEIGHT, "70.5", "155.4"],
            // Text
            ["28 Mar", null, "28 Mar", "28 Mar"],
            ["H 12 / L 3", Complications.UNIT_TEMPERATURE, "H 12 / ", "H 12 / "],
            // Unknown unit
            [8042, null, "8042", "8042"],
            [72, "bpm", "72", "72"],
            [5, Complications.UNIT_INVALID, "5", "5"],
            [3.14159, null, "3.1", "3.1"],
            [-0.04, null, "0.0", "0.0"],
            // Long number
            [101325.0, null, "101325", "101325"],
            [123456789, null, "--", "--"],
            // No value
            [null, null, "--", "--"],
            [null, Complications.UNIT_DISTANCE, "--", "--"]
        ] as Array<[Complications.Value or Null, Complications.Unit or String or Null, String, String]>;

        for (var i = 0; i < cases.size(); i++) {
            var c = cases[i];
            Test.assertEqualMessage(c[2], FieldFormat.format(c[0], c[1], metric), "metric case " + i);
            Test.assertEqualMessage(c[3], FieldFormat.format(c[0], c[1], statute), "statute case " + i);
        }
        return true;
    }

    (:test)
    function fieldTypeTable(logger as Test.Logger) as Boolean {
        var m = System.UNIT_METRIC;
        var units = new FieldFormat.Units(m, m, m, m, m, m);
        // Type, value, 24-hour text, 12-hour text
        var cases = [
            [Complications.COMPLICATION_TYPE_SUNRISE, 21900, "06:05", "6:05"],
            [Complications.COMPLICATION_TYPE_SUNSET, 63000, "17:30", "5:30"],
            [Complications.COMPLICATION_TYPE_SUNSET, 0, "00:00", "12:00"],
            [Complications.COMPLICATION_TYPE_SUNSET, 43200, "12:00", "12:00"],
            [Complications.COMPLICATION_TYPE_SUNRISE, null, "--", "--"],
            [Complications.COMPLICATION_TYPE_RACE_PREDICTOR_5K, 1471, "24:31", "24:31"],
            [Complications.COMPLICATION_TYPE_RACE_PREDICTOR_10K, 3599, "59:59", "59:59"],
            [Complications.COMPLICATION_TYPE_RACE_PREDICTOR_HALF_MARATHON, 6727, "1:52:07", "1:52:07"],
            [Complications.COMPLICATION_TYPE_RACE_PREDICTOR_MARATHON, 14405, "4:00:05", "4:00:05"],
            [Complications.COMPLICATION_TYPE_RECOVERY_TIME, 0, "0h", "0h"],
            [Complications.COMPLICATION_TYPE_RECOVERY_TIME, 290, "5h", "5h"],
            [Complications.COMPLICATION_TYPE_RECOVERY_TIME, 300, "5h", "5h"],
            [Complications.COMPLICATION_TYPE_CURRENT_WEATHER, Weather.CONDITION_CLEAR, "Clear", "Clear"],
            [Complications.COMPLICATION_TYPE_CURRENT_WEATHER, Weather.CONDITION_HEAVY_RAIN, "Rain", "Rain"],
            [Complications.COMPLICATION_TYPE_FORECAST_WEATHER_1DAY, Weather.CONDITION_TORNADO, "Tornado", "Tornado"],
            [Complications.COMPLICATION_TYPE_FORECAST_WEATHER_2DAY, Weather.CONDITION_FAIR, "Fair", "Fair"],
            [Complications.COMPLICATION_TYPE_FORECAST_WEATHER_3DAY, Weather.CONDITION_THIN_CLOUDS, "Cloudy", "Cloudy"],
            [Complications.COMPLICATION_TYPE_CURRENT_WEATHER, Weather.CONDITION_UNKNOWN, "--", "--"],
            [Complications.COMPLICATION_TYPE_CURRENT_WEATHER, 99, "--", "--"],
            [Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE, "H 12 / L 3", "12/3", "12/3"],
            [Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE, "H -5° / L -12°", "-5/-12", "-5/-12"],
            [Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE, "H 104/L 100", "104/100", "104/100"],
            [Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE, "H -- / L 3", "--", "--"],
            [Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE, null, "--", "--"],
            // Other types keep the general format
            [Complications.COMPLICATION_TYPE_STEPS, 8042, "8042", "8042"],
            [null, 8042, "8042", "8042"]
        ] as Array<[Complications.Type or Null, Complications.Value or Null, String, String]>;

        for (var i = 0; i < cases.size(); i++) {
            var c = cases[i];
            Test.assertEqualMessage(c[2], FieldFormat.formatType(c[0], c[1], null, units, true), "24-hour case " + i);
            Test.assertEqualMessage(c[3], FieldFormat.formatType(c[0], c[1], null, units, false), "12-hour case " + i);
        }
        for (var i = 0; i < Weather.CONDITION_UNKNOWN; i++) {
            var word = FieldFormat.formatType(Complications.COMPLICATION_TYPE_CURRENT_WEATHER, i, null, units, true);
            Test.assertMessage(word.length() <= FieldFormat.MAX_LENGTH && !word.equals("--"), "condition " + i);
        }
        return true;
    }
}
