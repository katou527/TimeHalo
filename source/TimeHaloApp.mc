import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class TimeHaloApp extends Application.AppBase {
    private var _view as TimeHaloView? = null;

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        _view = new TimeHaloView();
        return [ _view as TimeHaloView ];
    }

    // New app settings have been received so trigger a UI update
    function onSettingsChanged() as Void {
        var view = _view;
        if (view != null) {
            view.applySettings();
        }
        WatchUi.requestUpdate();
    }

}

function getApp() as TimeHaloApp {
    return Application.getApp() as TimeHaloApp;
}