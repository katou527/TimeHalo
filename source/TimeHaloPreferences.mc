import Toybox.Application;
import Toybox.Lang;

class TimeHaloPreferences {
    var color as Number;
    var durationMs as Number;
    var showWeather as Boolean;
    var statusRows as Array<Array<Number>>;

    function initialize() {
        color = TimeHaloColors.colorForTheme(Application.Properties.getValue("ColorTheme"));
        durationMs = TimeHaloAnimation.durationForSpeed(Application.Properties.getValue("AnimationSpeed"));
        showWeather = Application.Properties.getValue("ShowWeather") != false;
        statusRows = TimeHaloStatus.rowsForSelection(
            Application.Properties.getValue("ShowSteps") != false,
            Application.Properties.getValue("ShowHeartRate") != false,
            Application.Properties.getValue("ShowNotifications") != false,
            Application.Properties.getValue("ShowBattery") != false);
    }
}
