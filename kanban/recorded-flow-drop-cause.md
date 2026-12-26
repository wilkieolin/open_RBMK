---
id: 32
status: done
priority: Normal
blocked_by: []
tags: [tier-b, loop, sourcing]
---

# Find the cause of the recorded pre-AZ-5 flow drop (and the pump assumptions)

DREG has each half's pump flow falling −12/−14 % from 01:23:04 to AZ-5; the loop model gives ~−1 % for any
head curve. Imposing the record needs the leg loss ×1.82 (L) / ×1.94 (R) — a large unsourced resistance or
head loss — and still leaves the post-AZ-5 flow at −20 % against INSAG-7's ~−40 %. Related unsourced pump
inputs: the head-curve shut-off ratio hsh = 1.2 (ASSUMPTION) and the trip/coast-down times of pumps 3, 4
after AZ-5 (the DREG-fitted run-down is extrapolated).

**Sources:** PROGRESS (43), (44), (49); `test/loop_setup.jl` (infer_rundown), `src/Loop.jl` (pumps, leg).

## Acceptance Criteria
- A sourced mechanism (e.g. pump cavitation at reduced suction subcooling, head degradation, valve action) with its magnitude, or a documented negative search.
- Sourced values or brackets for hsh and the post-AZ-5 pump behaviour, entered as labelled assumptions.

## Narrative
- 2026-11-08: Opened from PROGRESS (43) and (49). (by @assistant)
- 2026-12-25: No further incident documents are expected (owner). Close this card on its second criterion: write the negative search (what was looked for, where), enter hsh (1.1-1.5) and the post-AZ-5 pump behaviour as labelled ASSUMPTION brackets for B5, and keep `LOOP_WREC=1` (the recorded flow imposed) as the alternative boundary condition. No new mechanism is to be fitted. (by @assistant)
- 2026-12-25: **Closed (no-further-documents form): the recorded flow drop has a sourced cause, the run-down pumps' speed; cavitation is negative; pump inputs bracketed.** Write-up: `sources/derived/flow_drop_search.md` (files and pages searched, quotes, B5 table).
  - [ACC] Fig. 15 (`accidont/picture215.JPG`, the redrawn TG-8 run-down oscillograms) prints the speed of MCP-13's motor as 0.75 at the pumps' disconnection (D) and TG-8's speed as 1.0 / 0.95 / 0.8 at valve closure / DBA key / lamp-out. Its intervals put D at 01:23:46.0, matching INSAG-7 p. 55 printed (pairs disconnected at 01:23:46 / 46.5) and the 01:23:51–52 loss of power in [ACC]'s chronology; [DYAT] p. 40 independently recalls 2370 rpm (0.79). Inferred run-down speed at AZ-5: 0.79 (bracket 0.77–0.84). The model's `infer_rundown` gives 0.978 (slope 6.0e-4 /s against ~6e-3 /s).
  - Crude parallel-pump sketch with the model's head curve (inferred, not a loop run): at the recorded speed the total half-loop flow falls −9 to −16 % for every hsh in 1.1–2.0, against DREG's −12.3 / −13.5 % and the "10–15 %" of INSAG-7 p. 65 printed and [DYAT] p. 30; at a = 0.978 the sketch reproduces the model's −1.1 %. So no circuit resistance needs to change; the deficit comes from inferring the speed from the flows. Residual: the DREG per-pump split (grid pumps flat, run-down pumps ~0.76 of initial) is incompatible with one common header at that speed for any monotone head curve; the sources give no flowmeter accuracy.
  - Cavitation: INSAG-7 pp. 60, 77 printed (Ref. [31]: lowest margin at 01:23:00, above the disruption threshold; pumps "maintained a steady water supply, even during the runaway"), [DYAT] p. 35, [ACC] (VNIIAES: subcooling at the MCP inlet rising during the run-down), [MOC07] p. 7. Not a cause, not a B5 dimension.
  - After AZ-5: run-down pumps on TG-8 until 01:23:46 / 46.5, then free coastdown (Fig. 15: 0.75 → 0.6 in ~5.8 s); [KARVK] p. 19 reconstructs 01:23:41.3–41.9 instead (DREG still shows ~5.5 ·10³ m³/h on them at 01:23:43 and :45, which favours INSAG); [KARVK] p. 19 also states the ДРК (pump discharge throttle valves) began closing on AZ-5 by design logic, stroke time not on disk. Grid pumps at constant speed through the 7 s window.
  - B5 brackets: run-down speed history (sourced, Fig. 15; AZ-5 value 0.77–0.84); hsh 1.2 in 1.1–1.5 (ASSUMPTION; no ЦВН-7 curve on disk; the per-pump split would favour ≥ 1.35 and excludes stalling at 1.1, recorded as a check, not a choice); disconnection 01:23:46.0 (alternative 01:23:41.3–41.9); ДРК closure off (nominal) / on with a 10–60 s stroke (ASSUMPTION); `LOOP_WREC=1` kept as the alternative boundary condition.
  - Not done here (no Julia runs in this task): a prescribed-speed option for pumps 3, 4 from Fig. 15 (`loop_step!` already takes a speed in rad/s per pump) and the 36 s TH-only pre-run with it. Suggested as a new card; if it confirms, `LOOP_WREC`'s ×1.82 / ×1.94 leg loss becomes unnecessary. (by @assistant)
