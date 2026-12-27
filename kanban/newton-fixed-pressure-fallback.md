---
id: 30
status: todo
priority: Normal
blocked_by: []
tags: [tier-b, numerics, th]
---

# Give the fixed-pressure Newton channel path the loop path's failure fallback

`B4_TH=newton` (`col_step_newton_flux`) has no retry when a channel step fails; `Loop.loop_step!` retries
without the chord cache and then accepts the best iterate below `LOOSE` (counted). The tilted fixed-pressure
run stopped at 5.56 s on an iterate at h = −1.1e7 J/kg (THMPH convergence failure) after its peak.

**Sources:** PROGRESS (49); `tierb/RBMKCore.jl/src/Loop.jl` (loop_step!), `src/Column.jl`, `test/b4_coupled.jl`.

## Acceptance Criteria
- The newton path in `b4_coupled.jl` retries a failed channel step as the loop path does (no cache, then loose, counted and reported per step).
- With no failure, results byte-identical to before (B4 newton 30-step trace check).
- The tilted case (`…_bpl2p8_0p4`, `B4_CLAMP=1`) rerun to 7 s.

## Narrative
- 2026-11-08: Opened from PROGRESS (49) "Next (2)". (by @assistant)
- 2026-11-12: Another newton TH failure, seen in #47 member VA (`…pc09539f_dev_ax05f2bf…_cB4af83e_rt9f0a8f`, `B4_CLAMP=1`). At 6.93 s: `THMPH: CONVERGENCE FAILURE (p 6.550842e6, h -354372, t1 273.16, hsat 1.2439e6)`. A negative enthalpy reached THMPH, so a channel update produced an unphysical h before the property call. The same fallback, or a guard on h, would carry it on. (by @assistant)
- 2026-12-26: A third newton TH failure, in #47 run 2 (K + VA, `…pc72fb69_dev_ax9e9d43…_cB4af83e_rd603001ac_rt9f0a8f`, `B4_CLAMP=1`). After 6.71 s: `THMROD: CONVERGENCE FAILURE(1)` (Channel.jl:729 ← Column.jl `cell_eval` / `col_step_newton1`), with P at 27 P0 and falling and T-FUEL max 1428 K. This time it is the fuel-rod conduction solve, not THMPH; the same retry/loose fallback would cover it. Log `~/rbmk_logs/card47_run2_newton.log` on spark2. (by @assistant)
- 2026-12-26: **Fallback, guards and reruns** (branch `card-30-34`, commits 2da268e, 8dee089, d2caf62; worktree `~/code/RBMK-c30`, outputs in its `tierb/xs/<stem>_tbd0/`).
  - Code. `test/b4_coupled.jl` (newton branch): a step that throws `ColFailure` is retried without the chord cache, then with `loose = Loop.LOOSE` (1e-3). This is the loop path's sequence. `Column.Lines.col_step_newton_flux` gains `loose=`. Each step where a fallback fires gets one line in the new file `b4_newtonfb_*` (retries, loose acceptances, worst loose |r|, channels), plus a total at the end. If the fallback fails too, the step's inputs go to `b4_newton_colfail_t<t>_ch<i>.jls` and the run stops as before. `src/Column.jl` `resid!` now rejects a trial iterate before any closure sees it (it returns false, as it does outside the property range) in two cases: (a) any cell has h <= 0; (b) `cell_eval` throws a `THM*` error or a `DomainError`. Case (a) covers the old path where a reversed-flow cell read its upper neighbour's h before that h was checked. That was how h < 0 reached THMPH. `test/newton_replay.jl` replays a colfail dump offline.
  - Byte identity (off = no failure). 30-step newton runs on the nominal `…_rt9f0a8f`, old code (`runs/pre30`) against new (`runs/post30` after 2da268e, `runs/post30c` after d2caf62): `cmp` identical for b4_trace, b4_fuel, b4_shape and b4_pw (trace md5 7112155f…). The old code's 30 steps also equal the first 30 lines of the main tree's archived `b4_trace_dt0.01_newton.txt`. Over full length, with the new code at `B4_CLAMP=1`: the nominal ran to 7 s with 0 fallbacks. Its b4_trace, b4_fuel, b4_shape and b4_pw `_newton_cl` are byte-identical to the archived main-tree files (P/P0 37.29 at 7 s, E 66.757 GJ). Up to each run's archived stop, the tilted and VA outputs are byte-identical to the archived ones (to 5.56 s and 6.93 s).
  - Tilted `…pc193dcb…_bpl2p8_0p4`, newton, `B4_CLAMP=1`. **Still stops before 7 s, now at 5.58 s** (it stopped at 5.56 s before):
    - Attempt 1 (h guard only): at 5.57 s THMROD CONVERGENCE FAILURE(1), a trial iterate in the line search, not a `ColFailure`. The h guard had held.
    - Attempt 2 (+ closure guard): 5.57 s passed with **1 fallback**. Channel 535 failed with the cache and again without it, and was accepted under LOOSE at |r| 1.35e-4 (`b4_newtonfb_dt0.01_newton_cl.txt`: `5.5700 1 1 1.35e-04 535`). Then at 5.58 s channel 583 failed every stage: the loose stage hit a line-search failure at |r| 1.73e-3 (cell 27, energy row).
    - Attempt 3 reproduced attempt 2 byte for byte and wrote `b4_newton_colfail_t5.58_ch583.jls`.
  - VA `…pc09539f…_rt9f0a8f`, newton, `B4_CLAMP=1`. **Still stops before 7 s, now at 6.95 s** (it stopped at 6.93 s before):
    - Attempt 1: at 6.94 s a `DomainError` (negative base to a fractional power in `Channel.wall_coef`) on a trial iterate.
    - Attempt 2: 6.94 s passed with no fallback: the closure guard let the sub-stepping work (31 sub-steps that step). At 6.95 s channel 1125 failed every stage (loose stage at |r| 3.05e-3, cell 15, energy row).
    - Attempt 3 is identical and wrote `b4_newton_colfail_t6.95_ch1125.jls`.
  - Replay (`test/newton_replay.jl`, CPU). Neither channel is the hottest:
    - Ch 583 (tilted): 5.1 MW, eps 0.40–0.77, mass flux rising from 647 to 3229 kg/m²s up the column (expulsion). Newton stalls at |r| ≈ 2–7e-3 at every sub-step depth.
    - Ch 1125 (VA): 0.83 MW, T-FUEL 795 K, and the **top four cells reversed** (G ≈ −500 against +1773 below them). It stalls at 3e-2 – 0.16 through the sub-steps.
    - Diagnostic only, not a model setting: with loose 1e-2 both steps are accepted (ch 583 at |r| 6.9e-3, no sub-step; ch 1125 at 9.4e-3 after 15 sub-steps).
  - So the stalls are real non-convergence at a few 1e-3, not a cache artefact. Raising LOOSE would be a tuned constant and was not done.
  - Likely cause (a HYPOTHESIS, untested): the residual is non-smooth. The upwind switches (`hinflow`, `hout`, `hbin` on the sign of G) jump where a face flux crosses zero, which fits ch 1125's reversal. The drift-flux floor `max(gabs, rhol vgj)` (patch 0015) has a kink. Smoothing them would change converged results, so it needs its own byte-identity check and a decision.
  - Acceptance: criteria 1 (fallback, counted per step) and 2 (byte-identical when off) are met. Criterion 3 (tilted case to 7 s) is **not met**. The card stays open for the smoothing question; the two dumps make each attempt a minutes-long replay. (by @assistant)
- 2026-12-26 (review): Branch merged to `main` (f031f68). Open: (a) the decision on smoothing the two kinks (upwind switch at G = 0; drift-flux floor), to be tested on the two saved steps with `test/newton_replay.jl`, with an identity check or rerun of every newton result if adopted; `LOOSE` is not to be raised. (b) #47 run 2 stopped at 6.71 s on a THMROD failure of the kind 8dee089 now rejects; it ran on the old code and can be repeated. Note the loop path took the tilted deck to 7 s with 0 loose steps (#27), so the loop path is the production path and this card is not on the critical line. (by @assistant)
- 2026-12-27: A fourth failure, of a different kind: every `U4_FLOW=fig7` deck (#45, #48) stops at 0.02 s on channel 53-54 (printed flow 10 m³/h, G about 1000 kg/m²s), residual stalling at 1.7e-3 – 2.9e-2. The loop path runs the same decks to 7 s with 0 loose steps. (by @assistant)
