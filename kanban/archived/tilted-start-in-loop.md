---
id: 27
status: done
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
- 2026-12-26: **Result. The loop run reached t = 7.00 s, exited cleanly (PID 3426184, `~/rbmk_logs/card27_tilt_loop.log`), with 0 loose steps and no resume.** Stem `…pc193dcb…_cB4af83e_bpl2p8_0p4`. Files in its `_tbd0/`: `b4_{trace,shape,fuel,loop}_dt0.01_loop_h1.2_v296_q34_tau3_cl.txt`, all written 2026-12-26 07:14 (after the deck). The base loop case is `…pc99b7f3…_cB4af83e_tbd0/b4_*_loop_h1.2_v296_q34_tau3.txt` (same τ 3 s, V 296 m³, Qg 34 MW; no clamp, not needed). T-FUEL max is 1771 K in the tilted run and 1566 K in the base, so `B4_CLAMP=1` never acted and the two are directly comparable.

  | | base loop (untilted) | tilted, as printed | DREG |
  |---|---|---|---|
  | peak P/P0 (t) | 79.96 (5.90 s) | **94.41 (5.51 s)** | |
  | E(7 s) | 31.39 GJ | **37.53 GJ** (+20 %) | |
  | Kv at peak (Kr, Kz) | 3.87 (1.46, 2.65) | **4.40** (1.67, 2.59) | |
  | Kv at first 30× (t) | 3.99 (4.79 s) | **5.14** (4.37 s); 4.36 at 30× falling (6.96 s) | Ref. [28]: 5.5 at ~30× |
  | max Eadia (channel, bundle) | 127.5 cal/g (1225, 4) | **179.2 cal/g** (654, 4) | |
  | hottest bundle-average enthalpy | 106.2 cal/g | **129.4 cal/g** | |
  | m(Eadia > 60 / 100 / 160 / 240) | 53.6 / 15.0 / 0 / 0 t | 63.1 / 27.9 / 1.67 / 0 t | |
  | m(H > 120 / 160 cal/g), clad > 700 °C, dry | 0 / 0 / 0 / 0 | 1.97 t / 0 / 0 / 0 | |
  | peak clad | 399.6 °C | 423.7 °C | |
  | drum p L / R at t = 0.01 s | 67.31 / 68.19 | 66.17 / 69.35 | 66.11 / 70.05 |
  | drum p L / R at +5 s | 68.43 / 69.26 | 67.15 / 71.26 | 67.50 / 77.22 |
  | drum p L / R at +6 s | 70.20 / 70.98 | 69.16 / 74.56 | 72.80 / 78.66 |
  | drum p L / R at +7 s | 72.93 / 73.58 | **71.45 / 77.95** | **74.00 / 80.10** |
  | pump flow W L / R at +5 s (kg/s) | 5716 / 5748 | 5672 / 5577 | |
  | pump flow W L / R at +6 s | 5465 / 5503 | 5420 / 5378 | |
  | pump flow W L / R at +7 s | 5420 / 5459 | 5418 / 5413 | |

  (Pressures in kgf/cm², `pd` from `b4_loop_*`; DREG is the column printed beside them in the same file.)
  - **Left/right check of the as-printed assumption: the tilt gives DREG's sign and about its size.**
    - At +7 s, R − L is 6.50 (tilted) against 0.65 (base) and 6.10 (DREG).
    - From t = 0.01 s to +7 s the right drum rises 8.60 and the left 5.28 in the tilted run. DREG's rises are 10.05 (R) and 7.89 (L); the base gives 5.39 (R) and 5.62 (L).
    - So the tilted start makes the right side rise faster, as recorded; the untilted one does not.
    - Both runs under-predict the absolute rise, by about 1.5–2.6 kgf/cm² by +7 s and more at +5 s, where DREG's R jumps to 77.2. That is the unexplained post-AZ-5 level (#29, closed: a check, not a target).
    - The left/right pump flows stay within 2 % of each other in both runs.
  - **For the nominal.** The tilt raises the excursion by +18 % in peak and +20 % in energy. It brings the peak 0.39 s earlier and moves the hottest channel from 1225 to 654. It lifts Kv at 30× from 4.0 to 5.1, against Ref. [28]'s 5.5. It puts the first mass past 120 cal/g (1.97 t) and past Eadia 160 (1.67 t).
  - Per the 2026-12-25 entry, this deck becomes the candidate nominal, but on the old (Leningrad-2) rod types. The Fig. 11 version is #48. The untilted base stays as the B5 bracket.
  - Acceptance criteria are met; ready to close when #48 takes over the nominal. (by @assistant)
- 2026-12-26 (review): Trace spot-checked (peak 94.41 P0 at 5.51 s, 37.53 GJ at 7 s, 0 loose steps); the rest of the entry above is the worker's reading and was not recomputed. The as-printed tilt reproduces the recorded right-over-left drum split (6.50 against 6.10 kgf/cm2) that the untilted start does not (0.65): it becomes the nominal start. The deck still has the old rod types; the nominal proper is #48, now unblocked. Fuel on this run is reported on bundle and Eadia bases only (it predates `b4_fuelhot_*`, #34). Closed. (by @assistant)
