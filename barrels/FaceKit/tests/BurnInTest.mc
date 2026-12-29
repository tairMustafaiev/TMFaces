import Toybox.Lang;
import Toybox.Test;

module FaceKit {

    (:test)
    function burnInStaysInRange(logger as Test.Logger) as Boolean {
        for (var minute = 0; minute < 1440; minute++) {
            var position = BurnIn.offset(minute);
            Test.assertMessage(position[0].abs() <= 4 && position[1].abs() <= 4, "minute " + minute);
        }
        return true;
    }

    (:test)
    function burnInMovesEachMinute(logger as Test.Logger) as Boolean {
        for (var minute = 0; minute < 1440; minute++) {
            var a = BurnIn.offset(minute);
            var b = BurnIn.offset((minute + 1) % 1440);
            Test.assertMessage(a[0] != b[0] || a[1] != b[1], "minute " + minute);
        }
        return true;
    }

    //! A stroke of eight pixels or less, in any direction along x or y, leaves each pixel
    //! in any four consecutive minutes
    (:test)
    function burnInCoversFullRangeInFourMinutes(logger as Test.Logger) as Boolean {
        for (var minute = 0; minute < 1440; minute++) {
            for (var axis = 0; axis < 2; axis++) {
                var low = false;
                var high = false;
                for (var i = 0; i < 4; i++) {
                    var value = BurnIn.offset((minute + i) % 1440)[axis] as Number;
                    low = low || value == -4;
                    high = high || value == 4;
                }
                Test.assertMessage(low && high, "minute " + minute + " axis " + axis);
            }
        }
        return true;
    }
}
