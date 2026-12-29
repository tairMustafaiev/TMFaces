import Toybox.Application.WatchFaceConfig;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

module FaceKit {

    // Not a test: the marker keeps this function out of the release build
    (:debug)
    function testDefaults() as FaceSettings.Settings {
        return new FaceSettings.Settings([
            Complications.COMPLICATION_TYPE_STEPS,
            Complications.COMPLICATION_TYPE_HEART_RATE
        ] as Array<Complications.Type>, Graphics.COLOR_ORANGE);
    }

    (:test)
    function settingsWithoutSelectionGiveDefaults(logger as Test.Logger) as Boolean {
        var configs = [null, new WatchFaceConfig.Settings()] as Array<WatchFaceConfig.Settings or Null>;
        for (var i = 0; i < configs.size(); i++) {
            var settings = FaceSettings.resolve(configs[i], testDefaults());
            Test.assertEqual(0, settings.styleId);
            Test.assertEqual(Graphics.COLOR_WHITE, settings.dataColor);
            Test.assertEqual(Graphics.COLOR_ORANGE, settings.accentColor);
            Test.assertEqual(2, settings.fields.size());
            Test.assertEqual(Complications.COMPLICATION_TYPE_STEPS, settings.fields[0].getType());
            Test.assertEqual(Complications.COMPLICATION_TYPE_HEART_RATE, settings.fields[1].getType());
        }
        return true;
    }

    (:test)
    function settingsUseSelection(logger as Test.Logger) as Boolean {
        var color = new WatchFaceConfig.Color();
        color.color = Graphics.COLOR_GREEN;
        var ref = new WatchFaceConfig.ComplicationRef();
        ref.uniqueIdentifier = 2;
        ref.complicationId = new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY);
        var config = new WatchFaceConfig.Settings();
        config.styleId = 2;
        config.complicationColor = color;
        config.complicationSettings = [ref];

        var settings = FaceSettings.resolve(config, testDefaults());
        Test.assertEqual(2, settings.styleId);
        Test.assertEqual(Graphics.COLOR_GREEN, settings.dataColor);
        Test.assertEqual(Graphics.COLOR_ORANGE, settings.accentColor);
        Test.assertEqual(Complications.COMPLICATION_TYPE_STEPS, settings.fields[0].getType());
        Test.assertEqual(Complications.COMPLICATION_TYPE_BATTERY, settings.fields[1].getType());
        return true;
    }
}
