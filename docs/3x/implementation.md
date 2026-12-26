# 3X frame generation

`WINMAC_METALFX_FG_FACTOR=3` makes two frames between every two rendered ones. Off unless set. Apple family 10 only,
measured on an M5 Pro only.

```bash
WINMAC_METALFX_FG_FACTOR=3 WINMAC_FRAME_RATE=30 tools/macos/repro-native.sh "/path/to/<the game's executable>.exe"
```

**Off again:** leave the variable out, or set it to `2`. During play, F10 → Frame generation → off stops it at once.
A frame-rate limit saved in the F10 menu wins over `WINMAC_FRAME_RATE`: set it to 30 there.

It needs `WINMAC_METALFX_FG_PROJECT=1` and `WINMAC_METALFX_FG_SETTLE=1` (both the launchers' defaults) and the Metal 4
presenter. Without one of them the switch does nothing and 2X runs.

## The model

Let `v` be a pixel's motion from the current frame to the previous one, and `B` how much of the interval lies between
the made frame and the current one; `T = 1 - B`. The first made frame has `B = 2/3`, the second `B = 1/3`, 2X `B = 1/2`.

- A surface seen at `p` in the current frame is at `p + B v` in the made one. So a made pixel `u` is sampled at
  `u - B v` in the current frame and at `u + T v` in the previous one.
- Motion is taken as linear in time. A camera's turn is not linear on the screen: the known deviation at half time `b`
  is carried on as a parabola through both ends, `4 B T b`, and `-4 T (1 + T) b` for motion continued from the frame
  before. Far scenery is turned by the exact part of the angle, `tan(part x atan(tan(angle/2)))`.
- Where both frames show the same thing they are mixed `T : B`, so a light that fades does so in time. Where they do not,
  the choice between them is made as before: from motion, depth, light and flow, none of which depends on the time.
- With `B = 1/2` every formula is the one that was there. The settle test prints the same numbers as before the change.

`FGProjectParams.shift` is `B - 1/2`; 0, which the field held before, is the middle.

The flow search, light, vignette, scene check and camera fit are done once a frame. Only landing (projection, flow
field) and the settle step run twice.

## Presenting (`tools/metal/bridge/fg-triple.h`)

A `CAMetalLayer` has three drawables at most, and one is on the screen, so a frame cannot hold all of its three. The
three pictures are drawn into one of two sets of textures. A thread of its own waits on the CPU until they are done,
takes the drawables one by one, copies, and presents each at a set time (`presentDrawable:atTime:`).

- `fg-triple-clock.h` sets the times: a third of the smoothed frame time apart. A late frame moves the clock back at
  once; an early one keeps the cadence, and the wait shrinks by a thirtieth each frame.
- Two sets, so two frames are under way at most. The title's presenting thread waits for a free set, as it otherwise
  waits for a drawable, and never for the screen.
- A set is used again only after the GPU has copied its last picture.
- A made frame that is a whole step late is left out. The real one never is.
- After a cut, a reset or a frame the settle step refuses, one frame is made (or none), and the interval is split so.
- Frame generation switched off: what is under way is shown first, then the ordinary way goes on.

## Reading a run

`WINMAC_PACE_32=1` logs Metal's own time for every frame shown. `tools/macos/fg-cadence.py <log>` reads it.
