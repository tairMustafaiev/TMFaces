import Toybox.Activity;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.UserProfile;

//! The fixed values that need more than one data type or the activity history
module HorizonData {

    //! Know if the next sun event is the sunrise
    function isSunriseNext(now as Number, sunrise as Number?, sunset as Number?) as Boolean {
        if (sunrise == null || sunset == null) {
            return false;
        }
        return now < sunrise || now >= sunset;
    }

    //! Get the text of a selectable field. The calories data type of Garmin contains only the
    //! active calories, so this field shows the total for the day from the activity monitor.
    //! @param text The text from the data type
    //! @param calories The total calories of the day
    function fieldText(type as Complications.Type?, text as String, calories as Number?) as String {
        if (type != Complications.COMPLICATION_TYPE_CALORIES) {
            return text;
        }
        return calories != null ? calories.toString() : FaceKit.FieldFormat.NO_VALUE;
    }

    //! Get the distance of the most recent run as text
    function lastRun() as String {
        var history = UserProfile.getUserActivityHistory();
        var run = null as UserActivity?;
        // The order of the history is not documented, so compare all activities
        for (var activity = history.next(); activity != null; activity = history.next()) {
            run = newerRun(run, activity);
        }
        var distance = run != null ? run.distance : null;
        return FaceKit.FieldFormat.format(distance, Complications.UNIT_DISTANCE, FaceKit.FieldData.systemUnits());
    }

    //! Get the activity if it is a run that is newer than the current run
    function newerRun(run as UserActivity?, activity as UserActivity) as UserActivity? {
        var start = activity.startTime;
        if (activity.type != Activity.SPORT_RUNNING || activity.distance == null || start == null) {
            return run;
        }
        var currentStart = run != null ? run.startTime : null;
        return currentStart == null || start.value() > currentStart.value() ? activity : run;
    }
}
