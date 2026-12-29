import Toybox.Lang;
import Toybox.Test;

(:test)
function dayProgressCoversDayAndNight(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.0f, Gauge.dayProgress(28800, 28800, 57600) as Float);
    Test.assertEqual(0.5f, Gauge.dayProgress(43200, 28800, 57600) as Float);
    Test.assert(Gauge.dayProgress(28799, 28800, 57600) == null);
    Test.assert(Gauge.dayProgress(57600, 28800, 57600) == null);
    Test.assert(Gauge.dayProgress(43200, null, 57600) == null);
    Test.assert(Gauge.dayProgress(43200, 28800, null) == null);
    return true;
}

(:test)
function goalProgressStaysInRange(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.75f, Gauge.goalProgress(7500, 10000));
    Test.assertEqual(1.0f, Gauge.goalProgress(10000, 10000));
    Test.assertEqual(1.0f, Gauge.goalProgress(25000, 10000));
    Test.assertEqual(0.0f, Gauge.goalProgress(7500, null));
    Test.assertEqual(0.0f, Gauge.goalProgress(7500, 0));
    Test.assertEqual(0.0f, Gauge.goalProgress(null, 10000));
    return true;
}

(:test)
function lineLengthFollowsLevel(logger as Test.Logger) as Boolean {
    Test.assertEqual(198, Gauge.lineLength(78, 254));
    Test.assertEqual(254, Gauge.lineLength(100, 254));
    Test.assertEqual(0, Gauge.lineLength(0, 254));
    return true;
}

(:test)
function shadowGoesFromDarkToBright(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.0f, Gauge.shadow(-2.0f, 36));
    Test.assertEqual(0.5f, Gauge.shadow(18.0f, 36));
    Test.assertEqual(1.0f, Gauge.shadow(36.0f, 36));
    return true;
}
