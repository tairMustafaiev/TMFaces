import Toybox.Complications;
import Toybox.Lang;

//! The icon for each data type and each weather condition
module Icons {

    enum Weather {
        CLEAR,
        PARTLY,
        CLOUDY,
        RAIN,
        SNOW,
        STORM,
        FOG,
        WIND
    }

    const WEATHER_ICONS = [
        Rez.Drawables.WeatherClear, Rez.Drawables.WeatherPartly, Rez.Drawables.WeatherCloudy, Rez.Drawables.WeatherRain,
        Rez.Drawables.WeatherSnow, Rez.Drawables.WeatherStorm, Rez.Drawables.WeatherFog, Rez.Drawables.WeatherWind
    ] as Array<ResourceId>;

    // The group of each Weather.CONDITION_* value, in the order of the values from 0 to 52
    const GROUPS = [
        CLEAR, PARTLY, CLOUDY, RAIN, SNOW, WIND, STORM, SNOW, FOG, FOG,
        SNOW, RAIN, STORM, RAIN, RAIN, RAIN, SNOW, SNOW, SNOW, SNOW,
        CLOUDY, SNOW, PARTLY, CLEAR, RAIN, RAIN, RAIN, RAIN, STORM, FOG,
        FOG, RAIN, STORM, FOG, SNOW, FOG, WIND, FOG, FOG, FOG,
        CLEAR, STORM, STORM, SNOW, SNOW, RAIN, SNOW, SNOW, SNOW, SNOW,
        SNOW, SNOW, PARTLY
    ] as Array<Weather>;

    //! Get the icon group of a weather condition. An unknown condition gives the cloudy icon.
    function weather(condition as Complications.Value?) as Weather {
        if (condition instanceof Number && condition >= 0 && condition < GROUPS.size()) {
            return GROUPS[condition];
        }
        return CLOUDY;
    }

    //! Get the icon of a data type, or null
    function forType(type as Complications.Type?) as ResourceId? {
        if (type != null) {
            switch (type) {
                case Complications.COMPLICATION_TYPE_HEART_RATE:
                    return Rez.Drawables.HeartRate;
                case Complications.COMPLICATION_TYPE_BODY_BATTERY:
                    return Rez.Drawables.BodyBattery;
                case Complications.COMPLICATION_TYPE_CALORIES:
                    return Rez.Drawables.Calories;
                case Complications.COMPLICATION_TYPE_INTENSITY_MINUTES:
                    return Rez.Drawables.Intensity;
                case Complications.COMPLICATION_TYPE_FLOORS_CLIMBED:
                    return Rez.Drawables.Floors;
                case Complications.COMPLICATION_TYPE_STRESS:
                    return Rez.Drawables.Stress;
                case Complications.COMPLICATION_TYPE_RECOVERY_TIME:
                    return Rez.Drawables.Recovery;
                case Complications.COMPLICATION_TYPE_RESPIRATION_RATE:
                    return Rez.Drawables.Respiration;
                case Complications.COMPLICATION_TYPE_PULSE_OX:
                    return Rez.Drawables.PulseOx;
                case Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT:
                    return Rez.Drawables.Notifications;
            }
        }
        return null;
    }

    //! Get the unit to show after a value, or an empty text
    function unit(type as Complications.Type?) as String {
        if (type != null) {
            switch (type) {
                case Complications.COMPLICATION_TYPE_INTENSITY_MINUTES:
                    return "min";
                case Complications.COMPLICATION_TYPE_RECOVERY_TIME:
                    return "h";
                case Complications.COMPLICATION_TYPE_PULSE_OX:
                    return "%";
            }
        }
        return "";
    }
}
