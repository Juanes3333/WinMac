# 3X frame generation: report

**Result.** On an M5 Pro, 30 rendered frames a second are shown as 90, with two different made frames in each interval, in
a window and in full screen, without GPU errors. It is off unless asked for. The 30-minute run asked for was
stopped at 17 minutes, and some planned tests do not exist (`testing.md`).

1. **What changed.** Projection, settle step and flow field take the made frame's time; a presenter of its own shows three pictures.
2. **Files.** `tools/metal/fg-projection/projected.h`, `tools/metal/bridge/{fg-settle-source,fg-settle,mtl4-fx,fg-triple,fg-triple-clock}.h`,
   `tools/macos/metal-bridge.sh`, the tests, `tools/macos/fg-cadence.py`, `tools/metal/fg-pacing/probe.m`.
3. **Architecture.** `architecture.md`.
4. **Model.** `implementation.md`, "The model".
5. **Build.** The bridge and the engine build without errors.
6. **Automated tests, 7. pictures.** `testing.md`.
8. **2X against 3X, 9. GPU time, 10. memory, 11. presentation times.** `performance.md`.
12. **Limits.** `known-limitations.md`.
13. **Turn on.** `WINMAC_METALFX_FG_FACTOR=3 WINMAC_FRAME_RATE=30` in front of the launcher.
14. **Turn off.** Leave it out, or set it to `2`.
15. **Reproduce.** `tools/macos/benchmark.py scene <scene file> --exe <the game's executable> --rays 0 --frame-rate 30 --framegen
    --env WINMAC_METALFX_FG_FACTOR=3 --env WINMAC_PACE_32=1`, then `tools/macos/fg-cadence.py <the run's log.txt> --from 0 --to 60`.
