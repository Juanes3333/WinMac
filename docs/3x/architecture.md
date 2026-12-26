# Frame generation: how it is put together

What was there before 3X, where each part lives, and where it assumed the middle of the interval.

## The path of a frame

1. **Capture.** At the title's temporal upscale the bridge copies depth (to `R32Float`) and motion vectors and mends bad
   ones (`WINMAC_METALFX_FG_CLEAN`, `tools/macos/metal-bridge.sh`). Near, far, field of view, motion scale and the
   depth direction (reverse-Z) come with it. Motion points from a pixel to where it was in the previous frame.
2. **HUD.** The scene is kept as it was before the HUD went over it (`fg-ui-split.h`, `fg-scene.h`), so a made frame
   moves the scene and not the HUD.
3. **Making a frame** (`tools/metal/bridge/mtl4-fx.h`, `present_mtl4_body_impl`), one of:
   - the *settle* step (`fg-settle-source.h`; Apple family 10, on by default there), helped by optical flow
     (`fg-settle.h`) and by the forward projection (`tools/metal/fg-projection/projected.h`);
   - the projection alone (`wmSynthesize`);
   - MetalFX (`MTL4FXFrameInterpolator`), on other GPUs, after a cut, or where the others cannot run.
4. **Presenting.** Drawn on a display queue of its own. With 2X the made frame is presented at once and the real one
   with `presentAfterMinimumDuration`.

Metal 3 has the same path in `present()` (`metal-bridge.sh`), used when the Metal 4 presenter is off.

Synchronisation: the main queue signals an event the display queue waits for (`mtl4_xev`). The display queue signals
`mtl4_disp_ev` when a frame's presents are drawn. Textures are untracked, ordered by a fence, and resident through one
residency set. Command allocators come from a ring of 32, each guarded by a semaphore.

## Where the middle was built in

| Place | Assumption | Now |
|---|---|---|
| `MTLFXFrameInterpolator`, `MTL4FXFrameInterpolator` | The SDK (macOS 27.3) has no property for the time of the made frame | Still the middle only. Never used for two frames |
| `wmProject` | Lands each pixel at half its motion; history at half of the last motion | `backOf(a)` |
| `wmSynthesize` | Samples both frames half a motion away, mixes them evenly | Each at its own distance, weighted by time |
| `bend`, `rotateEye` | A turn's deviation and angle at half time | A parabola through both ends; the angle's own part |
| `wmSettle`, `ends` | As `wmSynthesize`, in 14 places | `B` and `T` |
| `half_time` (optical flow) | Lands blocks at half time | `back` |
| Presenting | Two drawables, one delay | `fg-triple.h` |
