import Toybox.Application;
import Toybox.Application.WatchFaceConfig;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;

module FaceKit {

    //! The selections of the user in the native watch face editor
    (:FaceSettings)
    module FaceSettings {

        //! Complete settings. The face makes this object with its default values.
        class Settings {
            var styleId as Number = 0;
            var dataColor as Number = Graphics.COLOR_WHITE;
            var accentColor as Number;
            //! Index 0 is the data field with ID 1, index 1 is the data field with ID 2, and so on
            var fields as Array<Complications.Id> = [];

            //! @param types The default data type of each data field
            //! @param accentColor The default accent color
            function initialize(types as Array<Complications.Type>, accentColor as Number) {
                for (var i = 0; i < types.size(); i++) {
                    fields.add(new Complications.Id(types[i]));
                }
                self.accentColor = accentColor;
            }
        }

        //! Read the settings from the system
        //! @param configId The configuration to read, or null for the active configuration
        //! @param settings A new object with the default values of the face
        function load(configId as WatchFaceConfig.Id or Null, settings as Settings) as Settings {
            return resolve(WatchFaceConfig.getSettings(configId), settings);
        }

        //! Replace each default value for which the user made a selection
        function resolve(config as WatchFaceConfig.Settings or Null, settings as Settings) as Settings {
            if (config == null) {
                return settings;
            }

            var styleId = config.styleId;
            if (styleId != null) {
                settings.styleId = styleId;
            }
            settings.dataColor = colorOr(config.complicationColor, settings.dataColor);
            settings.accentColor = colorOr(config.accentColor, settings.accentColor);

            var refs = config.complicationSettings;
            if (refs != null) {
                for (var i = 0; i < refs.size(); i++) {
                    var fieldId = refs[i].uniqueIdentifier;
                    var complicationId = refs[i].complicationId;
                    if (fieldId != null && complicationId != null && fieldId >= 1 && fieldId <= settings.fields.size()) {
                        settings.fields[fieldId - 1] = complicationId;
                    }
                }
            }
            return settings;
        }

        function colorOr(selected as WatchFaceConfig.Color or Null, defaultColor as Number) as Number {
            var color = selected != null ? selected.color : null;
            return color != null ? color as Number : defaultColor;
        }
    }
}
