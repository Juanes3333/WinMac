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

Scene "Rush Hour, short" (60 s, on foot and then driving), 1080p Series S profile, render size balanced, rays 0, limit 30.
One run each, in a window, M5 Pro only.

| | FG off | 2X (settle, the default) |
|---|---|---|
| Rendered frames a second | 29.98 | 30.00 |
| Presented a second | 29.98 | 60.00 |
| GPU per rendered frame | 21.9 ms | 23.8 ms |
| GPU making the frame (p50 / p95) | - | 1.69 / 2.00 ms |
| Frame time p50 / p95 / p99 | 33.3 / 35.9 / 37.5 ms | 33.4 / 35.6 / 36.8 ms |
| Real frame, end of present() to screen, p50 / p95 | 19.3 / 26.6 ms | 40.4 / 43.1 ms |
| GPU errors | 0 | 0 |

**Not measured in the game:** 2X with MetalFX's own interpolator, and 2X with the projection without the settle step.
