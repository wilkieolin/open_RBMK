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
