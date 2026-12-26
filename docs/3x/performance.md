# Performance

M5 Pro (16-core GPU, 24 GB), macOS 27.3, built-in display, mains power. The scene and settings of `baseline.md`. One run
per column, so differences of a few percent say nothing.

| | 2X window | 3X window | 2X full screen | 3X full screen |
|---|---|---|---|---|
| Rendered a second | 30.00 | 30.00 | 30.00 | 30.00 |
| Presented a second | 60.00 | 90.00 | 60.01 | 90.01 |
| GPU per rendered frame | 23.8 ms | 25.8 ms | 23.6 ms | 25.6 ms |
| GPU making frames, p50 / p95 | 1.69 / 2.00 | 2.80 / 3.60 | 1.69 / 2.00 | 2.77 / 3.50 |
| Time between pictures, p50 / p95 / p99 | 16.7 / 16.7 / 16.7 | 8.3 / 16.7 / 16.7 | 12.5 / 25.0 / 29.2 | 12.5 / 12.5 / 16.7 |
| Frame time p99 | 36.8 ms | 37.2 ms | 36.5 ms | 37.5 ms |
| Real frame, end of present() to screen, p50 / p95 | 40.4 / 43.1 | 51.4 / 60.1 | 19.8 / 24.2 | 38.9 / 57.2 |
| GPU errors | 0 | 0 | 0 | 0 |

- **Latency.** 3X shows the real frame about 11 ms later than 2X in a window and 19 ms later in full screen. This is the
  presenting part only; time from a key or a stick to the screen was not measured.
- **Pacing.** 90 a second is 11.1 ms, which this display cannot do: it moves in steps of 4.17 ms. macOS chooses between
  8.3 / 12.5 ms and 8.3 / 16.7 ms patterns, and the choice changed between runs of the same settings.
- **`FG3_LEAD`.** 2 ms left 5.0% of the gaps in full screen at 16.7 ms or more, 6 ms 1.0%, for about 5 ms more latency.
- **Memory.** Metal's own count stayed between 11.56 and 11.64 GB over 17 minutes of 3X, with no upward trend. The two
  sets hold six pictures of the window's size (about 131 MB at 3024x1898 by calculation).
