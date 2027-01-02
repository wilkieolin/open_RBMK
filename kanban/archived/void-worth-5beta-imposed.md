---
id: 51
status: done
priority: High
blocked_by: []
tags: [tier-a, tier-b, neutronics, uq]
---

# Void worth imposed at the sourced 5 β (bracket C of #37): build and run on the nominal

The nominal (#48) gives a mild excursion (50.61 P0 at 6.27 s, hottest rod 88.9 cal/g) with a full-core void
worth of 3.22 β (bracket B; A is 2.35 β). The sources give "at least 5 ß" for the accident state (GRS-121
p. 113; `sources/derived/void_worth_definitions.md`, archived card #37). Bracket C, the void dependence of the
cross sections scaled so that the full-core void worth is 5.0 β, was defined in #37 but never built.

Build it (a multiplier on the void dependence in `tools/compo_voidB.py`, a new content-addressed COMPO/stem
suffix, off = byte-identical), verify the full-core void worth it gives by the same calculation that gave
2.35 / 3.22 β, and run the nominal deck with it in loop mode.

This is an IMPOSED value, labelled ASSUMPTION: the multiplier is computed from the sourced 5 β and the model's
own void worth, not fitted to any post-AZ-5 quantity. The post-AZ-5 record stays a check.

## Acceptance
- Off: existing decks and COMPOs regenerate byte-identical.
- The built state's full-core void worth, computed (not asserted), with the multiplier and how it was derived.
- t = 0 state rescored against the pre-AZ-5 checks (the axial refit redone if the void change moves the t = 0 shape).
- Loop run to 7 s beside the nominal: peak, period, energy, drums against DREG, hottest-rod enthalpy and masses.

## Narrative
- 2026-12-28: Opened on the owner's instruction, after the nominal was adopted and found well short of fuel failure. (by @assistant)
- 2026-12-28: **Bracket C built: m = 1.535 on B's void dependence gives a full-core void worth of 2645.4 pcm = 5.001 β on the nominal family. Deck and t = 0 dump are made, and the Tier B export carries the scaling (checked against the B export). The loop run was NOT launched: `test/b4_coupled.jl` picks its cross-section file by a stem substring and would silently serve this deck the production (bracket A) export. Running it needs a one-line change to the Tier B driver, which was outside this task.** Nothing committed. m is IMPOSED: it comes from the sourced 5 β and the model's own pinned-pair worth. It is labelled ASSUMPTION, and no post-AZ-5 quantity was looked at while choosing it.
  - **What is scaled.** `compo_voidB.py` edits only `*MAC*RES` group-2 absorption (NTOT0, NG, STRD), at every COMPO point below 0.72 g/cm³ and identically at every TF and TG. The edit moves each point's two-group k∞ by a target reactivity: `δ = dB − dA` (B, `void_bracket.corrections`, relative to 0.72 at the same burnup). The new `--mult m` makes it `δ = m·dB − dA`, so the point's void reactivity becomes m × B's: B's whole ρ(γ) and its burnup dependence, scaled in amplitude.
    - Why this handle: it is the quantity the sources state (the reactivity of voiding). It keeps the edit mechanism B was gated with, and it is exactly B at m = 1.
    - What it is not: a scaling of every cross-section departure. That would drive the water number densities negative at 0.02 g/cm³ for m > 1, and it would also scale leakage and fission.
    - Diffusion and leakage changes with density stay DRAGON's. Points at and above 0.72 g/cm³ are untouched (dA = dB = 0 there), as in B. β and χ are untouched.
  - **Baseline reproduced first.** PROGRESS (31)'s 01:23 pair, re-run as it stands on disk:
    - `rbmk_unit4_a7_nvf_d002_acc_pc7e2115_dev_ax1491c6_vB65c86e` gives k 1.045577 (`~/rbmk_logs/card51/repro_d002_vB.log`). Against its existing d074 result, k 1.027292, that is **1702.3 pcm = 3.218 β** (Δρ = 1/k₀ − 1/k₁, β 0.00529). This reproduces (31).
    - **Nominal family, same method:** static A7 decks (the nominal's environment without the kinetics keys, `U4_VOIDFB=0 U4_DCA=0.74 / 0.02`):
      - `rbmk_unit4_a7_fig7_nvf_d074_acco668_f7ea89d9_dev_ax54124b_vB65c86e_cB4af83e_bpl1p7_0p8_rt9f0a8f`: k 1.031259;
      - `…nvf_d002…_vB65c86e…`: k 1.050354.
      - Worth **1762.9 pcm = 3.332 β**. The "3.22 β" quoted for the nominal is (31)'s old state; the nominal's own B worth is 3.33 β.
  - **Iteration on m** (target 5.0 β = 2645 pcm; k(0.74) is the same for all m, checked below; `~/rbmk_logs/card51/iter_m*.log`):

    | m | k(0.02) | worth |
    |---|---|---|
    | 1 (B) | 1.050354 | 1762.9 pcm = 3.332 β |
    | 1.50 (proportional guess) | 1.059533 | 2587.6 pcm = 4.892 β |
    | **1.535** (secant) | **1.060182** | **2645.4 pcm = 5.001 β** |

    - The worth is close to linear in m (the secant predicted 2645.3 pcm). It stopped at 0.001 β from target.
    - Each iterate is its own content-addressed COMPO: `5.1/Dragon/compo/_ACompoVBm1p50` (md5 b2145d6f…) and `_ACompoVBm1p535` (md5 04f75889…). Re-read check: 0 of 1728 points miss their target by > 0.05 pcm.
    - The d074 deck with C (`…nvf_d074…_vC04f758…`) gives k 1.031259, identical to B.
  - **Option and off-identity.**
    - `tools/compo_voidB.py --mult m`. Without `--mult`, and with `--mult 1`, the tool rewrites `_ACompoVB` `cmp`-identical (md5 65c86e6a…).
    - Generator: `U4_VOIDBM=<m>` (needs `U4_VOIDB=1`) stages `_ACompoVBm<m>` and keys the stem `_vC` + md5[:6] in place of `_vB65c86e` (here `_vC04f758`).
    - Off: in scratch copies (`~/rbmk_logs/card51/regen.sh`, `regen_final.log`), the nominal `.don` (md5 6432c595…) and `.don.access` (daa99d44…) regenerate `cmp`-identical twice: from HEAD's generator plus this patch alone, and from the real tree's generator, which carries the #36 worker's uncommitted edits as well.
    - On: the kinetic deck differs from the nominal in its ECHO stem line only (2 diff lines). Its `.access` stages `_ACompoVBm1p535`.
    - `tools/tierb_export_xs.py --fuel <file>`: without it the export stems are unchanged (af4c362b, 664b244a recomputed).
  - **Deck** `rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax54124b_kin700v40g12shvdfr025fi60cc01dt001_vC04f758_cB4af83e_bpl1p7_0p8_rt9f0a8f` (17:38:00).
    - t = 0 dump `tierb/xs/<stem>_tbd0/` (`tierb_kinref --dual --t0only`, 17:38:36–17:42:43; it postdates the deck, and `deck.md5` 22eeef24… matches).
  - **t = 0 state, B → C** (`~/rbmk_logs/card51/t0score.txt`):

    | t = 0 | nominal (B) | **C** |
    |---|---|---|
    | coupled k (DONJON, THM loop) | 1.031143 | 1.031170 (+2.5 pcm) |
    | coupled axial rms vs Fig. II-9; upper/lower | 0.0219; 1.407 | 0.0228; 1.412 |
    | static (device model, no THM) rms vs Fig. II-9 | 0.0193 | 0.0193 (identical shape, max diff 0.0) |
    | ДКЭв 12-string mean shape rms (string levels r) | 0.056 (0.134) | 0.055 (0.134) |
    | Fig. II-7 as printed r, rms, Kr | 0.914, 15.5 %, 1.683 | 0.914, 15.5 %, 1.688 |
    | Fig. 8 ДКЭр identity r (inner r) | 0.824 (0.457) | 0.822 (0.455) |
    | fuel nodes with D-COOL < 0.72 (the only ones C changes) | 2951 of 46 508; min 0.477 | 2953; min 0.477 |

    - The coupled shape moves up by at most 0.0033 per bundle (top bundles +0.002 to +0.003, lower half −0.001 to −0.002). This happens because C raises reactivity only where the fig7 flows boil at t = 0.
    - **No axial refit.** The (27) refit runs on the static device model (`U4_DEV=1 U4_RODS=wat`, no THM). Every fuel node there sits at DCA 0.72, where C equals B. The 0 cm static solve with `U4_VOIDBM=1.535` reproduces the nominal family's k 1.027393 and its axial shape exactly, so the nominal's axial file is kept.
  - **Static AZ-5 ramp** (`a8_ramp.py 0 160`, `A8_USP=0`, with C; `~/rbmk_logs/card51/ramp_C.log`): k 1.027393 → 1.032572, **+501.6 pcm** at 160 cm. This is identical to the nominal family (#48 R2), for the same reason: the static model has no voids.
  - **Export check** (`tools/tierb_export_xs.py run --vb --cb --fuel _ACompoVBm1p535` → `tierb/xs/tierb_xs_08a6a656{,.h5}`; `~/rbmk_logs/card51/xs_check.py`, `xs_check.txt`). k∞ was rebuilt from each export's two-group tables.
    - At DCA 0.72 and 0.80, every per-mixture array is bit-identical to the B export `tierb_xs_af4c362b`.
    - At all 1296 nodes below 0.72: |ρ_C − (ρ_B + 0.535·dB)| ≤ 1.03 pcm.
    - At TF 900 / TG 750, C/B void reactivity is 1.532–1.536. Examples: 10 MWd/kg, 0.02 g/cm³: 1280.3 → 1963.1 pcm; 15 MWd/kg: 2257.8 → 3463.5 pcm.
    - Tables interpolated between nodes, near 10.9 MWd/kg: 0.74 g/cm³ gives k 1.096830 in both. 0.40 gives 547.3 → 832.8 pcm (×1.52), and 0.02 gives 1280.3 → 1963.1 (×1.533).
  - **Loop run: not launched, and why.**
    - `tierb/RBMKCore.jl/test/b4_coupled.jl:39` reads `xsf = … occursin("vB65c86e", stem) ? "tierb_xs_af4c362b.h5" : "tierb_xs_664b244a.h5"`.
    - For the `_vC04f758` stem it would load the production (bracket A) fuel export without warning. Renaming the stem to contain `vB65c86e` would load B instead.
    - The run needs a driver change. It was not made: Tier B source is not to be edited here.
    - The proposed change is in `~/rbmk_logs/card51/b4_coupled_xsf.diff` (not applied). It adds `occursin("vC04f758", stem) ? "tierb_xs_08a6a656.h5"`. Every existing stem resolves as before.
    - With it applied, launch as #48 did: `JULIA_CUDA_HARD_MEMORY_LIMIT=8GiB B4_TH=loop DRUM_TAU=3 B4_VST=296 B4_QG=34 B4_CLAMP=1 julia --project=. -t 5 test/b4_coupled.jl <stem> <abs>/tierb/xs/<stem>_tbd0 700 0.01`.
    - The peak, energy, drums and fuel enthalpy of bracket C are therefore **not known yet**.
  - Files:
    - modified: `tools/compo_voidB.py` (`--mult`), `decks/Donjon/data/gen_rbmk_unit4.py` (`U4_VOIDBM`, two additive hunks), `tools/tierb_export_xs.py` (`--fuel`), this card;
    - gitignored products: `5.1/Dragon/compo/_ACompoVBm1p50`, `_ACompoVBm1p535`; decks `rbmk_unit4_a7_fig7_nvf_d0{74,02}_…_{vB65c86e,vC04f758,vCb2145d}_…`, the C kinetic deck and its `_tbd0` deck, `tierb/xs/<C stem>_tbd0/`, `tierb/xs/tierb_xs_08a6a656{,.h5}`, the two ramp decks `rbmk_unit4_core_dev_ax54124b_vC04f758_…`;
    - scratch: `~/rbmk_logs/card51/`. (by @assistant)
- 2026-12-29: **Driver fixed, loop run done to 7 s. 5 β nearly triples the peak, and the run ends at the peak with the hottest rod at 118.6 cal/g and rising.**
  - **Driver** (commit 65af591, by the controller): `b4_coupled.jl` now takes the cross-section export from an explicit map of fuel-COMPO keys (`_vB65c86e` → `tierb_xs_af4c362b.h5`, `_vC04f758` → `tierb_xs_08a6a656.h5`, no key → `tierb_xs_664b244a.h5`) and stops on an unregistered key. Not checked by a byte-identity run; every existing stem carries `_vB65c86e`, `_vC04f758` or no key (the m = 1.5 stem `_vCb2145d` now stops, as intended). The run's log line 2 confirms `tierb_xs_08a6a656.h5`. `test/kin_cpu_bench.jl:19` still has the old ternary.
  - **Run:** stem `rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax54124b_kin700v40g12shvdfr025fi60cc01dt001_vC04f758_cB4af83e_bpl1p7_0p8_rt9f0a8f`, loop, `DRUM_TAU=3 B4_VST=296 B4_QG=34 B4_CLAMP=1`, 700 steps of 0.01 s; log `~/rbmk_logs/card51_voidC_loop.log`; outputs `b4_*_dt0.01_loop_h1.2_v296_q34_tau3_cl.*` (copies of the 7 s files in `<dump>/to7s/`). It ran all 700 steps: no failed column, no loose step, clamp never reached (TFmax 1683 K).

    | | nominal (B, 3.33 β) | C (5.00 β) |
    |---|---|---|
    | peak P/P0 | 50.61 at 6.27 s | **141.29 at 6.93 s** (139.7 at 7.00 s: the run ends on the peak) |
    | P/P0 at 3 / 4 / 5 / 6 / 6.5 / 7 s | 3.03 / 8.77 / 21.0 / 47.9 / 47.8 / 33.6 | 2.50 / 6.38 / 13.4 / 48.1 / 105.0 / 139.7 |
    | E at 5 / 6 / 7 s, GJ | 4.56 / 11.43 / 20.49 | 3.34 / 8.47 / 28.81 |
    | fastest d ln P/dt (0.2 s window) | 1.29 /s at 3.18 s (period 0.77 s) | 1.65 /s at 6.28 s (period 0.60 s) |
    | Kv, Kr, Kz at 7 s | 4.32, 1.55, 2.80 | 4.22, 1.57, 2.71 |
    | hottest rod at 7 s, cal/g (bundle) | 88.9 (86.8) | **118.6 (115.8)**, rising about 7.5 cal/g per 0.1 s |
    | fuel mass past 120 / 160 / 193 cal/g (rod basis) | 0 / 0 / 0 | 0 / 0 / 0 at 7 s |
    | Eadia max, cal/g; mass past 60 / 100 | 93.9; 23.5 t / 0 | 133.5; 48.1 t / 12.3 t |
    | T-FUEL max, K; clad max, °C | 1377; 380 | 1683; 421 |
    | drums at 7 s, kgf/cm² (DREG L 74.00, R 80.10) | L 69.44, R 73.20 | L 69.58, R 73.51 |
    | total flow at 7 s, kg/s L / R | 5619 / 5591 | 5386 / 5351 |

  - **Not prompt critical**: the fastest period is 0.60 s; the rise is a delayed-supercritical one, steeper and later than the nominal's.
  - **C is slower than the nominal until 6 s** (13.4 against 21.0 P0 at 5 s) and overtakes it there. Inference, not checked node by node: the rods first cut power in the boiling upper core, where a stronger void effect costs more reactivity as the void collapses; the gain comes once the bottom, where the power goes, starts to boil.
  - **The drums do not move**: +0.14 / +0.31 kgf/cm² on the nominal at 7 s, against a DREG shortfall of 4.4 / 6.6. The void worth does not explain the drum-pressure record inside 7 s.
  - **The 7 s window no longer contains the outcome.** Continued from the step-700 checkpoint to 9 s with the same settings (`B4_RESUME=1`, 900 steps; rods keep moving at 40 cm/s; log `~/rbmk_logs/card51_voidC_loop_to9s.log`). Result in the next entry. (by @assistant)
- 2026-12-29 (continuation): **5 β passes the 120 cal/g level and stops short of 160: the hottest rod levels near 149 cal/g. The continuation stopped at 7.94 s on a failed channel solve.**
  - Run: `B4_RESUME=1`, 900 steps asked, same settings, resumed from `b4_loop_ckpt_88a8096ebad5.jls` at step 700 (log `~/rbmk_logs/card51_voidC_loop_to9s.log`). The resume rewrote `b4_fuel_*`, `b4_fuelhot_*`, `b4_shape_*` and `b4_pw_*` from 7.01 s on; their 0–7 s rows are in `<dump>/to7s/`. `b4_trace_*` and `b4_loop_*` are whole.
  - **Stop:** step 794 (7.94 s), `ColFailure` "newton: line search failed" in channel 659 after the loop path's retries; dump `b4_loop_colfail_t7.94.jls`. The channel has cells at void 1.0 beside cells at 0.88. No setting was changed to get past it. The last good step is 7.93 s.

    | t, s | P/P0 | E, GJ | T-FUEL max, K | hottest rod, cal/g | mass past 120 cal/g (rod basis), t |
    |---|---|---|---|---|---|
    | 7.00 | 139.7 | 28.81 | 1683 | 118.6 | 0 |
    | 7.03 | | | | 120.5 | first crossing |
    | 7.25 | 117.1 | 35.32 | 1803 | 132.3 | 3.0 |
    | 7.50 | 86.8 | 40.40 | 1871 | 141.1 | 9.3 |
    | 7.75 | 60.7 | 44.06 | 1906 | 146.5 | 13.7 |
    | 7.93 | 47.4 | 45.99 | 1917 | 148.9 | 15.5 (of 226.6) |

  - Nothing passes 160 cal/g. At 7.93 s the hottest rod gains 0.1 cal/g per step with the power falling 1.3 % per step, so it is levelling at about 149–150 cal/g. The clamp (2000 K) is never reached. No clad past 700 °C (max 445 °C), no dry node.
  - Adiabatic energy at 7.93 s: max 208 cal/g; 75.5 / 46.0 / 11.7 / 0 t past 60 / 100 / 160 / 240.
  - Drums at 7.93 s: L 73.08 (DREG 75.12), R 77.77 (DREG 87.82) kgf/cm².
  - **Reading.** The sourced 5 β turns the nominal's mild excursion (51 P0, 88.9 cal/g) into one of 141 P0 that puts 7 % of the fuel past 120 cal/g, the lowest failure level tabulated, and none past 160. It is still not prompt critical (period 0.60 s). Void worth is a first-rank B5 input beside the axial burnup profile; whether C or B is the panel's default is the owner's call. (by @assistant)
- 2027-01-01: Owner decision: prompt criticality is not a requirement; the significant excursion is enough. The 5 β result (141 P0, 15.5 t past 120 cal/g, period 0.60 s) is therefore judged on excursion size and fuel enthalpy only. The card stays open until #36's dispersed-placement probe reports its computed void worth. (by @assistant)
- 2027-01-01 (close): **Owner decision: 5 β is the default; "let's take the source."** #36's probe found no sourced placement that raises the computed worth (3.391 β at best). The nominal deck is now `rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax54124b_kin700v40g12shvdfr025fi60cc01dt001_vC04f758_cB4af83e_bpl1p7_0p8_rt9f0a8f` (`U4_VOIDBM=1.535`, export `tierb_xs_08a6a656.h5`), labelled as a sourced value imposed (ASSUMPTION: the shape of ρ(γ) is bracket B's). The computed 3.33 β deck (`_vB65c86e`, #48's nominal) becomes the lower bracket in #41. CLAUDE.md updated. Left open for whoever next needs t > 7.93 s: the channel-659 solve failure at 7.94 s (`b4_loop_colfail_t7.94.jls`). (by @assistant)
