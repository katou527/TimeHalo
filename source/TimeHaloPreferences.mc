import Toybox.Application;
import Toybox.Lang;

class TimeHaloPreferences {
    var showWeather as Boolean;
    var statusRows as Array<Array<Number>>;

    function initialize() {
        showWeather = Application.Properties.getValue("ShowWeather") != false;
        statusRows = TimeHaloStatus.rowsForSelection(
            Application.Properties.getValue("ShowSteps") != false,
            Application.Properties.getValue("ShowHeartRate") != false,
            Application.Properties.getValue("ShowNotifications") != false,
            Application.Properties.getValue("ShowBattery") != false);
    }
}
