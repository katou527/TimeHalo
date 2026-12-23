import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class TimeHaloView extends WatchUi.WatchFace {
    const FRAME_INTERVAL_MS = 50;

    private var _timer as Timer.Timer;
    private var _dial as TimeHaloDial? = null;
    private var _layout as TimeHaloLayout? = null;
    private var _details as TimeHaloDetails;
    private var _settings as TimeHaloPreferences;
    private var _visible as Boolean = false;
    private var _animating as Boolean = false;
    private var _firstFrame as Boolean = false;
    private var _startedAt as Number = 0;
    private var _durationMs as Number = TimeHaloDial.ANIMATION_DURATION_MS;

    function initialize() {
        WatchFace.initialize();
        _timer = new Timer.Timer();
        _details = new TimeHaloDetails();
        _settings = new TimeHaloPreferences();
    }

    function onLayout(dc as Dc) as Void {
        _dial = new TimeHaloDial(dc.getWidth(), dc.getHeight(), _settings.color);
        _layout = new TimeHaloLayout(dc.getWidth(), dc.getHeight());
    }

    function onShow() as Void {
        _visible = true;
        beginAnimation();
    }

    function onExitSleep() as Void {
        beginAnimation();
    }

    function onEnterSleep() as Void {
        stopAnimation();
        WatchUi.requestUpdate();
    }

    function onHide() as Void {
        _visible = false;
        stopAnimation();
    }

    private function beginAnimation() as Void {
        if (!_visible || _animating ||
            System.getDisplayMode() != System.DISPLAY_MODE_HIGH_POWER) {
            return;
        }

        _details.invalidateWeather();
        // Take the selected speed at the start of each animation.
        _durationMs = _settings.durationMs;
        _firstFrame = true;
        _animating = true;
        // Timers must start in a high-power lifecycle callback.
        _timer.start(method(:onAnimationTick), FRAME_INTERVAL_MS, true);
        WatchUi.requestUpdate();
    }

    private function stopAnimation() as Void {
        _timer.stop();
        _animating = false;
        _firstFrame = false;
    }

    function onAnimationTick() as Void {
        if (!_visible || System.getDisplayMode() != System.DISPLAY_MODE_HIGH_POWER) {
            stopAnimation();
            return;
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var highPower = System.getDisplayMode() == System.DISPLAY_MODE_HIGH_POWER;
        if (!highPower && _animating) {
            stopAnimation();
        }

        var elapsed = TimeHaloDial.ANIMATION_DURATION_MS;
        if (_animating) {
            if (_firstFrame) {
                _startedAt = System.getTimer();
                _firstFrame = false;
            }
            var realElapsed = System.getTimer() - _startedAt;
            elapsed = TimeHaloAnimation.referenceElapsed(realElapsed, _durationMs);
            if (realElapsed >= _durationMs) {
                stopAnimation();
            }
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        var dial = _dial as TimeHaloDial;
        var clock = System.getClockTime();
        var detailsColor = dial.detailsColor(elapsed, highPower);
        if (detailsColor != Graphics.COLOR_BLACK) {
            dc.setColor(detailsColor, Graphics.COLOR_BLACK);
            _details.draw(dc, _layout as TimeHaloLayout, detailsColor, System.getDeviceSettings(), _settings);
        }

        // The clock hands remain above the information, as on an analog dial.
        dial.draw(dc, elapsed, clock.hour, clock.min, highPower);
        dc.setAntiAlias(false);
    }

    function applySettings() as Void {
        var settings = new TimeHaloPreferences();
        if (settings.showWeather != _settings.showWeather) {
            _details.invalidateWeather();
        }
        var dial = _dial;
        if (dial != null && settings.color != _settings.color) {
            dial.setColorTheme(settings.color);
        }
        _settings = settings;
    }
}