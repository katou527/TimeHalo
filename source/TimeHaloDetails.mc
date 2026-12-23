import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

// Text and outlined icons share the color already selected by the watch face.
class TimeHaloDetails {
    private var _dateFont as Graphics.FontType? = null;
    private var _statusFont as Graphics.FontType? = null;
    private var _weatherFont as Graphics.FontType? = null;
    private var _fontSide as Number = -1;
    private var _weatherMinute as Number = -1;
    private var _weather as Weather.CurrentConditions? = null;
    private var _status as TimeHaloStatusDisplay;

    function initialize() {
        _status = new TimeHaloStatusDisplay();
    }

    function draw(dc as Dc, layout as TimeHaloLayout, color as Number,
                  deviceSettings as System.DeviceSettings, settings as TimeHaloPreferences) as Void {
        if (_fontSide != layout.side) {
            // Conservative strings keep changing dates/battery values in bounds.
            _dateFont = TimeHaloText.fitFont(dc, "00/00 WWW", layout.detailsWidth, layout.dateHeight);
            _statusFont = TimeHaloText.fitFont(dc, "000000", layout.side * 0.24f, layout.statusHeight);
            _weatherFont = null;
            _fontSide = layout.side;
        }
        var now = Time.now();
        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var dateText = formatDate(date.month as Number, date.day, date.day_of_week as Number);
        if (settings.showWeather) {
            drawWeather(dc, layout, now, deviceSettings.temperatureUnits);
        }
        dc.drawText(layout.centerX, layout.dateY,
            _dateFont as Graphics.FontType, dateText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        _status.draw(dc, layout, color, deviceSettings.notificationCount > 0,
            _statusFont as Graphics.FontType, settings.statusRows);
    }

    function invalidateWeather() as Void {
        _weatherMinute = -1;
    }

    private function drawWeather(dc as Dc, layout as TimeHaloLayout,
                                 now as Time.Moment, units as System.UnitsSystem) as Void {
        var minute = now.value() / 60;
        if (_weatherMinute != minute) {
            _weather = (Weather has :getCurrentConditions) ? Weather.getCurrentConditions() : null;
            _weatherMinute = minute;
        }
        var conditions = _weather;
        if (conditions == null) {
            return;
        }
        var icon = TimeHaloWeather.iconForCondition(conditions.condition);
        var temperature = conditions.temperature;
        if (icon == null && temperature == null) {
            return;
        }

        var text = "";
        var textWidth = 0;
        if (temperature != null) {
            if (_weatherFont == null) {
                _weatherFont = TimeHaloText.fitFont(dc, "-888°F", layout.side * 0.24f, layout.dateHeight);
            }
            text = TimeHaloWeather.formatTemperature(temperature, units);
            textWidth = dc.getTextWidthInPixels(text, _weatherFont as Graphics.FontType).toNumber();
        }

        // Center the icon and temperature together, including either one on its own.
        var iconSize = icon == null ? 0 : (layout.side * 0.074f).toNumber();
        var iconGap = icon != null && temperature != null ? (layout.side * 0.015f).toNumber() : 0;
        var left = (layout.centerX - (iconSize + iconGap + textWidth) / 2.0f).toNumber();
        var y = layout.weatherY.toNumber();
        if (icon != null) {
            TimeHaloWeather.drawIcon(dc, icon, left, y - iconSize / 2, iconSize);
        }
        if (temperature != null) {
            dc.drawText(left + iconSize + iconGap, y, _weatherFont as Graphics.FontType, text,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    function formatDate(month as Number, day as Number, weekday as Number) as String {
        var weekdays = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        return month.format("%02d") + "/" + day.format("%02d") + " " + weekdays[weekday - 1];
    }

}

module TimeHaloText {
    // Choose from measured metrics, using scalable fonts where available.
    function fitFont(dc as Dc, text as String, maxWidth as Numeric, maxHeight as Numeric) as Graphics.FontType {
        if (Graphics has :getVectorFont) {
            for (var size = maxHeight.toNumber(); size >= 6; size -= 1) {
                var vectorFont = Graphics.getVectorFont({
                    :face => ["RobotoRegular", "RobotoCondensedRegular"],
                    :size => size
                });
                if (vectorFont == null) {
                    break;
                }
                if (dc.getFontHeight(vectorFont) <= maxHeight &&
                    dc.getTextWidthInPixels(text, vectorFont) <= maxWidth) {
                    return vectorFont;
                }
            }
        }
        var fonts = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
        for (var i = 0; i < fonts.size(); i += 1) {
            if (dc.getFontHeight(fonts[i]) <= maxHeight &&
                dc.getTextWidthInPixels(text, fonts[i]) <= maxWidth) {
                return fonts[i];
            }
        }
        return Graphics.FONT_XTINY;
    }
}
