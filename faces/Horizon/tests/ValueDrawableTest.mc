import Toybox.Complications;
import Toybox.Lang;
import Toybox.Test;

(:test)
function iconAndUnitChangeTogether(logger as Test.Logger) as Boolean {
    var value = new ValueDrawable(0, 21, 156, true, 454);
    value.setType(Complications.COMPLICATION_TYPE_FLOORS_CLIMBED);
    value.setText("12");
    var floors = value.icon;
    Test.assert(floors != null);
    Test.assertEqual("", value.unit());

    value.setType(Complications.COMPLICATION_TYPE_PULSE_OX);
    var pulseOx = value.icon;
    Test.assert(pulseOx != null);
    Test.assert(pulseOx != floors);
    Test.assertEqual("%", value.unit());

    // The same type keeps its icon object
    value.setType(Complications.COMPLICATION_TYPE_PULSE_OX);
    Test.assert(value.icon == pulseOx);
    return true;
}

(:test)
function unitIsSeparateFromTheNumber(logger as Test.Logger) as Boolean {
    var value = new ValueDrawable(0, 21, 156, true, 454);
    value.setType(Complications.COMPLICATION_TYPE_RECOVERY_TIME);
    value.setText("18h");
    Test.assertEqual("18", value.text());
    Test.assertEqual("h", value.unit());
    value.setText(FaceKit.FieldFormat.NO_VALUE);
    Test.assertEqual("--", value.text());
    Test.assertEqual("", value.unit());
    return true;
}
