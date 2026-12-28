---
id: 50
status: done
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
- 2026-12-26: **Fig. 15 re-read; `LOOP_PSPEED` added (off = byte-identical); TH-only pre-run with it: the total drop is about reproduced (−15.5 / −15.2 % against DREG −12.0 / −13.7 %), but only because the run-down pumps stall (0.08 / 0.21 ·10³ m³/h at 01:23:40 against DREG 5.6–6.0), so the per-pump split is not reproduced.** Worked in worktree `~/code/RBMK-c50` (branch `card-50`) on spark2, deck `…pc193dcb…_cB4af83e_bpl2p8_0p4` (the tilted start of #27).
  - **Second reading of [ACC] Fig. 15** (`sources/accidont/picture215.JPG`, md5 69628328…, read from the image, zoomed): the printed values agree with #32's reading. n_гцн (MCP-13) 0.75 at D, 0.6 at E; n_тг 1.0 at B, 0.95 at C, 0.8 at E; B→C 6.6 s, C→D 35.4 s (osc. 1) / 35.6 s (osc. 2), D→E 5.85 / 5.7 s, the "36 сек (по ДРЕГ)" arrow from B to *. Pixel scale of osc. 1: B→C 100 px = 6.6 s, B→* 540 px = 35.6 s, C→D 536 px = 35.4 s (0.066 s/px), so * is AZ-5 and D is 6.0–6.3 s after it. Clock mapping unchanged (INFERRED): B = 01:23:04.0 (t = 0), C = 6.6 s, AZ-5 = 36.0 s, D = 42.0 s = 01:23:46.0 (INSAG-7 Table I-1: 01:23:46 / 46.5), E = 47.85 s ([ACC]: power lost 01:23:51–52).
  - New from the image: the n_гцн start value, not printed, comes out as 1.00 when osc. 2's own scale is set by the two printed points (y 303 px at D = 0.75, 318 px at E = 0.6, so 100 px per unit; the trace lies at 278 px from A to C). The trace is flat from A to C (within 1 px) and straight from C to D. The redraw is not to scale everywhere: osc. 1's n_тг gives 60 px/unit between B and C but 102 px/unit between B and E. So the shape is a check, not a source. It gives 0.792 at AZ-5 (flat to C, then linear), against 0.786 for the card's linear-from-B nominal.
  - **Table** `sources/derived/acc_fig15_rundown_speed.csv` (registered in `sources/README.md`). Piecewise-linear knots (t s after 01:23:04 : a), each ending 0.75 at 42.0 s and 0.6 at 47.85 s:
    - `nom`: 1.0 at 0. This is the card's nominal: 0.786 at AZ-5, 0.724 at +7 s.
    - `trace`: 1.0 held to 6.6 s, the redrawn trace's shape: 0.792 at AZ-5.
    - `lo`: 0.77 at 36 s. ASSUMPTION bracket: TG-8's speed at AZ-5, 0.843 (linear from 0.95 at C to 0.8 at E), less the motor slip at D (0.821 − 0.75 = 0.071).
    - `hi`: 0.84 at 36 s. ASSUMPTION bracket: the motor at TG-8's speed, zero slip.
    - ASSUMPTION: all four run-down pumps (MCPs 13, 14, 23, 24, the model's pumps 3 and 4 in each half) follow MCP-13. The second pair's 0.5 s later disconnection is not represented. After D the trace to E is used as is (free coastdown on the record).
  - **Code** (`tierb/RBMKCore.jl/test/`). `pump_speed.jl` is new: `fig15_speed(variant)` and `pspeed_key`. In `b4_coupled.jl`, `LOOP_PSPEED=nom|trace|lo|hi` drives pumps 3 and 4 through `rundown(tabs)` before and after AZ-5. The output tag gains `_ps<variant>`, and the pre-run cache key gains the table's and `pump_speed.jl`'s contents (empty when unset). `b3b_loop_core.jl` does the same through `speedfrac`, tag `_ps<variant>`. `src/Loop.jl` and `test/loop_setup.jl` are untouched, because they are in the pre-run key. `loop_step!` already takes a prescribed speed in rad/s.
  - **Off = byte-identical.** I ran a 30-step loop run (`B4_TH=loop DRUM_TAU=3 B4_VST=296 B4_QG=34 B4_CLAMP=1`, dt 0.01) with the code at e146113 (`~/rbmk_logs/c50_byte_before.log`) and again with the change and the option unset (`c50_byte_after.log`). `cmp` finds all six outputs identical: `b4_trace_*` (md5 b52b848b…), `b4_loop_*` (5c2de4dc…), `b4_fuel_*`, `b4_fuelhot_*`, `b4_shape_*` and the empty 30-step `b4_pw_*`. Copies are in `<dump>/bytecheck_before/` and `bytecheck_after/`. The pre-run cache key is unchanged: the "before" run computed `b4_loop_prerun_d0be54e7ff35.jls`, and the "after" run loaded it from cache under the same key.
    - Note: the main tree's cached pre-run for this deck (`…da5e3a535e40.jls`, #27) no longer matches the code at e146113. The key covers `src/*.jl`, and #30 changed them since. Its end state is the same to the printed digits (pd 66.173 / 69.351, W 5932 / 5938).
  - **TH-only pre-run** (`b3b_loop_core.jl … 1.2 296 34 0.5`, `DRUM_TAU=3`, full core). Outputs are `<dump>/b3b_loop_core_h1.2_v296_q34_dt0.5_tau3{,_psnom}.csv` and the logs `~/rbmk_logs/c50_b3b_{infer,psnom}.log`. The table below is from `tools/c50_flowdrop.py`. DREG is interpolated as the model does it, so its drop reads −12.0 / −13.7 % here, against PROGRESS (43)'s −12.3 / −13.5 %.

    | 01:23:04 → 01:23:40 | `infer_rundown` (a(36 s) = 0.978) | **`LOOP_PSPEED=nom`** (0.786) | DREG |
    |---|---|---|---|
    | drum L / R, kgf/cm² | 66.17 / 69.35 | **66.09 / 69.27** | 66.11 / 70.04 |
    | half flow Σ4, L (10³ m³/h) | 28.51 (−1.2 %) | **24.41 (−15.5 %)** | 25.40 (−12.0 %) |
    | half flow Σ4, R | 28.75 (−1.1 %) | **24.66 (−15.2 %)** | 25.10 (−13.7 %) |
    | W at AZ-5, L / R (kg/s; 6049 / 6074 at 0) | 5932 / 5938 | **5081 / 5097** | |
    | grid pumps 1, 2 at end, L / R | 7.70 / 7.76 each | **12.12 / 12.12 each** | 7.01, 6.79 / 7.46, 6.44 |
    | run-down pumps 3, 4 at end, L / R | 6.55 / 6.62 each | **0.08 / 0.21 each** | 5.95, 5.65 / 5.63, 5.58 |
    | Σ4 at 12 s / 24 s, L | 28.73 / 28.62 | 27.70 / 26.26 | 27.47 / 27.48 |
    | drum level change at end, L / R | +20 / +21 mm | +21 / +22 mm | |

  - **Reading.**
    - The total drop is reproduced to within 2–3.5 points with no circuit parameter changed. It overshoots both halves, which is consistent with #32's sketch (−14.7 % at hsh 1.2, a 0.79).
    - The drums are unchanged, about 0.08 kgf/cm² lower; the drop does not affect them.
    - The mechanism is wrong against the record. At hsh 1.2 the run-down pumps' shut-off head at a 0.786 is 1.2 × 0.618 = 0.74 of rated. The two grid pumps alone hold the header there at 12.1 ·10³ m³/h each, at the upper end of INSAG-7 p. 17's 5500–12000 m³/h. So pumps 3 and 4 run down to zero flow (the model's pumps cannot reverse: `pump_flow` ≥ 0, i.e. check valves). This contradicts DREG (5.6–6.0 on all four run-down pumps at 01:23:39–45), INSAG-7 p. 77 printed (Ref. [31]: "both the pumps being run down and those not being run down maintained a steady water supply") and DREG's note at 01:23:43 and :45 that every MCP's flow was normal.
    - The per-pump split DREG shows (grid flat, run-down ~0.78 of initial) is therefore **not reproduced**; it is worse than with `infer_rundown`. #32's reading that the split is impossible on one common header at this speed with any monotone head curve stands. Nothing was fitted.
    - The hsh bracket (1.5) and the `lo` / `hi` speeds are running; see the next entry. (by @assistant)
- 2026-12-26: **Brackets of the TH-only pre-run, run as checks with nothing chosen from them. The total drop stays in DREG's range across the speed bracket and hsh 1.2–1.5. The per-pump split is reproduced in none of them.** Same deck and settings as the entry above (`DRUM_TAU=3`, V 296 m³, Qg 34 MW, dt 0.5 s). Outputs are `<dump>/b3b_loop_core_h{1.2,1.5}_v296_q34_dt0.5_tau3_ps{hi,nom}.csv`, logs `~/rbmk_logs/c50_b3b_{pshi,psnom_h1.5,pslo}.log`. Each row is 01:23:40 against 01:23:04; flows are in 10³ m³/h, L / R.

  | case | a(AZ-5) | Σ4 drop L / R | grid pump (each) | run-down pump (each) | drum pd L / R |
  |---|---|---|---|---|---|
  | `infer_rundown`, hsh 1.2 | 0.978 | −1.2 / −1.1 % | 7.70 / 7.76 | 6.55 / 6.62 | 66.17 / 69.35 |
  | `hi`, hsh 1.2 | 0.84 | −10.4 / −10.3 % | 10.84 / 10.86 | 2.09 / 2.19 | 66.11 / 69.29 |
  | **`nom`, hsh 1.2** | 0.786 | **−15.5 / −15.2 %** | 12.12 / 12.12 | 0.08 / 0.21 (stalled) | 66.09 / 69.27 |
  | `nom`, hsh 1.5 | 0.786 | −12.6 / −12.5 % | 9.22 / 9.25 | 3.39 / 3.48 | 66.10 / 69.28 |
  | DREG | | −12.0 / −13.7 % | 7.01, 6.79 / 7.46, 6.44 | 5.95, 5.65 / 5.63, 5.58 | 66.11 / 70.04 |

  - **`lo` (0.77) was not completed.** I stopped it by PID at t = 11.5 s to free CPU for the AZ-5 run and another worker's coupled run. To that point it gave Σ4 −4.2 / −4.0 %, with run-down pumps at 4.95 / 5.03 and grid pumps at 8.88 / 8.92. It runs below `nom`'s speed throughout, so it would stall earlier.
  - **The total drop is a robust result of the recorded speed.** Every Fig. 15 case gives −10 to −16 %, against DREG's −12 / −14 % and INSAG-7's 10–15 %; `infer_rundown` gives −1 %. The drum pressures move by less than 0.1 kgf/cm² across all cases, so the run-down speed does not set them.
  - **The split is wrong in every case.** The grid pumps rise to 9–12 ·10³ m³/h where DREG has them flat at 6.4–7.5, and the run-down pumps fall to 0–3.5 where DREG has 5.6–6.0. At hsh 1.2 the `nom` speed stalls the run-down pumps outright. That contradicts DREG, the 01:23:43 / :45 "flows through each MCP normal" notes and Ref. [31] via INSAG-7 p. 77 printed. The steeper curve, hsh 1.5, avoids the stall and happens to give the closest total, but #32 already said the split cannot be met on one header with any monotone curve. hsh stays the 1.1–1.5 ASSUMPTION bracket and is not chosen from this.
  - **Numerics.** The hsh 1.5 run logged 142 `loop_step!: header closure not converged` warnings, with residuals at the tolerance itself: |f1| 0.004–0.0065 kg/s against tol·W ≈ 0.005, and dph 7.7–10.5 Pa against 1e-6·ph ≈ 7.5 Pa. I cannot tell from the log when they occurred, because stderr is flushed at exit. The other runs logged none.
  - **For the acceptance criterion "if the drop is reproduced".** The total is reproduced, but by a mechanism the per-pump record and the sources contradict. So this entry does **not** retire `LOOP_WREC`. The prescribed speed and `LOOP_WREC` are two boundary conditions that each match the total and neither matches the split. That is the owner's call. (by @assistant)
- 2026-12-26: **Loop AZ-5 run with `LOOP_PSPEED=nom` on the tilted deck reached t = 7.00 s. Peak 107.24 P0 at 5.58 s (#27: 94.41 at 5.51 s), E(7 s) 39.32 GJ (#27: 37.53, +4.8 %).** I launched it with `setsid nohup` (PID 373320, log `~/rbmk_logs/c50_az5_psnom.log`) using `JULIA_CUDA_HARD_MEMORY_LIMIT=8GiB B4_TH=loop DRUM_TAU=3 B4_VST=296 B4_QG=34 B4_CLAMP=1 LOOP_PSPEED=nom … -t 5 test/b4_coupled.jl <stem> <dump> 700 0.01`. It exited cleanly with 0 loose steps and no header-closure warnings.
  - Its pre-run was computed fresh, `b4_loop_prerun_<key with pspeed>.jls`, in 6981 s. The new t = 0 eigenpair was k0 1.032366 (infer case 1.032155), with bundle powers 5.4 % rms from DONJON's (infer case 4.0 %) and D-COOL min 0.612 (infer case 0.630).
  - Files are `<dump>/b4_{trace,shape,fuel,fuelhot,loop}_dt0.01_loop_h1.2_v296_q34_tau3_psnom_cl.txt` and `b4_pw_…_psnom_cl.bin`, written 18:26, where `<dump>` = `~/code/RBMK-c50/tierb/xs/…pc193dcb…_bpl2p8_0p4_tbd0` on spark2. Results are not in the main tree. T-FUEL max is 1803 K, so `B4_CLAMP` never acted.

  | | #27 (`infer_rundown`) | **`LOOP_PSPEED=nom`** | DREG |
  |---|---|---|---|
  | peak P/P0 (t), trace | 94.41 (5.51 s) | **107.24 (5.58 s)** | |
  | E(7 s) | 37.53 GJ | **39.32 GJ** | |
  | first 30× (t), Kv | 4.37 s, 5.14 | 4.48 s, 5.21 | Ref. [28]: 5.5 at ~30× |
  | Kv at peak (Kr, Kz) | 4.40 (1.67, 2.59) | 4.32 (1.65, 2.58) | |
  | max Eadia at 7 s (channel, bundle) | 179.2 cal/g (654, 4) | 186.1 cal/g (654, 4) | |
  | m(Eadia > 60 / 100 / 160 / 240) at 7 s | 63.1 / 27.9 / 1.67 / 0 t | 66.3 / 31.4 / 3.22 / 0 t | |
  | hottest bundle-average H at 7 s | 129.4 cal/g | 133.2 cal/g | |
  | m(H > 120 / 160 cal/g) | 1.97 / 0 t | 3.84 / 0 t | |
  | hottest rod H (`b4_fuelhot_*`, #34) | (not written) | 136.5 cal/g; m(H_rod > 120) 3.98 t, > 160 0 | |
  | peak clad | 423.7 °C | 428.1 °C | |
  | drum p L / R at t = 0.01 s | 66.17 / 69.35 | 66.09 / 69.27 | 66.11 / 70.05 |
  | drum p L / R at +5 s | 67.15 / 71.26 | 66.93 / 70.94 | 67.50 / 77.22 |
  | drum p L / R at +6 s | 69.16 / 74.56 | 68.97 / 74.28 | 72.80 / 78.66 |
  | drum p L / R at +7 s | 71.45 / 77.95 | 71.49 / 78.00 | 74.00 / 80.10 |
  | pump flow W L / R at 0.01 s (kg/s) | 5932 / 5938 | 5081 / 5097 | |
  | W L / R at +5 / +6 / +7 s | 5672 / 5577; 5420 / 5378; 5418 / 5413 | 4872 / 4789; 4664 / 4644; 4689 / 4693 | |

  - **Reading.**
    - The recorded run-down speed starts AZ-5 with about 14 % less loop flow and slightly more void. That makes the excursion 13.6 % higher in peak and 4.8 % higher in energy, with the peak 0.07 s later.
    - The hot spot (channel 654, bundle 4) and Kv are unchanged within 2 %.
    - The drum pressures, and the right-over-left split #27 used to check the tilt (R − L 6.51 at +7 s against #27's 6.50 and DREG's 6.10), are unchanged. So the drums do not discriminate between the two pump boundary conditions.
    - The post-AZ-5 flow falls further than in #27: −8 % from AZ-5 to +7 s, against −9 % in #27 measured from its higher start. Relative to 01:23:04 it is down −22.5 % at +7 s, against #27's −10.4 % and INSAG-7's ~−40 % (a check, #29).
    - This run carries the same caveat as the pre-run. It is driven by a speed history whose hsh-1.2 pumps stall the run-down pumps (≈0 flow at AZ-5; after AZ-5 the speed falls further, 0.786 → 0.724). It is a B5 bracket of the pump boundary condition, not a new nominal.
  - **Against the acceptance criteria.**
    - Fig. 15 re-read: done.
    - Option with off = byte-identical and pre-run key unchanged: done.
    - Pre-run against DREG beside `infer_rundown`: done. Total reproduced; per-pump split **not** reproduced.
    - One loop AZ-5 run: done, compared with `infer_rundown` (#27). A `LOOP_WREC=1` run exists only on the untilted base deck (`…pc99b7f3…_cB4af83e_tbd0`: 85.35 P0 at 6.02 s, 31.02 GJ, against that deck's `infer_rundown` 79.96 P0 at 5.90 s, 31.39 GJ). It is not on the tilted deck, so there is no like-for-like third column.
    - `LOOP_WREC` is **not** retired: the split is unexplained under both boundary conditions. Left for the owner. Status stays `doing` pending that decision. (by @assistant)
- 2026-12-27 (review): Branch merged to `main`. The driver diff was read (option off adds nothing to the pre-run key; `src/` untouched); the numbers are the worker's and were not rerun. Reading: Fig. 15's speed and the model's pump curve cannot both hold. At hsh 1.2 the prescribed speed stalls pumps 3 and 4 (0.08 / 0.21 against DREG's 5.6–6.0 thousand m³/h each), which the record contradicts; the inferred speed (0.978) keeps the per-pump flows but gives −1.2 % against the recorded −12 / −14 %. So the nominal stays `infer_rundown`, `LOOP_PSPEED=nom` becomes a B5 bracket on the pump boundary condition (effect on the tilted deck: peak 94.4 → 107.2 P0, E(7 s) 37.5 → 39.3 GJ, mass above 120 cal/g 1.97 → 3.84 t), and `LOOP_WREC` is kept. Not done: the `lo` variant; a homologous pump curve at reduced speed (the hsh bracket 1.1–1.5 is the only handle, and hsh 1.5 logged 142 header-closure warnings). Left in `doing` for the owner's decision on whether to close as a bracket. (by @assistant)
- 2026-12-28 (owner decision): Closed as a bracket. The nominal keeps `infer_rundown`; `LOOP_PSPEED` (`nom` 0.786, range `lo` 0.77 – `hi` 0.84 at AZ-5) is a B5 input, ASSUMPTION that all four run-down pumps follow MCP-13. No pump-curve model is built; the per-pump split in DREG stays an unexplained check. (by @assistant)
