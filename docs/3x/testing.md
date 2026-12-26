# Testing

## Automated

`tools/macos/tests/fg-triple.sh` (new) and the frame generation tests that were there, all passing on an M5 Pro.

| Subject | Test |
|---|---|
| Made frames at 1/3 and 2/3, linear motion, camera pan and turn, static picture, HUD kept | `fg-triple.sh` (probe with `-DTHIRD=1` and `2`) |
| Order, spacing, late, early and dropped frames | `fg-triple.sh` (the clock, without a display) |
| Occlusion and disocclusion at the thirds, the middle unchanged | `fg-settle.sh` |
| Drawables: none taken with 3X, the ordinary way unchanged | `fg-drawable.sh` |

**No test of their own for:** symmetry in time, invalid motion vectors at the thirds, history reset with two made frames, and the two-picture Metal 4 path.
That path, order, pacing and memory were checked in the game only.

## In the game

| Run | Result |
|---|---|
| 60 s, window and full screen | 90 presented a second, two made frames for every real one but at most one, nothing out of order, no GPU errors |
| 60 s with Metal API validation | No validation messages, with 3X or with 2X |
| 60 s, frame generation switched every 211 frames and a hitch of 50 to 400 ms every 97 | Recovered each time, no GPU errors. 3 real frames of 1756 never reached the display |
| Sustained | **17 minutes of the 30 planned**, then stopped by hand: 0 GPU errors, memory flat. See below |

The sustained run was a temporary build with a longer scene: a drive of about a minute, then the city with the game's idle camera. Twice
the display showed nothing new, for 13 s and at the end, while frames went on being made. The end is when the Mac was in
use, so a covered window is the likely cause; it was not confirmed.

An earlier attempt was ended by the scene's own check after 103 s, and one validation run after 18 s because the player
missed the car. Neither had GPU errors.

## Pictures

Made frames of 21 moments were saved with `WINMAC_METALFX_FG_DUMP`. In all of them the two made frames differ from each other and from
both real ones, and lie between them in order. Three were looked at whole (getting into the car, driving in sun and in
shade), five more around the car. Night, rain, weapons, menus and cuts were not looked at.
