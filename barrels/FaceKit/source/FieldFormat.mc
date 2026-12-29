import Toybox.Complications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

module FaceKit {

    //! Conversion of a data field value to a short text. Contains no system calls.
    (:FieldFormat)
    module FieldFormat {

        //! The text for a value that is not available
        const NO_VALUE = "--";
        //! The largest number of characters in a result
        const MAX_LENGTH = 7;

        //! The units that the user selected on the watch
        class Units {
            var distance as System.UnitsSystem;
            var elevation as System.UnitsSystem;
            var height as System.UnitsSystem;
            var speed as System.UnitsSystem;
            var temperature as System.UnitsSystem;
            var weight as System.UnitsSystem;

            function initialize(
                distance as System.UnitsSystem,
                elevation as System.UnitsSystem,
                height as System.UnitsSystem,
                speed as System.UnitsSystem,
                temperature as System.UnitsSystem,
                weight as System.UnitsSystem
            ) {
                self.distance = distance;
                self.elevation = elevation;
                self.height = height;
                self.speed = speed;
                self.temperature = temperature;
                self.weight = weight;
            }
        }

        //! Convert a value to text
        //! @param value The value in the metric unit that the system supplies
        //! @param unit The unit of the value. A value with an unknown unit is not converted.
        //! @param units The units to show
        function format(
            value as Complications.Value or Null,
            unit as Complications.Unit or String or Null,
            units as Units
        ) as String {
            if (value == null) {
                return NO_VALUE;
            }
            if (value instanceof String) {
                return value.length() > MAX_LENGTH ? value.substring(0, MAX_LENGTH) as String : value;
            }

            var text;
            if (unit == Complications.UNIT_DISTANCE) {
                text = oneDecimal(value / (isStatute(units.distance) ? 1609.344d : 1000.0d));
            } else if (unit == Complications.UNIT_ELEVATION) {
                text = integer(value * (isStatute(units.elevation) ? 3.28084d : 1.0d));
            } else if (unit == Complications.UNIT_HEIGHT) {
                text = integer(value * (isStatute(units.height) ? 3.28084d : 1.0d));
            } else if (unit == Complications.UNIT_SPEED) {
                text = oneDecimal(value * (isStatute(units.speed) ? 2.236936d : 3.6d));
            } else if (unit == Complications.UNIT_TEMPERATURE) {
                text = integer(isStatute(units.temperature) ? value * 1.8d + 32 : value) + "°";
            } else if (unit == Complications.UNIT_WEIGHT) {
                text = oneDecimal(value / (isStatute(units.weight) ? 453.59237d : 1000.0d));
            } else if (value instanceof Float || value instanceof Double) {
                text = oneDecimal(value);
                if (text.length() > MAX_LENGTH) {
                    text = integer(value);
                }
            } else {
                text = value.toString();
            }
            // A number without its last digits is a wrong number
            return text.length() > MAX_LENGTH ? NO_VALUE : text;
        }

        // A word for each Weather.CONDITION_* value, in the order of the values from 0 to 52.
        // The last condition, 53, is CONDITION_UNKNOWN.
        const WEATHER = [
            "Clear", "Partly", "Cloudy", "Rain", "Snow", "Windy", "Storm", "Mix", "Fog", "Haze",
            "Hail", "Showers", "Storm", "Precip", "Rain", "Rain", "Snow", "Snow", "Mix", "Mix",
            "Cloudy", "Mix", "Partly", "Clear", "Showers", "Showers", "Showers", "Showers", "Storm", "Mist",
            "Dust", "Drizzle", "Tornado", "Smoke", "Ice", "Sand", "Squall", "Sand", "Ash", "Haze",
            "Fair", "Storm", "Storm", "Snow", "Mix", "Rain", "Snow", "Mix", "Snow", "Ice",
            "Sleet", "Ice", "Cloudy"
        ] as Array<String>;

        //! Convert a value to text with the format of its data type
        //! @param type The data type, or null for data from a Connect IQ app
        //! @param is24Hour true to show a time of day in the 24-hour format
        function formatType(
            type as Complications.Type or Null,
            value as Complications.Value or Null,
            unit as Complications.Unit or String or Null,
            units as Units,
            is24Hour as Boolean
        ) as String {
            if (type != null && value instanceof Number) {
                switch (type) {
                    case Complications.COMPLICATION_TYPE_SUNRISE:
                    case Complications.COMPLICATION_TYPE_SUNSET:
                        return timeOfDay(value, is24Hour);
                    case Complications.COMPLICATION_TYPE_RACE_PREDICTOR_5K:
                    case Complications.COMPLICATION_TYPE_RACE_PREDICTOR_10K:
                    case Complications.COMPLICATION_TYPE_RACE_PREDICTOR_HALF_MARATHON:
                    case Complications.COMPLICATION_TYPE_RACE_PREDICTOR_MARATHON:
                        return duration(value);
                    case Complications.COMPLICATION_TYPE_RECOVERY_TIME:
                        return ((value + 59) / 60) + "h";
                    case Complications.COMPLICATION_TYPE_CURRENT_WEATHER:
                    case Complications.COMPLICATION_TYPE_FORECAST_WEATHER_1DAY:
                    case Complications.COMPLICATION_TYPE_FORECAST_WEATHER_2DAY:
                    case Complications.COMPLICATION_TYPE_FORECAST_WEATHER_3DAY:
                        return value >= 0 && value < WEATHER.size() ? WEATHER[value] : NO_VALUE;
                }
            }
            if (type == Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE && value instanceof String) {
                return highLow(value);
            }
            return format(value, unit, units);
        }

        //! Get the two numbers from a text such as "H 12 / L -3"
        function highLow(text as String) as String {
            var numbers = [] as Array<String>;
            var current = "";
            var chars = text.toCharArray();
            for (var i = 0; i <= chars.size(); i++) {
                var c = i < chars.size() ? chars[i] : ' ';
                if (c >= '0' && c <= '9') {
                    current += c;
                } else {
                    if (!current.equals("") && !current.equals("-")) {
                        numbers.add(current);
                    }
                    current = c == '-' ? "-" : "";
                }
            }
            return numbers.size() == 2 ? numbers[0] + "/" + numbers[1] : NO_VALUE;
        }

        function timeOfDay(seconds as Number, is24Hour as Boolean) as String {
            var hour = seconds / 3600;
            var minute = ((seconds / 60) % 60).format("%02d");
            return is24Hour ? hour.format("%02d") + ":" + minute : ((hour + 11) % 12 + 1) + ":" + minute;
        }

        function duration(seconds as Number) as String {
            var hour = seconds / 3600;
            var minute = (seconds / 60) % 60;
            var rest = ":" + (seconds % 60).format("%02d");
            return hour > 0 ? hour + ":" + minute.format("%02d") + rest : minute + rest;
        }

        function isStatute(system as System.UnitsSystem) as Boolean {
            return system == System.UNIT_STATUTE;
        }

        // Both functions round to a whole number first, because "%.1f" can give "-0.0"

        function integer(value as Numeric) as String {
            return Math.round(value).toLong().toString();
        }

        function oneDecimal(value as Numeric) as String {
            return (Math.round(value * 10).toLong() / 10.0d).format("%.1f");
        }
    }
}
