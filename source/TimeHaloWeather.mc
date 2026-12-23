import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Weather;

module TimeHaloWeather {
    enum {
        ICON_SUN,
        ICON_PARTLY_CLOUDY,
        ICON_CLOUD,
        ICON_RAIN,
        ICON_SNOW,
        ICON_THUNDER,
        ICON_FOG,
        ICON_WIND,
        ICON_WINTRY_MIX
    }

    function formatTemperature(celsius as Numeric, units as System.UnitsSystem) as String {
        var fahrenheit = units == System.UNIT_STATUTE;
        var value = fahrenheit ? celsius.toFloat() * 1.8f + 32.0f : celsius;
        return Math.round(value).toNumber().format("%d") + (fahrenheit ? "°F" : "°C");
    }

    function iconForCondition(condition as Number?) as Number? {
        if (condition == null) {
            return null;
        }
        switch (condition) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_FAIR:
                return ICON_SUN;
            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_PARTLY_CLEAR:
            case Weather.CONDITION_MOSTLY_CLEAR:
            case Weather.CONDITION_THIN_CLOUDS:
                return ICON_PARTLY_CLOUDY;
            case Weather.CONDITION_MOSTLY_CLOUDY:
            case Weather.CONDITION_CLOUDY:
                return ICON_CLOUD;
            case Weather.CONDITION_RAIN:
            case Weather.CONDITION_SCATTERED_SHOWERS:
            case Weather.CONDITION_UNKNOWN_PRECIPITATION:
            case Weather.CONDITION_LIGHT_RAIN:
            case Weather.CONDITION_HEAVY_RAIN:
            case Weather.CONDITION_LIGHT_SHOWERS:
            case Weather.CONDITION_SHOWERS:
            case Weather.CONDITION_HEAVY_SHOWERS:
            case Weather.CONDITION_CHANCE_OF_SHOWERS:
            case Weather.CONDITION_DRIZZLE:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN:
                return ICON_RAIN;
            case Weather.CONDITION_SNOW:
            case Weather.CONDITION_LIGHT_SNOW:
            case Weather.CONDITION_HEAVY_SNOW:
            case Weather.CONDITION_CHANCE_OF_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW:
            case Weather.CONDITION_FLURRIES:
                return ICON_SNOW;
            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
            case Weather.CONDITION_CHANCE_OF_THUNDERSTORMS:
                return ICON_THUNDER;
            case Weather.CONDITION_FOG:
            case Weather.CONDITION_HAZY:
            case Weather.CONDITION_MIST:
            case Weather.CONDITION_DUST:
            case Weather.CONDITION_SMOKE:
            case Weather.CONDITION_SAND:
            case Weather.CONDITION_VOLCANIC_ASH:
            case Weather.CONDITION_HAZE:
                return ICON_FOG;
            case Weather.CONDITION_WINDY:
            case Weather.CONDITION_TORNADO:
            case Weather.CONDITION_SQUALL:
            case Weather.CONDITION_SANDSTORM:
            case Weather.CONDITION_HURRICANE:
            case Weather.CONDITION_TROPICAL_STORM:
                return ICON_WIND;
            case Weather.CONDITION_WINTRY_MIX:
            case Weather.CONDITION_HAIL:
            case Weather.CONDITION_LIGHT_RAIN_SNOW:
            case Weather.CONDITION_HEAVY_RAIN_SNOW:
            case Weather.CONDITION_RAIN_SNOW:
            case Weather.CONDITION_ICE:
            case Weather.CONDITION_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_FREEZING_RAIN:
            case Weather.CONDITION_SLEET:
            case Weather.CONDITION_ICE_SNOW:
                return ICON_WINTRY_MIX;
            default:
                return null;
        }
    }

    // These shapes share a 24-unit square and use the caller's foreground color.
    function drawIcon(dc as Dc, icon as Number, left as Numeric, top as Numeric, size as Number) as Void {
        var scale = size / 24.0f;
        var penWidth = (size / 14).toNumber();
        dc.setPenWidth(penWidth > 0 ? penWidth : 1);
        switch (icon) {
            case ICON_SUN:
                drawSun(dc, left + 12 * scale, top + 12 * scale, scale);
                break;
            case ICON_PARTLY_CLOUDY:
                drawSun(dc, left + 16 * scale, top + 8 * scale, scale * 0.70f);
                drawCloud(dc, left, top + 6 * scale, scale * 0.88f);
                break;
            case ICON_CLOUD:
                drawCloud(dc, left, top + 3 * scale, scale);
                break;
            case ICON_WIND:
                dc.drawLine(left + 5 * scale, top + 7 * scale, left + 18 * scale, top + 7 * scale);
                dc.drawLine(left + 2 * scale, top + 12 * scale, left + 22 * scale, top + 12 * scale);
                dc.drawLine(left + 7 * scale, top + 17 * scale, left + 17 * scale, top + 17 * scale);
                break;
            default:
                drawCloud(dc, left, top, scale);
                if (icon == ICON_RAIN || icon == ICON_WINTRY_MIX) {
                    dc.drawLine(left + 8 * scale, top + 18 * scale, left + 6 * scale, top + 21 * scale);
                }
                switch (icon) {
                    case ICON_RAIN:
                        dc.drawLine(left + 14 * scale, top + 18 * scale, left + 12 * scale, top + 21 * scale);
                        dc.drawLine(left + 20 * scale, top + 18 * scale, left + 18 * scale, top + 21 * scale);
                        break;
                    case ICON_SNOW:
                    case ICON_WINTRY_MIX:
                        dc.drawLine(left + 12 * scale, top + 20 * scale, left + 18 * scale, top + 20 * scale);
                        dc.drawLine(left + 15 * scale, top + 17 * scale, left + 15 * scale, top + 23 * scale);
                        break;
                    case ICON_THUNDER:
                        dc.drawLine(left + 13 * scale, top + 15 * scale, left + 10 * scale, top + 19 * scale);
                        dc.drawLine(left + 10 * scale, top + 19 * scale, left + 15 * scale, top + 19 * scale);
                        dc.drawLine(left + 15 * scale, top + 19 * scale, left + 12 * scale, top + 23 * scale);
                        break;
                    case ICON_FOG:
                        dc.drawLine(left + 3 * scale, top + 18 * scale, left + 21 * scale, top + 18 * scale);
                        dc.drawLine(left + 6 * scale, top + 22 * scale, left + 18 * scale, top + 22 * scale);
                        break;
                }
                break;
        }
        dc.setPenWidth(1);
    }

    function drawCloud(dc as Dc, left as Numeric, top as Numeric, scale as Float) as Void {
        dc.fillRoundedRectangle(left + scale, top + 8 * scale, 22 * scale, 8 * scale, 4 * scale);
        dc.fillCircle(left + 7 * scale, top + 8 * scale, 4 * scale);
        dc.fillCircle(left + 13 * scale, top + 7 * scale, 6 * scale);
    }

    function drawSun(dc as Dc, x as Numeric, y as Numeric, scale as Float) as Void {
        dc.drawCircle(x, y, 4 * scale);
        for (var ray = 0; ray < 8; ray += 1) {
            var angle = ray * Math.PI / 4;
            var dx = Math.cos(angle) * scale;
            var dy = Math.sin(angle) * scale;
            dc.drawLine(x + 7 * dx, y + 7 * dy, x + 10 * dx, y + 10 * dy);
        }
    }
}
