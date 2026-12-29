import Toybox.Activity;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Test;
import Toybox.Time;
import Toybox.UserProfile;

(:debug)
function testActivity(type as Activity.Sport, start as Number, distance as Number?) as UserActivity {
    var activity = new UserActivity();
    activity.type = type;
    activity.startTime = new Time.Moment(start);
    activity.distance = distance;
    return activity;
}

(:test)
function nextSunEventChangesAtSunriseAndSunset(logger as Test.Logger) as Boolean {
    Test.assert(HorizonData.isSunriseNext(28799, 28800, 57600));
    Test.assert(!HorizonData.isSunriseNext(28800, 28800, 57600));
    Test.assert(!HorizonData.isSunriseNext(57599, 28800, 57600));
    Test.assert(HorizonData.isSunriseNext(57600, 28800, 57600));
    Test.assert(!HorizonData.isSunriseNext(28799, null, null));
    return true;
}

(:test)
function lastRunIsTheNewestRun(logger as Test.Logger) as Boolean {
    var activities = [
        testActivity(Activity.SPORT_RUNNING, 200, 5000),
        testActivity(Activity.SPORT_RUNNING, 300, 8240),
        testActivity(Activity.SPORT_CYCLING, 400, 30000),
        testActivity(Activity.SPORT_RUNNING, 500, null),
        testActivity(Activity.SPORT_RUNNING, 100, 3000)
    ] as Array<UserActivity>;
    var run = null as UserActivity?;
    for (var i = 0; i < activities.size(); i++) {
        run = HorizonData.newerRun(run, activities[i]);
    }
    Test.assert(run != null);
    Test.assertEqual(8240, (run as UserActivity).distance as Number);
    Test.assert(HorizonData.newerRun(null, activities[2]) == null);
    return true;
}

(:test)
function caloriesAreTheTotalOfTheDay(logger as Test.Logger) as Boolean {
    var calories = Complications.COMPLICATION_TYPE_CALORIES;
    Test.assertEqual("1491", HorizonData.fieldText(calories, "84", 1491));
    Test.assertEqual("--", HorizonData.fieldText(calories, "84", null));
    Test.assertEqual("65", HorizonData.fieldText(Complications.COMPLICATION_TYPE_HEART_RATE, "65", 1491));
    return true;
}
