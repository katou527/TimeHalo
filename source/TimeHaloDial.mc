import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

class TimeHaloDial {
    // Timing follows the reference GIF, excluding its final hold and loop reset.
    const SWEEP_START_MS = 120;
    const SWEEP_END_MS = 1200;
    const HANDS_APPEAR_MS = 800;
    const LIGHT_FADE_START_MS = 1240;
    static const ANIMATION_DURATION_MS = 1640;

    const HALO_RADIUS = 0.970f;
    const HALO_TAIL_DEGREES = 60.0f;
    const HALO_SEGMENTS = 16;
    const SLEEP_BRIGHTNESS = 0.40f;

    private var _centerX as Float;
    private var _centerY as Float;
    private var _radius as Float;
    private var _palette as TimeHaloPalette;

    function initialize(width as Number, height as Number, color as Number) {
        _centerX = width / 2.0f;
        _centerY = height / 2.0f;
        _radius = (width < height ? width : height) / 2.0f;
        _palette = new TimeHaloPalette(color);
    }

    function setColorTheme(color as Number) as Void {
        _palette = new TimeHaloPalette(color);
    }

    function draw(dc as Dc, elapsed as Number, hours as Number,
                  minutes as Number, highPower as Boolean) as Void {
        var sweepProgress = progressBetween(elapsed, SWEEP_START_MS, SWEEP_END_MS);
        // Gradually accelerate and decelerate over a half-turn.
        var sweep = 180.0f * sweepProgress * sweepProgress * (3.0f - 2.0f * sweepProgress);
        var brightness = highPower ? 1.0f : SLEEP_BRIGHTNESS;

        if (highPower && elapsed > SWEEP_START_MS && elapsed < ANIMATION_DURATION_MS) {
            var lightBrightness = 1.0f - progressBetween(elapsed, LIGHT_FADE_START_MS, ANIMATION_DURATION_MS);
            drawHalo(dc, sweep, sweep, lightBrightness);
            drawHalo(dc, sweep + 180.0f, sweep, lightBrightness);
        }

        drawTicks(dc, sweep, elapsed, brightness);

        var handBrightness = progressBetween(elapsed, HANDS_APPEAR_MS, SWEEP_END_MS) * brightness;
        if (handBrightness > 0.0f) {
            drawHands(dc, hours, minutes, handBrightness);
        }
    }

    function detailsColor(elapsed as Number, highPower as Boolean) as Number {
        var brightness = progressBetween(elapsed, LIGHT_FADE_START_MS, ANIMATION_DURATION_MS);
        if (!highPower) {
            brightness *= SLEEP_BRIGHTNESS;
        }
        return TimeHaloColors.scale(_palette.minuteHand, brightness);
    }

    private function drawHalo(dc as Dc, headAngle as Float, sweep as Float, brightness as Float) as Void {
        var tail = sweep < HALO_TAIL_DEGREES ? sweep : HALO_TAIL_DEGREES;
        if (tail < 1.0f) {
            return;
        }

        var step = tail / HALO_SEGMENTS;
        var outerHalfWidth = pixelSize(0.052f) / (2.0f * _radius);
        var trailHalfWidth = pixelSize(0.012f) / (2.0f * _radius);
        var startAngle = (headAngle - tail) * Math.PI / 180.0f;
        var startX = Math.sin(startAngle) * _radius;
        var startY = -Math.cos(startAngle) * _radius;

        for (var i = HALO_SEGMENTS - 1; i >= 0; i -= 1) {
            var endAngle = (headAngle - i * step) * Math.PI / 180.0f;
            var endX = Math.sin(endAngle) * _radius;
            var endY = -Math.cos(endAngle) * _radius;
            var remaining = 1.0f - (i + 0.5f) / HALO_SEGMENTS;
            var intensity = brightness * remaining * remaining;

            // All three layers share the same radial boundary at each end.
            // This avoids arc angle rounding or caps advancing past the band.
            drawHaloSector(dc, startX, startY, endX, endY,
                HALO_RADIUS - outerHalfWidth, HALO_RADIUS + outerHalfWidth,
                TimeHaloColors.scale(_palette.haloOuter, intensity));
            drawHaloSector(dc, startX, startY, endX, endY,
                HALO_RADIUS - 0.112f, HALO_RADIUS + 0.009f,
                TimeHaloColors.scale(_palette.haloFill, intensity));
            drawHaloSector(dc, startX, startY, endX, endY,
                HALO_RADIUS - trailHalfWidth, HALO_RADIUS + trailHalfWidth,
                TimeHaloColors.scale(_palette.haloTrail, intensity));

            startX = endX;
            startY = endY;
        }

        // A subtle head dot, centered exactly on the bright trail.
        dc.setColor(TimeHaloColors.scale(_palette.haloTrail, brightness), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX + startX * HALO_RADIUS, _centerY + startY * HALO_RADIUS, pixelSize(0.009f));
    }

    private function drawHaloSector(dc as Dc, startX as Float, startY as Float,
                                    endX as Float, endY as Float, inner as Float,
                                    outer as Float, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [_centerX + startX * inner, _centerY + startY * inner],
            [_centerX + startX * outer, _centerY + startY * outer],
            [_centerX + endX * outer, _centerY + endY * outer],
            [_centerX + endX * inner, _centerY + endY * inner]
        ]);
    }

    private function drawTicks(dc as Dc, sweep as Float, elapsed as Number,
                               brightness as Float) as Void {
        if (elapsed < SWEEP_START_MS) {
            return;
        }
        for (var tick = 0; tick < 12; tick += 1) {
            var revealAngle = (tick % 6) * 30.0f;
            var reveal = (sweep - revealAngle) / 5.0f;
            if (reveal <= 0.0f) {
                continue;
            }
            if (reveal > 1.0f) {
                reveal = 1.0f;
            }
            var major = tick % 3 == 0;
            var angle = tick * 30.0f;
            dc.setPenWidth(pixelSize(major ? 0.012f : 0.006f));
            dc.setColor(TimeHaloColors.scale(major ? _palette.majorTick : _palette.minorTick,
                                   brightness * reveal), Graphics.COLOR_TRANSPARENT);
            dc.drawLine(pointX(angle, major ? 0.910f : 0.925f),
                        pointY(angle, major ? 0.910f : 0.925f),
                        pointX(angle, 0.970f), pointY(angle, 0.970f));
        }
    }

    private function drawHands(dc as Dc, hours as Number, minutes as Number,
                               brightness as Float) as Void {
        var hourAngle = (hours % 12 + minutes / 60.0f) * 30.0f;
        var minuteAngle = minutes * 6.0f;

        drawHand(dc, hourAngle, 0.580f, 0.022f, _palette.hourHand, brightness);
        drawHand(dc, minuteAngle, 0.820f, 0.014f, _palette.minuteHand, brightness);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX, _centerY, pixelSize(0.025f));
        dc.setColor(TimeHaloColors.scale(_palette.hourHand, brightness), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX, _centerY, pixelSize(0.015f));
    }

    private function drawHand(dc as Dc, angle as Float, length as Float,
                              width as Float, color as Number, brightness as Float) as Void {
        var x = pointX(angle, length);
        var y = pointY(angle, length);
        var pen = pixelSize(width);
        dc.setColor(TimeHaloColors.scale(color, brightness), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen);
        dc.drawLine(_centerX, _centerY, x, y);
    }

    // Clock angles increase clockwise from 12 o'clock.
    private function pointX(angle as Float, radius as Float) as Float {
        return _centerX + Math.sin(angle * Math.PI / 180.0f) * _radius * radius;
    }

    private function pointY(angle as Float, radius as Float) as Float {
        return _centerY - Math.cos(angle * Math.PI / 180.0f) * _radius * radius;
    }

    private function pixelSize(ratio as Float) as Number {
        var pixels = (_radius * ratio + 0.5f).toNumber();
        return pixels > 0 ? pixels : 1;
    }

    private function progressBetween(elapsed as Number, start as Number, end as Number) as Float {
        if (elapsed <= start) {
            return 0.0f;
        }
        if (elapsed >= end) {
            return 1.0f;
        }
        return (elapsed - start).toFloat() / (end - start);
    }
}
