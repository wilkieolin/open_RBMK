---
id: 47
status: done
priority: High
blocked_by: []
tags: [tier-a, tier-b, neutronics, rods, uq]
---

# Excursion threshold scan: which sourced brackets can move the core across the prompt-excursion line

#41 (2026-11-10) found the nominal band-B state (Fig. 11 rod types, ЛАР with displacers) is a prompt
excursion: 244.5 P0, 66.8 GJ to 7 s. The ЛАР-without-displacer sensitivity, 114 pcm less static positive
scram, is a sub-prompt rise to 10 P0 that the rods turn over. So the nominal sits ≤ ~110 pcm (≈ 0.2 β)
static above a no-excursion branch. This card runs each registered, buildable bracket **one at a time** from
the nominal through newton B4, to find which of them can switch the outcome.

Each member is a full re-conditioning, not a perturbation of the nominal:
1. the (27) Fig. II-9 axial inversion redone under the member's inputs (`tools/a8_axinvert.py`);
2. its POWER-CHAN for `U4_FLOW=prop`;
3. its band-B deck and t = 0 dump;
4. newton B4 to 7 s with `B4_CLAMP=1`.

The post-AZ-5 record is not used to weight or select members.

**Sources / inputs:** `sources/README.md` (brackets); PROGRESS (34)–(36) (gap 2 CPS worth: `U4_CPSB`; gap 3
void worth: `U4_VOIDB`); #44 (Karpan depths `sources/derived/karpan_vk_fig3_roddepth.txt`).

## Acceptance Criteria
- **Run 1 members** (from the nominal `…_rt9f0a8f` stem), each with peak P/P0 and time, E(7 s), max Eadia, failure-criterion masses, Kv at peak, and the static AZ-5 ramp peak (`tools/a8_ramp.py`):
  - **K:** Karpan depths (`U4_RODDEPTH`).
  - **VA:** void-worth bracket A (`U4_VOIDB=0`, DRAGON void worth 2.35 β against OpenMC-corrected 3.22 β).
  - **CA:** CPS-worth bracket A (`U4_CPSB=0`, DRAGON CPS worths against OpenMC-corrected).
- Each member classified as excursion or no excursion, with the static-ramp peak of each set against the 407–521 pcm interval that holds the threshold.
- **Not buildable yet**, recorded with what each needs:
  - rod speed (only 0.4 m/s is sourced; no bracket source);
  - B₄C density 1.7–2.3 and displacer graphite 1.50–1.73 g/cm³ (a CPS COMPO rebuild each);
  - the #33 TH items;
  - the sourced ~5 β void worth (#37: no construction reaches it).
- A statement for B5: which dimensions straddle the threshold, and so must be sampled densely there.

## Narrative
- 2026-11-11: Opened at the user's request after #41's ЛАР result; run 1 (K, VA, CA) launched overnight. (by @assistant)
- 2026-11-12: **Run 1 results.** Each member was refitted to Fig. II-9 and given its own POWER-CHAN, band-B deck and t = 0 dump, then run in newton B4 with `B4_CLAMP=1`. Script: session scratchpad `scan/run1.sh`. New derived files: `a8_fit_pchan_f11kv.txt`, `insag7_fig_II9_t0_axburn_fit_f11vA.txt`, `a8_fit_pchan_f11vA.txt`.

  | member | static ramp peak | peak P/P0 (t) | P > 10 P0 from | E | max Eadia | m(>100 / >160 / >240) | outcome |
  |---|---|---|---|---|---|---|---|
  | nominal `…_rt9f0a8f` | +521 pcm | 244.5 (5.15 s) | 3.38 s | 66.76 GJ (7 s) | 264 cal/g | 68.9 / 35.2 / 3.0 | excursion |
  | **K** Karpan depths `…pcae4d98…_rd603001ac_rt9f0a8f` | +485 pcm | 150.1 (5.63 s) | 3.65 s | 45.88 GJ (7 s) | 187 | 44.3 / 7.2 / 0 | excursion |
  | **VA** void bracket A `…pc09539f_dev_ax05f2bf…_cB4af83e_rt9f0a8f` | +521 pcm (by construction) | 109.3 (5.12 s) | 3.38 s | 37.91 GJ (6.93 s) | 156 | 27.9 / 0 / 0 | excursion |
  | ЛАР no displacer (#41 sensitivity) | +407 pcm | 10.05 (6.39 s) | — | 6.57 GJ (7 s) | 29 | 0 | **none** |

  - **Neither sourced bracket crosses the threshold.** Both shrink the excursion: K by −39 % in peak and −31 % in energy, VA by −55 % and −43 %. The ЛАР sensitivity, settled out of B5, is still the only input found that switches it off.
  - **The static ramp is blind to void worth.** `compo_voidB.py`'s correction is zero at and above 0.72 g/cm³, so VA's (27) refit and static ramp equal the nominal's to every digit (k 1.027323, rms 0.0192). That is by construction, not an error. VA differs only once the coolant voids: its rise matches the nominal to 3.38 s, then is damped. So "≤ ~110 pcm above the threshold" (#41, 2026-11-10) is a margin in **rod-ramp** units only. The dynamic threshold also moves with the void worth, and VA halves the peak without touching the ramp.
  - **VA stopped at 6.93 s** on a THMPH convergence failure in the newton TH: h = −354 kJ/kg, a state below 0 °C liquid. That is a solver defect, not physics; it is noted on #30. The peak (5.12 s) and the classification are unaffected.
  - **CA (`U4_CPSB=0`) is withdrawn as a member.** Gap 2 was a corrected **defect**, not a bracket: PROGRESS (35) found production DRAGON 17 % too strong on absorbers and 10 % too weak on displacers against OpenMC, the second method. The uncertainty left on f_ABS / f_DSP is not yet quantified here; it is the proper CPS-worth bracket. Tier B also refuses non-cB decks by design (`b4_coupled.jl:33`). Its static ramp is kept as a check only: +295 pcm peak (k 1.022941, refit rms 0.0194; its fit files are not kept). That agrees with PROGRESS (34): no surge before the correction.
  - **For B5:**
    - void worth (gap 3) and rod depths are continuous dimensions with large leverage on the size of the excursion (factor ~2 in peak), but within run 1 they do not decide whether it happens;
    - the remaining sourced bracket in the threshold direction is their combination;
    - the sourced ~5 β void worth lies on the other side of B and would enlarge the excursion.
  - **Next (run 2):** K + VA combined, one newton run; then the members listed as not buildable. (by @assistant)
- 2026-12-25: Review. Run 2 (K + VA combined, one newton run with `B4_CLAMP=1`) is still to do; it needs its own (27) refit, POWER-CHAN, deck and t = 0 dump as run 1 did (run 1's script was in a session scratchpad and is gone: rebuild it from this card's member table and `tools/threshold_scan_run1.sh`). It can run beside #27 (about 10 GB each; DONJON steps one at a time). After #48 the scan's members should be repeated from the new nominal only if run 2 comes within a factor ~2 of the threshold. (by @assistant)
- 2026-12-26: **Run 2 result: K + VA combined is still an excursion, at 64 P0, a quarter of the nominal.** Full re-conditioning as in run 1 (script `tools/threshold_scan_run2.sh`, log `~/rbmk_logs/card47_run2.log` on spark2; work files in `~/rbmk_logs/run2/`). The band-B generator environment was rebuilt from the stem suffixes (`U4_THM=1 U4_TH=acc U4_POUT=66.8 U4_FLOW=prop U4_DEV=1 U4_KIN=700 U4_VROD=40 U4_MOVGRP=12 U4_KINSHAPE=1,2,3,4,5,6,7 U4_KINVOID=1 U4_FRLX=0.25 U4_FLOWIT=60 U4_CYCCAP=0.1 U4_DT=0.01 U4_CPSB=1 U4_VOIDB=1 U4_RODTYPE=fig11`, `U4_DEVQ` at its default) and proved first: in a temp copy of the tree it regenerated the nominal `…pc9f6a01…_rt9f0a8f` deck and run 1's K and VA decks byte-identical (`cmp`, `.don` and `.don.access`).
  - (27) refit (`U4_CPSB=1 U4_VOIDB=0 U4_RODTYPE=fig11 U4_RODDEPTH=karpan_vk_fig3_roddepth.txt`, start `…fit_cB.txt`, rms 0.0207 → 0.0193, 24 solves, best k 1.027234): `sources/derived/insag7_fig_II9_t0_axburn_fit_f11kvvA.txt`. Its g values and its POWER-CHAN (`sources/derived/a8_fit_pchan_f11kvvA.txt`, static `rbmk_unit4_core_dev_ax9e9d43_cB4af83e_rd603001ac_rt9f0a8f`, KEFF 1.027234) are identical to K's (`…_f11kv.txt`) to every digit, as expected: the void-B correction is zero at the static state's density (run 1). **Header defect:** the fit file's header says "k 1.027189"; the script's parse took the first of several rms-0.0193 lines, not the accepted iterate (`best: k 1.027234` in `~/rbmk_logs/run2/fit.log`). The same parse in run 1 explains VA's header "k 1.027310" against the nominal's 1.027323. Label only; g is `g_best.txt`. The header was left as is, because the `_ax` digest covers the file's content.
  - Deck `rbmk_unit4_a7_acco668_pc72fb69_dev_ax9e9d43_kin700v40g12shvdfr025fi60cc01dt001_cB4af83e_rd603001ac_rt9f0a8f` (no `vB65c86e`: VA), t = 0 dump in `tierb/xs/<stem>_tbd0/`, newton B4 with `B4_CLAMP=1` (log `~/rbmk_logs/card47_run2_newton.log`).
  - Static AZ-5 ramp (`A8_USP=0`, `A8_DEPTH=karpan_vk_fig3_roddepth.txt`, `U4_VOIDB=0`; `~/rbmk_logs/run2/ramp.log`): −86.3 pcm at 10 cm, +290.2 at 80, **+484.9 at 160 cm**, +354.3 at 240, +236.9 at 280. That is K's +485 again: the ramp is blind to void worth.

  | member | static ramp peak | peak P/P0 (t) | P > 10 P0 from | E | max Eadia | m(>100 / >160 / >240) | outcome |
  |---|---|---|---|---|---|---|---|
  | **K + VA** `…pc72fb69_dev_ax9e9d43…_cB4af83e_rd603001ac_rt9f0a8f` | +485 pcm | 64.2 (5.59 s) | 3.65 s | 24.85 GJ (6.71 s) | 104 cal/g | 0.55 / 0 / 0 | excursion (smaller) |

  - Same newton files (`b4_trace/shape/fuel_dt0.01_newton_cl.txt`): Kv at peak 3.96. Hottest bundle-average enthalpy 92.2 cal/g, peak clad 373 °C. No mass is past any `b4_fuel` enthalpy criterion (≥ 120 cal/g), and none has clad > 700 °C. m(Eadia > 60) 36.3 t. T-FUEL max 1428 K: the 2000 K clamp never acted.
  - **Stopped at 6.71 s** on a solver failure, `THMROD: CONVERGENCE FAILURE(1)` (Channel.jl:729, via `col_step_newton1`), with P at 27 P0 and falling, 1.7 s after the peak. A newton run has no checkpoint, so it was not resumed. The peak, the classification and the fuel numbers are unaffected. For comparison at 6.70 s: E = 43.35 GJ (K) and 36.75 GJ (VA). Noted on #30.
  - **Classification.** By run 1's working rule (P well past 10 P0 and turned over by feedback, not by the rods) this is an excursion. It is the smallest yet: 0.26× the nominal's peak and 0.39× its energy at 6.71 s (nominal 64.37 GJ there), about 6× the ЛАР-without-displacer rise. None of these rises is prompt-critical in the strict sense. The shortest power period (from the trace: dt / Δln P) is 0.364 s for the nominal, 0.481 s for K, 0.552 s for VA, **0.655 s for K + VA**, and 0.923 s for ЛАР no-displacer (10.1 P0). So "excursion / none" is really a continuum in peak and period, and K + VA lies about two-thirds of the way from the nominal towards the no-excursion branch.
  - The two effects combine roughly multiplicatively: K × VA ≈ (150/244.5)(109/244.5) × 244.5 = 67 P0 predicted, against 64.2 observed.
  - **For B5:**
    - Neither sourced bracket, alone or together, switches the excursion off. The fuel-failure outcome does switch: K + VA puts no mass past 120 cal/g, where the nominal has 68.9 t past Eadia 100.
    - So for B5, rod depths and void worth both straddle the *fuel-failure* threshold, though not the excursion one, and must be sampled densely; their joint corner is the low end of the outcome band.
    - Per the 2026-12-25 review, run 2 is within a factor ~4 (not ~2) of the threshold in peak (64 vs 10 P0). The repeat of the scan from the #48 nominal is therefore optional and depends on how far #48 moves the nominal.
    - The sourced ~5 β void worth (#37) still lies on the large-excursion side. (by @assistant)
- 2026-12-26 (review): The table's "cal/g" and mass columns are adiabatic energy (Eadia, `b4_shape_*`), not stored enthalpy; see #34 for the nominal on the hottest-rod basis (166.6 cal/g, 34.3 / 0.95 / 0 t above 120 / 160 / 193 at 7 s). (by @assistant)
- 2026-12-26 (review, run 2): Trace spot-checked (64.24 P0 at 5.59 s; last line 6.71 s, 24.85 GJ). Carried to #41: rod depths (K) and void worth (A) do not switch the excursion off, alone or together, but the joint corner takes the fuel below 120 cal/g; they straddle the fuel-failure threshold. The fit-header k label flaw (first-lowest-rms line instead of the accepted iterate) is cosmetic and left as is, since the stems digest the file contents. (by @assistant)
- 2026-12-28: Closed. Runs 1 and 2 stand as fixed-flow (newton) results on the untilted Fig. 11 deck; they rank the brackets (ЛАР displacer, rod depths K, void worth A) and are not the nominal. The scan is not repeated from the #48 nominal: #41's loop-mode Morris screening covers the same inputs, with the axial burnup profile added as a first-rank one. (by @assistant)
