import Toybox.Lang;

module TimeHaloColors {
    // IDs and base colors match the TimeMotes color themes.
    const DEFAULT_COLOR = 0x00DDEB;

    function colorForTheme(value as Object?) as Number {
        if (value instanceof Number) {
            switch (value) {
                case 1: return 0xFFFFFF; // Pure White
                case 2: return 0x65E6B4; // Mint Green
                case 3: return 0xFFD780; // Warm Gold
                case 4: return 0xFF9BCB; // Sakura Pink
                case 5: return 0xB7A0FF; // Lavender
            }
        }
        return DEFAULT_COLOR;
    }

    function scale(color as Number, brightness as Float) as Number {
        var red = (((color >> 16) & 0xFF) * brightness).toNumber();
        var green = (((color >> 8) & 0xFF) * brightness).toNumber();
        var blue = ((color & 0xFF) * brightness).toNumber();
        return (red << 16) | (green << 8) | blue;
    }

    function lighten(color as Number, amount as Float) as Number {
        var red = (color >> 16) & 0xFF;
        var green = (color >> 8) & 0xFF;
        var blue = color & 0xFF;
        red = (red + (0xFF - red) * amount).toNumber();
        green = (green + (0xFF - green) * amount).toNumber();
        blue = (blue + (0xFF - blue) * amount).toNumber();
        return (red << 16) | (green << 8) | blue;
    }
}

class TimeHaloPalette {
    // Keep the individually tuned colors of the original Ice Cyan dial.
    var majorTick as Number = 0x00EAF5;
    var minorTick as Number = 0x00B0BE;
    var hourHand as Number = 0x9CF5F8;
    var minuteHand as Number = 0x00DDEA;
    var haloGlow as Number = 0x00727D;
    var haloOuter as Number = 0x00313A;
    var haloFill as Number = 0x005D68;
    var haloTrail as Number = 0x9AF4F8;
    var haloHead as Number = 0xB2FAFF;

    function initialize(color as Number) {
        if (color == TimeHaloColors.DEFAULT_COLOR) {
            return;
        }

        // Reproduce the dial's brightness hierarchy for every selected hue.
        majorTick = TimeHaloColors.lighten(color, 0.06f);
        minorTick = TimeHaloColors.scale(color, 0.80f);
        hourHand = TimeHaloColors.lighten(color, 0.62f);
        minuteHand = color;
        haloGlow = TimeHaloColors.scale(color, 0.52f);
        haloOuter = TimeHaloColors.scale(color, 0.24f);
        haloFill = TimeHaloColors.scale(color, 0.44f);
        haloTrail = TimeHaloColors.lighten(color, 0.60f);
        haloHead = TimeHaloColors.lighten(color, 0.70f);
    }
}
