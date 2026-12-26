---
id: 27
status: doing
priority: High
blocked_by: []
tags: [tier-b, loop, neutronics]
---

# Run the Fig. II-7 "as printed" starting state through the loop model

The planar burnup tilt fitted to INSAG-7 Fig. II-7 as printed (`U4_BURNMAP=pl2p8_0p4`, re-valved deck
`…pc193dcb…_bpl2p8_0p4`) puts 62 % of the t = 0 power in the right half (left share 0.381). At fixed pressure
it gives Kv ~5 at 7–37× (Ref. [28]: 5.5 at ~30×) and a 254× peak at 4.91 s. Whether the right drum then
rises faster than the left after AZ-5, as DREG records (R 80.1 against L 74.0 kgf/cm² at +7 s), is a test
of the figure's orientation that the fixed-pressure model cannot make.

**Sources:** PROGRESS (49); `sources/derived/insag7_fig_II7_lattice.csv`, `sources/derived/a8_pchan_cB_pl2p8_0p4.txt`.

## Acceptance Criteria
- Loop run (τ 3 s, V 296 m³, Qg 34 MW) from the tilted deck's own pre-run to 7 s, with `B4_CLAMP=1` if T-FUEL passes 2000 K (an upper estimate after it).
- Left/right drum pressures and pump flows at +5…+7 s compared with DREG and with the base loop case.
- Peak, energy, hottest bundle, Kv against the base loop case; result recorded in this card's narrative.

## Narrative
- 2026-11-08: Opened from PROGRESS (49) "Next (1)". The rotated orientation already matches the model's untilted field (r 0.885), so this run is the other branch of the orientation question. (by @assistant)
- 2026-12-25: #28 closed by owner decision: Fig. II-7 is taken **as printed**. This run is therefore no longer one branch of an orientation question but the candidate nominal: the tilted start replaces the untilted one as nominal when this card reports, and the untilted deck stays as a B5 bracket. The left/right drum comparison is kept as a check of the assumption (the post-AZ-5 record is a check, not a selection; and after #29 its absolute levels are not a target). (by @assistant)
- 2026-12-25: **Launched** on spark2 (the GB10, `~/code/RBMK`, on `main`; machine idle, 117 GB available). Status `doing`.
  - Command, from `tierb/RBMKCore.jl`: `JULIA_CUDA_HARD_MEMORY_LIMIT=8GiB B4_TH=loop DRUM_TAU=3 B4_VST=296 B4_QG=34 B4_CLAMP=1 ~/.juliaup/bin/julia --project=. -t 5 test/b4_coupled.jl <stem> ~/code/RBMK/tierb/xs/<stem>_tbd0 700 0.01`, stem `rbmk_unit4_a7_acco668_pc193dcb_dev_axf527ca_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_bpl2p8_0p4`.
  - PID 3426184 (`setsid nohup`), log `~/rbmk_logs/card27_tilt_loop.log` on spark2. Expected 4-6 h plus the loop pre-run if it is not cached. It checkpoints every 50 steps; resume with `B4_RESUME=1` and the same environment.
  - Done when the process has exited and `b4_trace_dt0.01_loop_h1.2_v296_q34_tau3_cl.txt` in the dump directory reaches t = 7.00 s (or the log ends in an error: then record the time and message here and on #30).
  - To report: peak P/P0 and time, E(7 s), hottest bundle (cal/g) and the failure-criterion masses from `b4_fuel_*`, Kv at ~30x and at peak from `b4_shape_*`, left/right drum pressures and pump flows at +5, +6, +7 s from `b4_loop_*`, each beside the base loop case (`…pc99b7f3…_cB4af83e_tbd0`, same tau/V/Qg: 80.0x at 5.90 s, 106 cal/g) and DREG (R 80.1 / L 74.0 kgf/cm2 at +7 s).
  - **Caveat:** this deck predates #44, so it carries the old (Leningrad-2) rod types. It answers the card as written and is comparable with the base loop case, but the nominal is now the Fig. 11 deck (`…_rt9f0a8f`). The tilted start on Fig. 11 types is card #48. (by @assistant)
