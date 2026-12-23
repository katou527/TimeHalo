import Toybox.Lang;

module TimeHaloAnimation {
    const SPEED_NORMAL = 1;
    const SPEED_SLOW = 2;

    function durationForSpeed(value as Object?) as Number {
        var normalDuration = TimeHaloDial.ANIMATION_DURATION_MS;
        if (value == SPEED_SLOW) {
            return normalDuration * 8 / 5;
        }
        return normalDuration;
    }

    // Convert wall-clock elapsed time to the dial's normal-speed timeline.
    function referenceElapsed(elapsed as Number, duration as Number) as Number {
        if (elapsed <= 0) {
            return 0;
        }
        if (elapsed >= duration) {
            return TimeHaloDial.ANIMATION_DURATION_MS;
        }
        return elapsed * TimeHaloDial.ANIMATION_DURATION_MS / duration;
    }
}
