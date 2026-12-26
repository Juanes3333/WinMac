# Known limits of 3X

- **Apple family 10 only; measured on one M5 Pro.** Untested on other chips and on external displays.
- **Uneven steps.** 90 a second does not fit the display's 4.17 ms steps (`performance.md`).
- **More latency than 2X**, by 11 to 19 ms in the runs here.
- **Smears on the road under the car at speed.** Road that the car hid in one frame and that has left the picture in the next is
  in neither. The middle frame shows the same, so 3X did not bring it, but it shows it twice per frame.
- **Two frames only where the settle step runs.** After a cut or a reset there is one or none.
- **Real frames can be lost around long hitches** (3 of 1756 in the stress run, none in the ordinary ones).
- **HDR and ray-traced lighting were not tried** with 3X.
- The sustained run lasted 17 minutes, not 30.
