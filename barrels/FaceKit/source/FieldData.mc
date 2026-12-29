import Toybox.Complications;
import Toybox.Lang;
import Toybox.System;

module FaceKit {

    //! Data field values by subscription
    (:FieldData)
    module FieldData {

        //! Read the units that the user selected on the watch
        function systemUnits() as FieldFormat.Units {
            var device = System.getDeviceSettings();
            return new FieldFormat.Units(
                device.distanceUnits,
                device.elevationUnits,
                device.heightUnits,
                device.paceUnits,
                device.temperatureUnits,
                device.weightUnits
            );
        }

        //! Read the raw value of a data type one time, without a subscription
        function value(type as Complications.Type) as Complications.Value? {
            try {
                return Complications.getComplication(new Complications.Id(type)).value;
            } catch (ex instanceof Complications.ComplicationNotFoundException) {
                return null;
            }
        }

        //! Read a data type one time as text, without a subscription
        function read(type as Complications.Type) as String {
            try {
                return textOf(Complications.getComplication(new Complications.Id(type)), type);
            } catch (ex instanceof Complications.ComplicationNotFoundException) {
                return FieldFormat.NO_VALUE;
            }
        }

        function textOf(complication as Complications.Complication, type as Complications.Type?) as String {
            return FieldFormat.formatType(type, complication.value, complication.unit,
                systemUnits(), System.getDeviceSettings().is24Hour);
        }

        //! Keeps the last text of each data field. Make only one object, because the system
        //! has one change callback for each app.
        class Store {

            private var _ids as Array<Complications.Id> = [];
            private var _texts as Array<String> = [];
            private var _labels as Array<String> = [];

            //! Read the current values, without a subscription
            function initialize(ids as Array<Complications.Id>) {
                Complications.registerComplicationChangeCallback(method(:onComplicationChange));
                setFields(ids, false);
            }

            //! Replace the data types and read the current values one time
            //! @param live true to subscribe to changes
            function setFields(ids as Array<Complications.Id>, live as Boolean) as Void {
                Complications.unsubscribeFromAllUpdates();
                _ids = ids;
                _texts = [];
                _labels = [];
                for (var i = 0; i < ids.size(); i++) {
                    _texts.add(FieldFormat.NO_VALUE);
                    _labels.add("");
                    if (!live || subscribe(ids[i])) {
                        update(i);
                    }
                }
            }

            //! Get the last value of a data field as text
            function text(index as Number) as String {
                return _texts[index];
            }

            //! Get the short label of a data field, or an empty text
            function label(index as Number) as String {
                return _labels[index];
            }

            //! Store a new value. The next system update draws it.
            function onComplicationChange(id as Complications.Id) as Void {
                for (var i = 0; i < _ids.size(); i++) {
                    if (id.equals(_ids[i])) {
                        update(i);
                    }
                }
            }

            private function subscribe(id as Complications.Id) as Boolean {
                try {
                    return Complications.subscribeToUpdates(id);
                } catch (ex instanceof Complications.ComplicationNotFoundException) {
                    return false;
                } catch (ex instanceof Lang.OperationNotAllowedException) {
                    // Too many active subscriptions
                    return false;
                }
            }

            private function update(index as Number) as Void {
                try {
                    var complication = Complications.getComplication(_ids[index]);
                    var label = complication.shortLabel;
                    _texts[index] = textOf(complication, _ids[index].getType());
                    _labels[index] = label != null ? label : "";
                } catch (ex instanceof Complications.ComplicationNotFoundException) {
                    _texts[index] = FieldFormat.NO_VALUE;
                    _labels[index] = "";
                }
            }
        }
    }
}
