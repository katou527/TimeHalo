import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;

module TimeHaloStatus {
    enum { STEPS, HEART_RATE, NOTIFICATIONS, BATTERY }

    function rowsForSelection(steps as Boolean, heartRate as Boolean,
                              notifications as Boolean, battery as Boolean) as Array<Array<Number>> {
        var items = [] as Array<Number>;
        if (steps) { items.add(STEPS); }
        if (heartRate) { items.add(HEART_RATE); }
        if (notifications) { items.add(NOTIFICATIONS); }
        if (battery) { items.add(BATTERY); }
        if (items.size() > 2) {
            var secondRow = [items[2]];
            if (items.size() == 4) {
                secondRow.add(items[3]);
            }
            return [[items[0], items[1]], secondRow];
        }
        return items.size() == 0 ? [] : [items];
    }

    function batteryPercent(value as Float) as Number {
        var percent = Math.round(value).toNumber();
        if (percent < 0) {
            return 0;
        }
        if (percent > 100) {
            return 100;
        }
        return percent;
    }

    function validHeartRate(rate as Number?) as Boolean {
        return rate != null && rate > 0 && rate != ActivityMonitor.INVALID_HR_SAMPLE;
    }

    function metricText(value as Number?) as String {
        return value == null || value < 0 ? "--" : value.format("%d");
    }
}

class TimeHaloStatusDisplay {
    private var _heartRateMinute as Number = -1;
    private var _recentHeartRate as Number? = null;

    function draw(dc as Dc, layout as TimeHaloLayout, color as Number,
                  hasNotifications as Boolean, font as Graphics.FontType, rows as Array<Array<Number>>) as Void {
        if (rows.size() == 0) {
            return;
        }
        var metricSize = (layout.side * 0.056f).toNumber();
        var envelopeWidth = (layout.side * 0.080f).toNumber();
        var badgeOverhang = hasNotifications ? Math.round(layout.statusDotRadius * 2.0f / 3.0f).toNumber() : 0;
        var batteryWidth = (layout.side * 0.085f).toNumber() + (layout.side * 0.008f).toNumber();
        var iconWidths = [metricSize, metricSize, envelopeWidth + badgeOverhang, batteryWidth];
        var textGap = (layout.side * 0.018f).toNumber();
        var penWidth = (layout.side * 0.0045f).toNumber();
        dc.setPenWidth(penWidth > 0 ? penWidth : 1);

        for (var rowIndex = 0; rowIndex < rows.size(); rowIndex += 1) {
            var row = rows[rowIndex];
            var labels = [] as Array<String>;
            var percent = 0;
            for (var i = 0; i < row.size(); i += 1) {
                switch (row[i]) {
                    case TimeHaloStatus.STEPS:
                        labels.add(TimeHaloStatus.metricText(ActivityMonitor.getInfo().steps));
                        break;
                    case TimeHaloStatus.HEART_RATE:
                        labels.add(TimeHaloStatus.metricText(heartRate()));
                        break;
                    case TimeHaloStatus.BATTERY:
                        percent = TimeHaloStatus.batteryPercent(System.getSystemStats().battery);
                        labels.add(percent + "%");
                        break;
                    default:
                        labels.add("");
                        break;
                }
            }

            var y = layout.statusRowY(rowIndex).toNumber();
            var maxWidth = layout.statusItemMaxWidth(rowIndex, row.size());
            for (var i = 0; i < row.size(); i += 1) {
                var item = row[i];
                var label = labels[i];
                var itemFont = font;
                var iconWidth = iconWidths[item];
                var width = iconWidth;
                if (label.length() > 0) {
                    var labelStart = iconWidth + textGap;
                    width = labelStart + dc.getTextWidthInPixels(label, itemFont).toNumber();
                    if (width > maxWidth) {
                        itemFont = TimeHaloText.fitFont(dc, label, maxWidth - labelStart, layout.statusHeight);
                        width = labelStart + dc.getTextWidthInPixels(label, itemFont).toNumber();
                    }
                }
                var x = layout.statusItemLeft(row.size(), i, width);
                switch (item) {
                    case TimeHaloStatus.STEPS:
                        drawSteps(dc, x, y, metricSize);
                        break;
                    case TimeHaloStatus.HEART_RATE:
                        drawHeart(dc, x, y, metricSize);
                        break;
                    case TimeHaloStatus.NOTIFICATIONS:
                        drawNotifications(dc, layout, x, y, color, badgeOverhang);
                        break;
                    case TimeHaloStatus.BATTERY:
                        drawBattery(dc, layout, x, y, percent);
                        break;
                }
                if (label.length() > 0) {
                    dc.drawText(x + iconWidth + textGap, y, itemFont, label,
                        Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
                }
            }
        }
        dc.setPenWidth(1);
    }

    private function heartRate() as Number? {
        var rate = Activity.getActivityInfo().currentHeartRate;
        if (TimeHaloStatus.validHeartRate(rate)) {
            return rate;
        }
        var minute = Time.now().value() / 60;
        if (_heartRateMinute != minute) {
            _heartRateMinute = minute;
            _recentHeartRate = null;
            if (ActivityMonitor has :getHeartRateHistory) {
                var sample = ActivityMonitor.getHeartRateHistory(new Time.Duration(5 * 60), true).next();
                if (sample != null && TimeHaloStatus.validHeartRate(sample.heartRate)) {
                    _recentHeartRate = sample.heartRate;
                }
            }
        }
        return _recentHeartRate;
    }

    private function drawSteps(dc as Dc, x as Number, y as Number, size as Number) as Void {
        var s = size / 24.0f;
        dc.fillRoundedRectangle(x + 3 * s, y - 10 * s, 7 * s, 11 * s, 3 * s);
        dc.fillCircle(x + 6.5f * s, y + 4.5f * s, 2.5f * s);
        dc.fillRoundedRectangle(x + 14 * s, y - 6 * s, 7 * s, 11 * s, 3 * s);
        dc.fillCircle(x + 17.5f * s, y + 8.5f * s, 2.5f * s);
    }

    private function drawHeart(dc as Dc, x as Number, y as Number, size as Number) as Void {
        var s = size / 24.0f;
        dc.fillCircle(x + 7 * s, y - 4 * s, 5 * s);
        dc.fillCircle(x + 17 * s, y - 4 * s, 5 * s);
        dc.fillPolygon([[x + 2 * s, y - 3 * s], [x + 22 * s, y - 3 * s], [x + 12 * s, y + 10 * s]]);
    }

    private function drawNotifications(dc as Dc, layout as TimeHaloLayout, x as Number, y as Number,
                                       color as Number, badgeOverhang as Number) as Void {
        var width = (layout.side * 0.080f).toNumber();
        var height = (layout.side * 0.055f).toNumber();
        var top = y - height / 2;
        dc.drawRoundedRectangle(x, top, width, height, 2);
        dc.drawLine(x + 2, top + 2, x + width / 2, top + height * 0.58f);
        dc.drawLine(x + width / 2, top + height * 0.58f, x + width - 2, top + 2);
        if (badgeOverhang > 0) {
            var badgeRadius = layout.statusDotRadius;
            // Put the center just inside the corner so roughly half the badge overlaps.
            var badgeInset = badgeRadius - badgeOverhang;
            var badgeX = x + width - badgeInset;
            var badgeY = top + badgeInset;
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
            dc.fillCircle(badgeX, badgeY, badgeRadius + 1);
            dc.setColor(color, Graphics.COLOR_BLACK);
            dc.fillCircle(badgeX, badgeY, badgeRadius);
        }
    }

    private function drawBattery(dc as Dc, layout as TimeHaloLayout, x as Number, y as Number, percent as Number) as Void {
        var width = (layout.side * 0.085f).toNumber();
        var height = (layout.side * 0.042f).toNumber();
        var terminal = (layout.side * 0.008f).toNumber();
        var top = y - height / 2;
        var penWidth = (layout.side * 0.0045f).toNumber();
        penWidth = penWidth > 0 ? penWidth : 1;
        dc.drawRoundedRectangle(x, top, width, height, penWidth * 2);
        dc.fillRectangle(x + width, y - height / 4, terminal, height / 2);
        var inset = penWidth + 2;
        var fillWidth = ((width - inset * 2) * percent / 100.0f).toNumber();
        if (fillWidth > 0 && height > inset * 2) {
            dc.fillRectangle(x + inset, top + inset, fillWidth, height - inset * 2);
        }
    }
}
