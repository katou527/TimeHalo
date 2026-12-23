import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

class TimeHaloDial {
    // Timing follows the reference GIF, excluding its final hold and loop reset.
    const LIGHT_APPEAR_MS = 80;
    const SWEEP_START_MS = 120;
    const SWEEP_END_MS = 1200;
    const HANDS_APPEAR_MS = 800;
    const LIGHT_FADE_START_MS = 1240;
    static const ANIMATION_DURATION_MS = 1640;

    const HALO_RADIUS = 0.970f;
    const HALO_TAIL_DEGREES = 60.0f;
    const HALO_SEGMENTS = 16;
    const MAJOR_TICK_COLOR = 0x00EAF5;
    const MINOR_TICK_COLOR = 0x00B0BE;
    const HOUR_COLOR = 0x9CF5F8;
    const MINUTE_COLOR = 0x00DDEA;
    const SLEEP_BRIGHTNESS = 0.22f;

    private var _centerX as Float;
    private var _centerY as Float;
    private var _radius as Float;

    function initialize(width as Number, height as Number) {
        _centerX = width / 2.0f;
        _centerY = height / 2.0f;
        _radius = (width < height ? width : height) / 2.0f;
    }

    function draw(dc as Dc, elapsed as Number, hours as Number,
                  minutes as Number, highPower as Boolean) as Void {
        var sweepProgress = progressBetween(elapsed, SWEEP_START_MS, SWEEP_END_MS);
        // Gradually accelerate and decelerate over a half-turn.
        var sweep = 180.0f * sweepProgress * sweepProgress * (3.0f - 2.0f * sweepProgress);
        var brightness = highPower ? 1.0f : SLEEP_BRIGHTNESS;

        if (elapsed < ANIMATION_DURATION_MS && highPower) {
            var lightBrightness = progressBetween(elapsed, LIGHT_APPEAR_MS, SWEEP_START_MS) *
                (1.0f - progressBetween(elapsed, LIGHT_FADE_START_MS, ANIMATION_DURATION_MS));
            if (lightBrightness > 0.0f) {
                drawHalo(dc, sweep, sweep, lightBrightness);
                drawHalo(dc, sweep + 180.0f, sweep, lightBrightness);
            }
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
        return scaleColor(MINUTE_COLOR, brightness);
    }

    private function drawHalo(dc as Dc, headAngle as Float, sweep as Float, brightness as Float) as Void {
        var tail = sweep < HALO_TAIL_DEGREES ? sweep : HALO_TAIL_DEGREES;
        var x = pointX(headAngle, HALO_RADIUS);
        var y = pointY(headAngle, HALO_RADIUS);

        // Paint the soft glow first so the bright edge joins the light head.
        for (var ring = 6; ring >= 1; ring -= 1) {
            var intensity = 1.0f - ring / 7.0f;
            dc.setColor(scaleColor(0x00727D, brightness * intensity * intensity), Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, pixelSize(0.017f + ring * 0.0033f));
        }

        if (tail >= 1.0f) {
            // Layer three radial bands, darkening towards the trailing end.
            // Angles are Garmin's CCW degrees from 3 o'clock.
            drawHaloBand(dc, headAngle, tail, brightness, HALO_RADIUS, 0.052f, 0x00313A);
            drawHaloFill(dc, headAngle, tail, brightness);
            drawHaloBand(dc, headAngle, tail, brightness, HALO_RADIUS, 0.012f, 0x9AF4F8);
        }

        dc.setColor(scaleColor(0xB2FAFF, brightness), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, pixelSize(0.017f));
    }

    private function drawHaloFill(dc as Dc, headAngle as Float, tail as Float,
                                  brightness as Float) as Void {
        // Fill the sector to the bright outer trail explicitly. A small overlap
        // prevents a gap from arc rasterization and coordinate rounding.
        var inner = HALO_RADIUS - 0.112f;
        var outer = HALO_RADIUS + 0.009f;
        var step = tail / HALO_SEGMENTS;
        for (var i = HALO_SEGMENTS - 1; i >= 0; i -= 1) {
            var start = headAngle - (i + 1) * step;
            var end = headAngle - i * step;
            var remaining = 1.0f - (i + 0.5f) / HALO_SEGMENTS;
            dc.setColor(scaleColor(0x005D68, brightness * remaining * remaining),
                        Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([
                [pointX(start, inner), pointY(start, inner)],
                [pointX(start, outer), pointY(start, outer)],
                [pointX(end, outer), pointY(end, outer)],
                [pointX(end, inner), pointY(end, inner)]
            ]);
        }
    }

    private function drawHaloBand(dc as Dc, headAngle as Float, tail as Float,
                                  brightness as Float, radius as Float,
                                  width as Float, color as Number) as Void {
        dc.setPenWidth(pixelSize(width));
        for (var i = HALO_SEGMENTS - 1; i >= 0; i -= 1) {
            var start = headAngle - (i + 1) * tail / HALO_SEGMENTS;
            var end = headAngle - i * tail / HALO_SEGMENTS;
            var startDegree = arcDegree(start);
            var endDegree = arcDegree(end);
            if (startDegree != endDegree) {
                var remaining = 1.0f - (i + 0.5f) / HALO_SEGMENTS;
                dc.setColor(scaleColor(color, brightness * remaining * remaining), Graphics.COLOR_TRANSPARENT);
                dc.drawArc(_centerX, _centerY, _radius * radius,
                           Graphics.ARC_CLOCKWISE, startDegree, endDegree);
            }
        }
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
            dc.setColor(scaleColor(major ? MAJOR_TICK_COLOR : MINOR_TICK_COLOR,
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

        drawHand(dc, hourAngle, 0.535f, 0.022f, HOUR_COLOR, brightness);
        drawHand(dc, minuteAngle, 0.820f, 0.014f, MINUTE_COLOR, brightness);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX, _centerY, pixelSize(0.025f));
        dc.setColor(scaleColor(HOUR_COLOR, brightness), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX, _centerY, pixelSize(0.015f));
    }

    private function drawHand(dc as Dc, angle as Float, length as Float,
                              width as Float, color as Number, brightness as Float) as Void {
        var x = pointX(angle, length);
        var y = pointY(angle, length);
        var pen = pixelSize(width);
        dc.setColor(scaleColor(color, brightness), Graphics.COLOR_TRANSPARENT);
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

    private function arcDegree(angle as Float) as Number {
        return ((450.0f - angle).toNumber()) % 360;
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

    private function scaleColor(color as Number, brightness as Float) as Number {
        var r = (((color >> 16) & 0xFF) * brightness).toNumber();
        var g = (((color >> 8) & 0xFF) * brightness).toNumber();
        var b = ((color & 0xFF) * brightness).toNumber();
        return (r << 16) | (g << 8) | b;
    }
}
