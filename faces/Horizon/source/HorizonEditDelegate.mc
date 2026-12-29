import Toybox.Application.WatchFaceConfig;
import Toybox.Lang;
import Toybox.WatchUi;

//! Connects the view to the native watch face editor. The app uses it only in the editor.
class HorizonEditDelegate extends WatchUi.WatchFaceDelegate {

    private var _view as HorizonView;

    function initialize(view as HorizonView) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    function onWatchFaceConfigEdited(options as {
                :configId as WatchFaceConfig.Id,
                :type as WatchUi.WatchFaceConfigType?,
                :committed as Boolean
            }) as Void {
        _view.applyEdit(options[:configId] as WatchFaceConfig.Id?, options[:type] as WatchUi.WatchFaceConfigType?);
    }

    function getComplicationDrawable(complication as WatchFaceConfig.ComplicationRef)
            as WatchUi.Drawable or WatchUi.ComplicationDrawableRef or Null {
        return _view.selectField(complication.uniqueIdentifier);
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        var point = clickEvent.getCoordinates();
        var fieldId = _view.fieldAt(point[0], point[1]);
        if (fieldId == null) {
            return false;
        }
        setSelectedComplication(fieldId);
        return true;
    }
}
