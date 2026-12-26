---
id: 50
status: todo
priority: High
blocked_by: []
tags: [tier-b, loop, th]
---

# Prescribe the run-down pumps' speed from accidont Fig. 15 and retest the recorded flow drop

#32's search found the run-down pumps' speed on record: [ACC] Fig. 15 (`sources/accidont/picture215.JPG`,
redrawn TG-8 run-down oscillograms) prints MCP-13 motor speed 0.75 at the pump disconnection and 0.6 at
lamp-out, with the intervals between events. Mapped to the clock (an inference checked against INSAG-7 p. 65
and [ACC]) this gives about **0.79 (0.77-0.84) of nominal speed at AZ-5**, where the model's `infer_rundown`
(speeds inferred from DREG flows through the head curve) gives 0.978. A hand sketch with the model's head curve
gives a total flow drop of -9 to -16 % at the recorded speed for any hsh 1.1-2.0, against DREG's -12.3 / -13.5 %
and the model's -1 %. If a loop run confirms it, the unsourced x1.82 / x1.94 leg loss behind `LOOP_WREC` is
not needed, and the pre-AZ-5 state of every loop run changes.

**Sources:** `sources/derived/flow_drop_search.md` (#32); `tierb/RBMKCore.jl/src/Loop.jl` (pumps, `loop_step!`
takes a speed), `test/loop_setup.jl` (`infer_rundown`), `test/b3b_loop_core.jl`, `test/b4_coupled.jl` (`rundown`).

## Acceptance Criteria
- Fig. 15's printed values and intervals re-read from the image by a second reading (the first was one worker's), and the clock mapping stated with its checks.
- A prescribed-speed option for the run-down pumps (off = byte-identical: the 30-step loop trace and the pre-run cache key unchanged), nominal linear 1.0 at 01:23:04 to 0.75 at 01:23:46.0, bracket 0.77-0.84 at AZ-5.
- The TH-only pre-run 01:23:04 to 01:23:40 (`b3b_loop_core.jl`) with it: total and per-half flow drop, drum pressures and per-pump flows against DREG, beside the `infer_rundown` case. The per-pump split DREG shows (grid pumps flat, run-down pumps at ~0.76) is reported as reproduced or not; it is not fitted.
- If the drop is reproduced: one loop AZ-5 run from the nominal with it, compared with the `infer_rundown` and `LOOP_WREC=1` cases; `LOOP_WREC` then retired to a bracket. If not: the negative recorded here with the numbers.

## Narrative
- 2026-12-25: Opened from #32's result. The -12/-14 % flow drop had no mechanism in the model since PROGRESS (43); the worker's reading is that the deficit came from inferring pump speed from the flows, not from a missing loss. That reading rests on a hand sketch and one reading of a redrawn figure, so this card tests it in the loop model. Does not need DONJON. (by @assistant)
