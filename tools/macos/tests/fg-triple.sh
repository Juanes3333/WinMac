#!/bin/sh
# WINMAC_METALFX_FG_FACTOR=3 without a display and without title files: the clock its three pictures go by, and the
# projection at one and two thirds of the way against pictures computed for those times.
set -eu
cd "$(dirname "$0")/../../.."
tmp=$(mktemp -d "${TMPDIR:-/tmp}/winmac-triple.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
clang -std=c11 -Wall -Werror -I. -x c -o "$tmp/clock" - <<'C'
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include "tools/metal/bridge/fg-triple-clock.h"
#define NEAR(a, b) (fabs((a) - (b)) < 1e-9)
int main(void) {
    const double dt = 1 / 30.0;
    double due[3], last = 0;
    FG3Clock c = {0};
    // Even frames: evenly spaced, in order, and no delay beyond the lead.
    for (int n = 0; n < 300; n++) {
        double ready = 100 + n * dt;
        fg3_plan(&c, ready, dt, 3, due);
        assert(NEAR(due[0], ready + FG3_LEAD) && NEAR(due[1] - due[0], dt / 3) && NEAR(due[2] - due[1], dt / 3));
        assert(!last || NEAR(due[0] - last, dt / 3));
        last = due[2];
    }
    // Frames that come up to 3 ms early or late: never before they are ready, always in order, the wait bounded, and no
    // step further from a third of the frame than the lateness itself.
    srand(7);
    c = (FG3Clock){0}; last = 0;
    for (int n = 0; n < 3000; n++) {
        double ready = 200 + n * dt + 0.006 * ((double)rand() / RAND_MAX - 0.5);
        fg3_plan(&c, ready, dt, 3, due);
        assert(due[0] >= ready + FG3_LEAD - 1e-9 && due[0] - ready < FG3_LEAD + 0.010);
        assert(!last || (due[0] > last && fabs(due[0] - last - dt / 3) < 0.0061));
        last = due[2];
    }
    // A hitch of 200 ms: the clock moves back, and the delay is not kept.
    fg3_plan(&c, 400, dt, 3, due); fg3_plan(&c, 400.2, dt, 3, due);
    assert(NEAR(due[0], 400.2 + FG3_LEAD));
    // A frame time that halves at once (60 a second after 30): the wait goes back towards the slack within four seconds.
    c = (FG3Clock){0};
    fg3_plan(&c, 500, dt, 3, due);
    for (int n = 1; n < 240; n++) { fg3_plan(&c, 500 + n / 60.0, 1 / 60.0, 3, due); assert(due[2] - due[0] < 1 / 60.0); }
    assert(due[0] - (500 + 239 / 60.0) < FG3_LEAD + FG3_SLACK + 0.002);
    // Far ahead (the title's clock stood still): afresh. One made picture, or none, spread over the frame as well.
    c = (FG3Clock){.next = 900};
    fg3_plan(&c, 600, dt, 2, due);
    assert(NEAR(due[0], 600 + FG3_LEAD) && NEAR(due[1] - due[0], dt / 2));
    fg3_plan(&c, 600 + dt, dt, 1, due);
    assert(NEAR(due[0], 600 + dt + FG3_LEAD) && NEAR(c.next, due[0] + dt));
    // Frame times no title has do not stretch a frame over seconds.
    c = (FG3Clock){0}; fg3_plan(&c, 1, 9, 3, due); assert(due[2] < 1.2);
    c = (FG3Clock){0}; fg3_plan(&c, 1, NAN, 3, due); assert(isfinite(due[2]) && due[2] < 1.1);
    assert(!fg3_stale(1.0, 1.0, dt, 3) && !fg3_stale(1.010, 1.0, dt, 3) && fg3_stale(1.012, 1.0, dt, 3));
    puts("clock passed");
}
C
"$tmp/clock"
# Two pictures between two real ones have to reach the presenter by the switch alone, and one stays the default.
grep -q 'fg3_on() && mfx_fg_enabled' tools/macos/metal-bridge.sh
grep -q 'dst2 ? 1.0f / 6.0f : 0.0f' tools/metal/bridge/mtl4-fx.h
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 26 ]; then echo 'FG factor 3: clock only (macOS 26 or newer for the rest)'; exit 0; fi
pids=
for shape in ADAPTIVE BALANCED; do for third in 1 2; do
    (
        /usr/bin/clang -O3 -Wall -Wextra -Werror -fobjc-arc "-D$shape" "-DTHIRD=$third" -mmacosx-version-min=26.0 \
            -framework Metal -framework MetalFX -framework Foundation tools/metal/fg-projection/probe.m -o "$tmp/$shape$third"
        MTL_DEBUG_LAYER=1 "$tmp/$shape$third" 0 > "$tmp/$shape$third.log" 2>&1 || { cat "$tmp/$shape$third.log" >&2; exit 1; }
    ) & pids="$pids $!"
done; done
for pid in $pids; do wait "$pid"; done
grep -h 'case=[16] rev=1 method=motion' "$tmp"/*.log
echo 'FG factor 3 checks passed'
