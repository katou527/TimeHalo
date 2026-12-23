import Toybox.Lang;
import Toybox.Math;

// The detail rows use the short dimension, matching TimeMotes' proportions.
class TimeHaloLayout {
    var side as Number;
    var centerX as Float;
    var centerY as Float;
    var weatherY as Float;
    var dateY as Float;
    var statusY as Float;
    var detailsWidth as Float;
    var dateHeight as Float;
    var statusHeight as Float;
    var statusDotRadius as Number;

    function initialize(width as Number, height as Number) {
        side = width < height ? width : height;
        centerX = width / 2.0f;
        centerY = height / 2.0f;
        weatherY = centerY - side * 0.305f;
        dateY = centerY - side * 0.19f;
        statusY = centerY + side * 0.17f;
        detailsWidth = side * 0.64f;
        dateHeight = side * 0.080f;
        statusHeight = side * 0.075f;
        var baseStatusDotRadius = (side * 0.80f / 34.0f * 0.25f).toNumber() + 1;
        statusDotRadius = 2 * (baseStatusDotRadius < 2 ? 2 : baseStatusDotRadius);
    }

    function statusRowY(row as Number) as Float {
        return statusY + row * side * 0.13f;
    }

    function statusColumnOffset() as Float {
        return side * 0.185f;
    }

    function statusItemMaxWidth(row as Number, count as Number) as Float {
        // Leave space for the outer hour marks, including at the lower row.
        var radius = side * 0.48f - 2.0f;
        var bottom = statusRowY(row) - centerY + statusHeight / 2.0f;
        var safeHalfWidth = Math.sqrt(radius * radius - bottom * bottom).toFloat();
        if (count == 1) {
            return 2 * safeHalfWidth;
        }
        var columnOffset = statusColumnOffset();
        var outsideSpace = safeHalfWidth - columnOffset;
        var insideSpace = columnOffset - side * 0.015f;
        return 2 * (outsideSpace < insideSpace ? outsideSpace : insideSpace);
    }

    function statusItemLeft(count as Number, column as Number, width as Number) as Number {
        var center = centerX;
        if (count == 2) {
            var columnOffset = statusColumnOffset();
            center += column == 0 ? -columnOffset : columnOffset;
        }
        return (center - width / 2.0f + 0.5f).toNumber();
    }
}
