# 3X baseline

## Presentation cadence probe (not the game)

Measured on Apple M5 Pro only (family 10), macOS 27.3 (the system, not the game), built-in display (refresh interval 8.33 to 41.67 ms,
update granularity 4.17 ms), on battery, 1920x1080 cleared drawables, 360 presents asked at 90 per second,
the first 30 left out. Source: `tools/metal/fg-pacing/probe.m`
(build: `clang -fobjc-arc probe.m -framework Cocoa -framework Metal -framework QuartzCore`).

| Window | Method | Mean rate | Intervals seen (ms) |
|---|---|---|---|
| titled window | present at time | 89.9 | 8.33 (219), 16.67 (110) |
| titled window | after minimum duration | 59.9 | 16.67 (328), 25 (1) |
| titled window | present when due | 90.1 | 8.33 (220), 16.67 (109) |
| borderless, covering the screen | present at time | 89.9 | 8.33 (109), 12.5 (220) |
| borderless, covering the screen | after minimum duration | 79.8 | 8.33 (47), 12.5 (235), 16.67 (46), 25 (1) |
| borderless, covering the screen | present when due | 89.9 | 8.33 (219), 16.67 (110) |

Native full screen gave no usable result: the window was reported not visible.

Reading: 11.11 ms is not a multiple of 4.17 ms, and no run held it. The most even 90 per second seen was 8.33 and
12.5 ms intervals (present at time, borderless). The game's own window has not been measured.

## Game baseline

Not yet measured.
