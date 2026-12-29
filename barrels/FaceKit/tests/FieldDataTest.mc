import Toybox.Complications;
import Toybox.Lang;
import Toybox.Test;

module FaceKit {

    (:test)
    function unavailableDataGivesNoValue(logger as Test.Logger) as Boolean {
        var ids = [new Complications.Id(Complications.COMPLICATION_TYPE_INVALID)] as Array<Complications.Id>;
        var data = new FieldData.Store(ids);
        Test.assertEqual("--", data.text(0));
        Test.assertEqual("", data.label(0));
        data.setFields(ids, true);
        Test.assertEqual("--", data.text(0));
        Test.assertEqual("", data.label(0));
        return true;
    }

    (:test)
    function availableDataGivesValue(logger as Test.Logger) as Boolean {
        var ids = [
            new Complications.Id(Complications.COMPLICATION_TYPE_INVALID),
            new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY)
        ] as Array<Complications.Id>;
        var data = new FieldData.Store(ids);
        data.setFields(ids, true);
        logger.debug("battery: " + data.label(1) + " " + data.text(1));
        Test.assertEqual("--", data.text(0));
        Test.assertNotEqual("--", data.text(1));
        return true;
    }

    (:test)
    function oneReadWithoutSubscription(logger as Test.Logger) as Boolean {
        Test.assertEqual("--", FieldData.read(Complications.COMPLICATION_TYPE_INVALID));
        Test.assert(FieldData.value(Complications.COMPLICATION_TYPE_INVALID) == null);
        Test.assertNotEqual("--", FieldData.read(Complications.COMPLICATION_TYPE_BATTERY));
        Test.assert(FieldData.value(Complications.COMPLICATION_TYPE_BATTERY) != null);
        return true;
    }
}
