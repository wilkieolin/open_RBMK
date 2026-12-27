---
id: 48
status: todo
priority: High
blocked_by: []
tags: [tier-a, tier-b, neutronics, rods, loop]
---

# Build the new nominal: the as-printed Fig. II-7 tilt on Unit 4's own rod types

Two decisions have moved the nominal apart from every deck that exists. #44 gave Unit 4's own rod types
(`U4_RODTYPE=fig11`, stem `…_rt9f0a8f`), and #28 (owner, 2026-12-25) takes INSAG-7 Fig. II-7 as printed,
i.e. the planar burnup tilt `U4_BURNMAP=pl2p8_0p4`. The only tilted deck (`…pc193dcb…_bpl2p8_0p4`, #27) has the
old rod types; the only Fig. 11 deck is untilted. The nominal for B5, B6 and Tier C is their combination.

**Sources:** #27, #28, #44; `CLAUDE.md` "How to run"; `tools/a8_axinvert.py` (the (27) Fig. II-9 refit),
`sources/derived/insag7_fig_II7_lattice.csv`; PROGRESS (49) for how `pl2p8_0p4` was fitted and re-valved.

## Acceptance Criteria
- Before changing any input: the existing Fig. 11 deck and the existing tilted deck each regenerate byte-identical (`cmp`).
- The planar tilt refitted to Fig. II-7 as printed with the Fig. 11 rod types in place (the old fit `2p8_0p4` was made under the old types; report the new coefficients and the left/right power share), then the (27) axial refit and POWER-CHAN redone under it. Every derived file registered in `sources/derived/` with a new suffix; nothing overwritten.
- The deck, its t = 0 dump (`tools/tierb_kinref.py <stem> --dual --t0only`; DONJON one at a time), and the t = 0 checks: ДКЭв axial rms (`tools/a8_dkev_compare.py`) and the Fig. 8 radial correlation in plant orientation (`tools/a8_fig8_orient.py`), beside the untilted Fig. 11 deck's values.
- Newton B4 to 7 s with `B4_CLAMP=1`, then the loop run (tau 3 s, V 296 m3, Qg 34 MW): the same quantities as #27 reports.
- `CLAUDE.md` "How to run" updated to name this stem as the nominal; the untilted Fig. 11 deck recorded as the B5 bracket.

## Narrative
- 2026-12-25: Opened after #28's decision. Not started: it waits for #27, whose result says whether the tilt behaves in the loop as the fixed-pressure run suggested. (by @assistant)
- 2026-12-25: Two results from today's workers change what "the nominal" must carry; decide them here before the deck is built.
  - **Channel flows (#45 stage 1):** the measured flows do not follow power (interior correlation 0.06; closer to uniform than to `prop`). Build this nominal with `U4_FLOW=fig7` once #45 stage 2 has added and checked the option; `prop` becomes a bracket.
  - **Rod sites (#45):** Fig. 7 prints ДП at 61-34 where the fig11 map has fuel, and disagrees with Fig. 11 at four АР/РР sites (50-27, 40-33, 40-43 РР; 36-25 АР). Carry Fig. 11 as nominal and record the alternatives as brackets unless a third source decides.
  - **Pump run-down (#50):** if the prescribed run-down speed reproduces the recorded pre-AZ-5 flow drop, the loop run of this card uses it. (by @assistant)
- 2026-12-26: **Nominal deck built (as-printed Fig. II-7 tilt refitted on the Fig. 11 rod types, `U4_FLOW=fig7`). Its loop run
  reaches 7.00 s: 50.6 P0 at 6.27 s, 20.5 GJ, no mass past 120 cal/g on the hottest-rod basis. The newton run stops at
  0.02 s on channel 53-54.** Nothing committed; the files are listed at the end.
  - **Before any input changed:** the Fig. 11 deck `…pc9f6a01_dev_ax980df8_…_rt9f0a8f` and the tilted deck
    `…pc193dcb_dev_axf527ca_…_bpl2p8_0p4` both regenerate `cmp`-identical, with the generator as it was and after #45's
    `U4_FLOW=fig7` edit. Method and md5s are in #45's 2026-12-26 entry.
  - **Driver:** `tools/nominal_fig11_tilt_fig7.sh`. DONJON ran one step at a time. Log `~/rbmk_logs/card48/driver.log`,
    07:26–08:28.
  - **(1) Planar tilt refitted to Fig. II-7 as printed** (`tools/a8_tiltfit.py`, new).
    - Method: Gauss–Newton on (ax, ay) of `U4_BURNMAP=pl<ax>_<ay>`. Each evaluation is a coupled t = 0 dump
      (`tierb_kinref --t0only`) of the band-B deck with the Fig. 11 types, the fig7 flows and the existing f11 axial fit.
    - Objective: rms of P/⟨P⟩ − F/⟨F⟩ over the 1658 channels inside the figure's outline (3 cells are outside it, nan).
    - The tool reproduces (49) on the old dumps: base r 0.595 / rms 30.9 % (printed in (49) as 0.60 / 31 %); old tilt
      `pc99b7f3…bpl2p8_0p4` 0.912 / 18.3 % (0.913 / 18 %).
    - Iterates:

      | ax, ay (%) | rms | r | Kr |
      |---|---|---|---|
      | 2.8, 0.4 (start) | 0.2140 | 0.901 | 1.908 |
      | 3.3, 0.4 (Jacobian point) | 0.2509 | 0.886 | 1.993 |
      | 2.8, 0.9 (Jacobian point) | 0.2073 | 0.905 | 1.815 |
      | **1.7, 0.8 (step)** | **0.1554** | **0.914** | 1.685 |
      | 2.2, 0.8 (Jacobian point) | 0.1690 | 0.919 | 1.747 |
      | 1.7, 1.3 (Jacobian point) | 0.1812 | 0.884 | 1.696 |

      The next step rounds to zero at the generator's 0.1 % resolution.
    - **New coefficients: `pl1p7_0p8`**, i.e. 1.7 % (x) and 0.8 % (y) per 24 cells. The old types gave 2.8 / 0.4.
    - Right-half power share at t = 0, split on the loop's halves: **0.587** (the old tilted deck: 0.620).
    - This is a FIT of two numbers to a figure read to one 10 % band. The surface is strongly non-linear, and the
      minimum is located only to a few tenths of a percent.
  - **(2) The (27) axial refit under the tilt** (`a8_axinvert.py`, static device model, `U4_RODTYPE=fig11 U4_CPSB=1
    U4_VOIDB=1 U4_BURNMAP=pl1p7_0p8`, starting from the f11 fit).
    - The f11 fit gives rms 0.0288 under the tilt. The refit reaches **rms 0.0193**, k 1.027393, in 70 solves (the
      untilted f11 fit: 0.0192).
    - → `sources/derived/insag7_fig_II9_t0_axburn_fit_f11pl1p7_0p8.txt` (md5 f950e051…).
    - **POWER-CHAN** of that static state → `sources/derived/a8_fit_pchan_f11pl1p7_0p8.txt` (md5 2cd5c7da…). Static
      deck `rbmk_unit4_core_dev_ax54124b_vB65c86e_cB4af83e_bpl1p7_0p8_rt9f0a8f`, KEFF 1.027393. The fig7 nominal does
      not read it; it is there for a `U4_FLOW=prop` bracket.
    - Both files are registered in `sources/README.md`. Nothing was overwritten.
  - **(3) The nominal deck**
    `rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax54124b_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_bpl1p7_0p8_rt9f0a8f`.
    - Environment: band B (`U4_THM=1 U4_TH=acc U4_POUT=66.8 U4_DEV=1 U4_KIN=700 U4_VROD=40 U4_MOVGRP=12
      U4_KINSHAPE=1,…,7 U4_KINVOID=1 U4_FRLX=0.25 U4_FLOWIT=60 U4_CYCCAP=0.1 U4_DT=0.01 U4_CPSB=1 U4_VOIDB=1`), plus
      `U4_RODTYPE=fig11 U4_FLOW=fig7 U4_BURNMAP=pl1p7_0p8 U4_AXBURN=file:<abs>/insag7_fig_II9_t0_axburn_fit_f11pl1p7_0p8.txt`.
    - Deck 08:24, dump 08:27 (the dump postdates the deck).
    - Rod-site brackets from Fig. 7 (#45), **not built**: 61-34 as ДП instead of fuel; АР at 36-25 instead of
      50-27, 40-33 and 40-43. АР/РР is a role, not an absorber.
    - 53-54 carries its printed 10 m³/h (#45 ASSUMPTION; `U4_F7X=nbr` is the bracket).
  - **(4) t = 0 checks** (`a8_dkev_compare.py`, `a8_fig8_orient.py`, `a8_tiltfit.py --eval`):

    | t = 0 | Fig. 11 untilted, prop | Fig. 11 untilted, fig7 | **nominal** | old tilted (#27) |
    |---|---|---|---|---|
    | Fig. II-7 as printed: r, rms | 0.674, 28.4 % | 0.668, 28.9 % | **0.914, 15.5 %** | 0.913, 17.7 % |
    | Fig. 8 ДКЭр, identity orientation: r (inner r) | 0.766 (0.332) | 0.758 (0.320) | **0.824 (0.457)** | 0.774 (0.396) |
    | ДКЭв 12-string mean axial shape rms | 0.058 | 0.056 | **0.056** | 0.076 |
    | ДКЭв string levels r | 0.001 | −0.010 | 0.134 | 0.117 |
    | channel Kr / bundle Kv | 1.648 / 2.543 | 1.660 / 2.584 | 1.683 / 2.428 | 1.782 / 2.454 |
    | exit D-COOL min (g/cm³) | 0.733 | 0.562 | 0.477 (53-54) | |

    The tilt raises the Fig. II-7 match from r 0.67 to 0.91. It also lifts the independent Fig. 8 detector correlation
    in plant orientation, 0.766 → 0.824 (inner 0.33 → 0.46). The axial match is unchanged.
  - **(5) Newton B4 (`B4_TH=newton B4_CLAMP=1`, PID 1428816, `~/rbmk_logs/card48_nominal_newton.log`): FAILED at t = 0.02 s**,
    the same way as #45's fig7 run.
    - Channel 1321 = 53-54 (G_in 1003.5 kg/m²s, 0.160 MW, void 0–0.39) fails the newton step and the #30 fallback.
    - `b4_newton_colfail_t0.02_ch1321.jls` replays it with `test/newton_replay.jl`: the residual stalls at 1.0e-3 –
      1.4e-2 against `Loop.LOOSE` = 1e-3 (it ends at 1.076e-3). With 1e-2 it converges at 8.5e-3.
    - A Tier B solver limit (`Column.Lines`, #30's area). No source was edited and no input was changed.
    - The fixed-pressure newton comparison asked for by the acceptance criteria is therefore not available for this deck.
  - **(6) Loop run, #27's settings** (`B4_TH=loop DRUM_TAU=3 B4_VST=296 B4_QG=34 B4_CLAMP=1`, 700 × 0.01 s, `-t 5`).
    - PID 1428815, `setsid nohup`, `~/rbmk_logs/card48_nominal_loop.log`, 08:30–18:56 on a shared machine. The pre-run
      took 80 min; steps took 20–110 s.
    - **It reached t = 7.00 s and exited cleanly with 0 loose steps.** In loop mode, 53-54 sits behind its own valve
      throat (R throats 0.72–2.99 cm²) and converges.
    - Files in the dump directory, all 18:56: `b4_{trace,shape,fuel,fuelhot}_dt0.01_loop_h1.2_v296_q34_tau3_cl.txt`,
      `b4_loop_dt0.01_h1.2_v296_q34_tau3_cl.txt`, `b4_pw_…bin`, the prerun and checkpoint `.jls`.
    - TFmax reaches 1377 K, so `B4_CLAMP` never acted.

    | | #27 tilted, old types, prop | **nominal (Fig. 11 types, refitted tilt, fig7)** | DREG |
    |---|---|---|---|
    | peak P/P0 (t) | 94.41 (5.51 s) | **50.61 (6.27 s)** | |
    | E(7 s) | 37.53 GJ | **20.49 GJ** | |
    | Kv at peak (Kr, Kz) | 4.40 (1.67, 2.59) | **4.32** (1.59, 2.72) | |
    | Kv at first 30× (t) | 5.14 (4.37 s) | **4.52** (5.37 s) | Ref. [28]: 5.5 at ~30× |
    | **hottest rod H at 7 s** (`b4_fuelhot`, f_out) | (file did not exist) | **88.91 cal/g** (1.0303); Hup 89.42 | |
    | hottest rod H at peak / 6 s | | 70.05 / 60.25 cal/g | |
    | m(H_rod > 120 / 160 / 193 cal/g) | | **0 / 0 / 0** | |
    | bundle-average Hmax at 7 s | 129.4 cal/g | 86.80 cal/g | |
    | upper bound: max Eadia at 7 s (channel, bundle) | 179.2 (654, 4) | **93.9** (1152, 4) | |
    | m(Eadia > 60 / 100 / 160 / 240) | 63.1 / 27.9 / 1.67 / 0 t | 23.48 / 0 / 0 / 0 t | |
    | peak clad, clad > 700 °C, dry nodes | 423.7 °C, 0, 0 | 379.7 °C, 0, 0 | |
    | DCAmin at t = 0.01 s | 0.630 | 0.438 | |
    | drum p L / R at 0.01 s | 66.17 / 69.35 | **66.42 / 69.11** | 66.11 / 70.05 |
    | drum p L / R at +5 s | 67.15 / 71.26 | **67.09 / 70.10** | 67.50 / 77.22 |
    | drum p L / R at +6 s | 69.16 / 74.56 | **67.90 / 71.21** | 72.80 / 78.66 |
    | drum p L / R at +7 s | 71.45 / 77.95 | **69.44 / 73.20** | 74.00 / 80.10 |
    | pump W L / R at +5 / +6 / +7 s (kg/s) | 5672/5577, 5420/5378, 5418/5413 | 5823/5807, 5691/5661, 5619/5591 | |

    (Pressures in kgf/cm², `pd` from `b4_loop_*`; DREG is the value printed beside each in the same file. P/P0 at 5 / 6 / 7 s:
    21.00 / 47.89 / 33.59.)
  - **Reading.**
    - The nominal's excursion is about half #27's (peak −46 %, energy −45 %). It peaks 0.76 s later.
    - On the hottest-rod basis the fuel stays below every criterion: 88.9 cal/g at 7 s, with Eadia 93.9 cal/g as the
      adiabatic upper bound.
    - The drums keep the right-over-left sign but not its size: R − L is 2.69 at AZ-5 (DREG 3.94) and 3.77 at +7 s
      (DREG 6.10; #27 6.50). The absolute rise is ~4.6 / 6.9 kgf/cm² short of DREG at +7 s (L / R), against #27's
      2.6 / 2.2.
    - Three inputs changed together against #27: the rod types (#44), the refitted tilt (smaller in x), and the measured
      flows (the interior boils from t = 0: DCAmin 0.44 against 0.63). **This run does not separate them.**
    - Two loop runs would: (a) this deck's `U4_FLOW=prop` bracket (its POWER-CHAN now exists); (b) the untilted Fig. 11
      deck in loop mode, which has never been run.
  - **Not done:**
    - `CLAUDE.md` "How to run" is not updated to name this stem as the nominal. The fixed-pressure newton path cannot run
      it (53-54), and the drop from #27 is not yet attributed. Both are the controller's / owner's call.
    - The card stays open.
  - Files:
    - new: `tools/a8_tiltfit.py`, `tools/nominal_fig11_tilt_fig7.sh`,
      `sources/derived/insag7_fig_II9_t0_axburn_fit_f11pl1p7_0p8.txt`, `sources/derived/a8_fit_pchan_f11pl1p7_0p8.txt`;
    - modified: `sources/README.md` (register), this card;
    - gitignored products: the decks and `tierb/xs/` dumps named above, and the tilt-fit iterate dumps
      `tierb/xs/…_bpl{2p8_0p4,3p3_0p4,2p8_0p9,1p7_0p8,2p2_0p8,1p7_1p3}_rt9f0a8f_tbd0` (fig7, ax980df8 axial;
      ~700 MB each, deletable);
    - scratch: `~/rbmk_logs/card48/` (`tilt/log.txt`, `fit/`, `report.py`). (by @assistant)
- 2026-12-27 (review): Trace spot-checked (50.61 P0 at 6.27 s; 20.49 GJ and hottest rod 88.91 cal/g at 7 s); the rest of the entry above is the worker's and was not recomputed. Not adopted as the nominal yet: the peak halves against #27 (94.4 P0) and the drum split falls to 3.77 (DREG 6.10, #27 6.50) with three inputs changed at once (rod types, tilt 2.8/0.4 → 1.7/0.8, fig7 flows). Two loop runs separate them and are launched next: (a) this deck with `U4_FLOW=prop`; (b) the untilted Fig. 11 deck in loop mode. `CLAUDE.md` keeps the old stems until they report. The newton path cannot run fig7 decks (53-54 at 10 m³/h fails at 0.02 s; noted in #30). (by @assistant)
