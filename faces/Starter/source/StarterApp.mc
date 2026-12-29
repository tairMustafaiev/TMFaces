import Toybox.Application;
import Toybox.Application.WatchFaceConfig;
import Toybox.Lang;
import Toybox.WatchUi;

class StarterApp extends Application.AppBase {

    private var _editing as Boolean = false;
    private var _configId as WatchFaceConfig.Id?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        if (state != null) {
            var editing = state[:launchedFromWatchFaceSettingsEditor] as Boolean?;
            _editing = (editing != null) && editing;
            _configId = state[:configId] as WatchFaceConfig.Id?;
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new StarterView(_editing, _configId);
        return _editing ? [view, new StarterEditDelegate(view)] : [view];
    }
}
