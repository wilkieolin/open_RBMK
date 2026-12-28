---
id: 45
status: done
priority: High
blocked_by: []
tags: [tier-a, tier-b, th, loop, sourcing]
---

# Digitise accidont Fig. 7 (measured flow in every channel, 01:22:30) and use it instead of the power-valved flows

Every deck in the band valves each channel's flow to its own power (`U4_FLOW=prop`, `U4_PCHAN`). That is an
ASSUMPTION about how the operators had the channel isolation-control valves set. accidont Fig. 7 [ACC]
(`sources/accidont/picture67.JPG`, registered as "channel flows, not yet digitised") prints the measured
coolant flow Q_кан in m³/h for every fuel channel. It is labelled in plant coordinates and colour-banded against
the core mean (±5 %, 5–25 %, > 25 %). Its cells also name every CPS site's type (РР, ПК, АЗ, УСП, АР, ДКВ, ДП),
which makes it a third independent check of Fig. 11's rod types (card #44).

Found 2026-11-09 while settling #44's sources.

**Sources:** [ACC] Fig. 7; `tools/digitise_accidont_fig11.py` (same grid registration: column X centred at
x = 46.5 + 14.5 (X − 9) px on a 1520-px-wide image, to be re-found on this one, not assumed); [D] p. 95 for the
nominal channel flow; DREG `dreg_0123_mfcc.csv` for the total at 01:23.

## Acceptance Criteria
- `sources/derived/accidont_fig7_channel_flow.csv`: row, col, Q m³/h, colour band and printed type label for
  every site. The digits are read from the image, and the colour band must agree with each value against the
  core mean.
- Type labels checked against `unit4_channel_map_fig11.csv` at all 211 rod sites and the 12 ДКЭв (≠ = report).
- The total and mean flow compared with DREG's 01:22:30 / 01:23 flows and INSAG-7 p. 64 (56 000 m³/h).
- A generator option `U4_FLOW=fig7` (off = byte-identical decks) that sets per-channel inlet velocity from the
  measured flows, scaled to the sourced total. Then:
  - the flow-vs-power correlation of the record against `prop`;
  - the band-B t = 0 TH state;
  - one Newton B4 run compared with `prop`.
- If the record does not follow power, `prop` is retracted as the nominal and kept as a B5 bracket.

## Narrative
- 2026-11-09: Opened while closing #44's sources. accidont Fig. 7 is a full-core cartogram of measured channel flows at 01:22:30, already on disk; no card covered it. (by @assistant)
- 2026-12-25: **Stage 1 (digitisation and checks) done; no generator or DONJON/Julia run.** New files (uncommitted, for the
  controller): `tools/digitise_accidont_fig7.py`, `sources/derived/accidont_fig7_channel_flow.csv` (md5 ea89d9d3…,
  1884 sites), `sources/derived/accidont_fig7_check.png` (each image row with the CSV's reading redrawn under it).
  Run: `~/miniconda3/bin/python tools/digitise_accidont_fig7.py sources/accidont/picture67.JPG` (system python3 on
  spark2 has no numpy). Input `picture67.JPG` md5 6e145bc0… (= the [ACC] register).
  - **Registration, found on this image:** the cell borders give x = 34.00 + 29.000 k and y = 22.00 + 19.000 k, k = 0…48,
    0.00 px max residual. Column X = 10…67 (octal) runs left to right, row Y = 67…10 top to bottom. It is not Fig. 11's
    registration. All 1884 non-KD sites of `unit4_channel_map_fig11.csv` have a cell in Fig. 7, and Fig. 7 has no
    site outside the map.
  - **How the values were read.** The font is a fixed bitmap. Every glyph was matched against digit and label templates
    cut from 16 anchor cells that I read by eye (listed in the tool). Acceptance needs correlation ≥ 0.97 and a lead of
    ≥ 0.03 over the runner-up. Results: digit scores 0.972–1.000, minimum lead 0.052 (0 against 8; the 47 lowest
    scores are all a second rendering of "6"). Label scores ≥ 0.989, lead ≥ 0.246. Then I compared every one of the
    1884 cells by eye against the redrawn row in the check image (8 tiles at 2×) and found **0 disagreements**.
  - **Counts: 1884 sites. 1883 read, 0 unread, 1 uncertain.** 1659 fuel cells carry a banded value. 211 rod labels:
    129 РР, 24 АЗ, 24 УСП, 24 ПК, 10 АР. There are also 12 ДКВ and 1 ДП (61-34). The uncertain cell is **53-54**, where
    **"10" is printed in a white (unbanded) cell**. The map has a fuel channel there. It is read as printed, flagged
    `uncertain`, and left out of the mean.
  - **Values and band agreement.** Q = 15–47 m³/h. The 1659 banded values sum to 52 049 m³/h (52 059 with the 10);
    their mean is 31.374.
    - Against that arithmetic mean (±0.5 m³/h printing tolerance), **118 cells disagree with their band**: all 84 "29"
      cells (green, −7.6 %) and all 34 "23" cells (cyan, −26.7 %).
    - The bands are a strict step function of the printed value: ≤ 22 yellow, 23–28 cyan, 29–32 green, 33–38 orange,
      ≥ 39 pink, with no exception in 1659 cells. Every cell agrees with its band exactly for a reference value
      **m = 30.48–30.525 m³/h** (column `band_ok_ref`: 0 disagreements).
    - So the figure's "среднее" is **≈ 30.5 m³/h, 2.8 % below the arithmetic mean of its own printed values**. The
      record does not say why: 52 049 / 30.5 ≈ 1706 channels; it could also be a mean of unrounded values or of
      another set. Reported, not adjusted.
  - **Type labels against `unit4_channel_map_fig11.csv` (211 rods + 12 ДКЭв): 194 agree, 17 differ.**
    - (a) All 12 ЛАР (56-31, 56-45, 46-21, 46-31, 46-45, 46-55, 32-21, 32-31, 32-45, 32-55, 22-31, 22-45) are printed
      **РР**. Fig. 7's legend names ЛАР but no cell prints it. This is a labelling convention, not a conflict.
    - (b) **Three Fig. 11 АР sites, 50-27, 40-33 and 40-43, are printed РР.** One **Fig. 11 РР site, 36-25, is printed
      АР**. Fig. 7 therefore has 10 АР against Fig. 11's 12. I checked all four by eye at 4×. This is a genuine conflict
      between two [ACC] figures. The АР/РР distinction is a role (automatic regulator), not the absorber, so it does not
      change the neutronics of a top-entry rod.
    - (c) **61-34 is printed ДП (additional absorber in place of fuel). The fig11 map has FUEL there** (its
      `leningrad2` column has DP, Leningrad-2's Fig. 2.3). The model therefore puts a fuel channel where Fig. 7
      records an absorber.
    - All 24 УСП, 24 АЗ, 24 ПК and the 12 ДКВ are on the map's sites.
  - **Totals.** DREG 8-MCP sums from `dreg_mfcc_full.csv`:

    | DREG time | 8-MCP sum (m³/h) | Fig. 7 sum / DREG |
    |---|---|---|
    | 01:22:11 | 56 570 | 0.920 |
    | 01:22:24 | 58 690 | 0.887 |
    | 01:22:34 | 56 910 | 0.915 |

    Against INSAG-7 p. 64's 56 000 m³/h the ratio is 0.929. **The channel flowmeters add up to 89–93 % of the pump
    flow.** The cause is not identified; the record is reported as it is.
  - **Flow against power (no new run).** Model power is `a8_fit_pchan_f11.txt` (the `prop` valving input), in the
    generator's channel order.

    | comparison | channels | Pearson |
    |---|---|---|
    | flow vs model power, whole core | 1659 | +0.587 (Spearman 0.558) |
    | flow vs model power, inside r < 20 pitches | 1104 | **+0.056** |
    | flow vs measured ДКЭр (Fig. 8, `accidont_fig8_dker_radial.csv`), whole core | 120 | +0.759 |
    | flow vs measured ДКЭр, inside r < 20 | 77 | **+0.011** |

    - Whole-core regression: Q/⟨Q⟩ = 0.666 + 0.334 P/⟨P⟩; `prop` would give 0 + 1.
    - rms(Q − prop) = 9.60 m³/h against rms(Q − uniform) = 6.74. The record is closer to `unif` than to `prop`.
    - By ring, Q/⟨Q⟩ is flat at 1.07–1.12 out to r = 21 pitches while P/⟨P⟩ falls from 1.45 to 0.88. Q/⟨Q⟩ then drops
      to 0.80 (r 21–24) and 0.58 (r 24–27).
    - Inside r < 20 the spread is 13.6 % (std/mean, 0.83–1.50 ⟨Q⟩). The nearest-neighbour correlation there is −0.22,
      so the variation is channel by channel, not a smooth field.
    - Six Fig. 8 detector sites (64-21, 60-15, 54-65, 24-11, 10-25, 10-51) are not fuel cells of Fig. 7 and are left
      out.
    - **Conclusion: the record does not follow power.** It shows a flat interior with channel-by-channel scatter and
      throttled peripheral rows (zone profiling). The whole-core correlation comes only from the periphery. By the
      card's criterion `prop` should be retracted as the nominal and kept as a B5 bracket. That decision belongs to the
      stage-2 run, which compares the TH state and one Newton B4 run.
  - **Register text proposed for `sources/README.md`** (the [ACC] row's "Fig. 7 (per-channel flow cartogram) not yet
    digitised" to be replaced by): "**Fig. 7**: measured flow Q_кан (m³/h) in every channel at 01:22:30, colour-banded
    against a reference mean of 30.48–30.525 m³/h implied by the bands (arithmetic mean of the 1659 printed values
    31.37), plus the type label of every CPS/ДКВ/ДП cell → `derived/accidont_fig7_channel_flow.csv`
    (`tools/digitise_accidont_fig7.py`, template-matched and checked by eye against `derived/accidont_fig7_check.png`;
    1884 sites, 0 unread; 53-54 prints 10 in an unbanded cell). Sum 52 049 m³/h = 0.89–0.93 of DREG's 8-MCP flow at
    01:22:11–34. Labels: ЛАР printed РР; АР at 36-25 not 50-27/40-33/40-43 (≠ Fig. 11); ДП at 61-34."
  - **Stage-2 spec (`U4_FLOW=fig7`; not started; the generator was in use by another worker):**
    1. `gen_rbmk_unit4.py` l. 77: accept `FLOW == "fig7"`. Read `sources/derived/accidont_fig7_channel_flow.csv` (or
       `U4_F7` = path) into {(row, col): Q} for `kind == fuel`.
    2. Stem, l. 324: `"_" + FLOW` already gives `_fig7`. Add `"_f7" + md5(csv)[:6]` beside the `_pc` term at l. 339
       (rule 7). `_pc` stays prop-only.
    3. SPEED block, l. ~1924, a new branch. Take the per-channel Q in **channel order** (the `cells` loop at l. 1510:
       map j descending, i ascending, type FUEL; built as in the tool's `checks()`). Then set
       `vel_c = V̄ · Q_c / ⟨Q⟩`, where V̄ is exactly what `unif` uses:
       - `V_ACC` under `U4_TH=acc` (= 56 000 × QFRAC m³/h / 3600 / 1661 / 22.427 cm²), so the total is INSAG-7's
         sourced total;
       - `V_REF · ⟨P⟩ / P_REF` under nom.

       Only the measured *shape* is used; the total stays sourced. The 0.89–0.93 meter/pump ratio is a labelled fact,
       and the Fig. 7 total (52 049 × 1661/1659 = 52 112 m³/h) is a B5 bracket, `U4_F7TOT=fig7`.
    4. Two model fuel channels have no banded value. Each is an ASSUMPTION, written into flowdoc:
       - 61-34 (ДП in Fig. 7): the mean of its banded nearest neighbours;
       - 53-54 (printed 10, unbanded): the printed 10 as nominal, bracketed by the neighbour mean.
    5. `flowdoc` text: the source and the min/max/mean velocity. `unif` and `prop` untouched; default `prop` unchanged.
    6. Check: with `U4_FLOW` unset, regenerate the band-B and rt9f0a8f decks and `cmp` byte-identical. The fig7 deck's
       SPEED CHAN list must reproduce Q/⟨Q⟩ to 4 digits at five spot channels, e.g. 53-54, 61-34, 67-31,
       an r < 3 channel and a pink one.
    7. Then t = 0 dump (`tierb_kinref.py --t0only`): TH state (exit quality and void map against `prop`), and one Newton
       B4 run against `prop`.
    8. Confirm how Tier B takes per-channel inlet velocity from the deck/t = 0 dump (SPDIN; `Channel.thm_steady` /
       `Column.col_from_steady` take `speed`). Also confirm how the loop model distributes flow among channels; I did
       not trace it.
  (by @assistant)
- 2026-12-25: Stage 1 reviewed and committed (07a1161); register text added to `sources/README.md`. Stage 2 (the `U4_FLOW=fig7` option, t = 0 dump, one newton run) follows the spec above; it needs the generator and DONJON, so it starts when #47 run 2 has released them. Card stays `todo`. (by @assistant)
- 2026-12-26: **Stage 2: `U4_FLOW=fig7` in the generator, the t = 0 TH state, and the newton run (which stops at 0.02 s on
  channel 53-54).** Nothing committed; the files are listed at the end.
  - **The option** (`decks/Donjon/data/gen_rbmk_unit4.py`, +107 lines; it follows the spec above):
    - `U4_FLOW=fig7` reads `sources/derived/accidont_fig7_channel_flow.csv` (`U4_F7=<path>` overrides it). It places Q by
      plant row-col in channel order, using the map rows of the `cells` loop itself. It writes
      `SPEED CHAN` = V̄ · Q/⟨Q⟩, where V̄ is the unif velocity: `V_ACC` = 4.1758 m/s under `U4_TH=acc`, or
      `V_REF·⟨P⟩/P_REF` under nom. So only the measured shape is used and the total stays INSAG-7's 56 000 m³/h.
    - Stem: `_fig7` (the existing FLOW term) plus `_f7` + md5(csv)[:6] = `_f7ea89d9`. Under `U4_TH=nom` the stem also
      gets `pc` + md5(U4_PCHAN), because V̄ then depends on the channel powers. `_pc` stays prop-only.
    - **ASSUMPTIONS, printed in the deck's flow comment:**
      - 61-34 (Fig. 7 prints ДП): flow = mean of its 4 banded face neighbours, 29.75 m³/h.
      - 53-54 ("10" in an unbanded cell): the printed 10 as nominal.
    - **B5 brackets** (off by default, each with its own stem letter):
      - `U4_F7X=nbr` (`…f7ea89d9n`): 53-54 = neighbour mean 31.50 m³/h.
      - `U4_F7TOT=fig7` (`…f7ea89d9t`): the printed flows taken absolutely, 52 089 m³/h over 1661 channels (×QFRAC);
        acc only.
    - The option does **not** change the map. 61-34 stays a fuel channel, and Fig. 7's АР/РР labels at 50-27, 40-33,
      40-43 and 36-25 are not used. Both are recorded as rod-site brackets on #48; neither is built.
    - `U4_FLOW` values other than prop/unif/fig7 are now refused (before, anything else silently meant unif). The
      `U4_F7*` variables are refused without fig7.
  - **Byte identity with the option off.** The decks were regenerated in a scratch tree (the generator copied, `sources/`,
    `5.1/`, `tools/` symlinked, `U4_AXBURN` given the real absolute path, so the `ax` digests are unchanged). Each was
    compared with `cmp` against the deck in `decks/Donjon/data/`, before and after the edit. The real decks were never
    rewritten, so no existing result now predates its deck:

    | deck | before | after | md5 |
    |---|---|---|---|
    | Fig. 11 nominal `…pc9f6a01_dev_ax980df8_…_cB4af83e_rt9f0a8f` | identical | identical | 6f791e357114 |
    | tilted `…pc193dcb_dev_axf527ca_…_cB4af83e_bpl2p8_0p4` | identical | identical | ef52f4b890b4 |
    | band B `…pc99b7f3_dev_axf527ca_…_cB4af83e` | identical | identical | b0ceee60308e |

    Old against new generator, same environment (Fig. 11 nominal plus the change shown): `U4_FLOW=unif` (acc), `U4_FLOW=unif U4_TH=nom`,
    `U4_THM=0` (core deck) and `U4_FLOW=prop U4_TH=nom`. All four have the same stem and are `cmp`-identical. The
    `.access` files are identical too.
  - **The fig7 deck:** `rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax980df8_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_rt9f0a8f`
    (the Fig. 11 nominal with `U4_FLOW=fig7`; `U4_PCHAN` is not used under acc).
    - Velocities run 1.3316–6.2584 m/s, mean 4.1758. Q runs 10–47 m³/h, mean 31.3599, sum 52 089 over 1661 channels.
    - Its `SPEED CHAN` was read back by a separate script (`~/rbmk_logs/card45/chk7.py`), with the channel order built
      from `unit4_channel_map_fig11.csv` as in the stage-1 tool. v/v̄ − Q/⟨Q⟩ is at most 1.3e-5 over all 1661 channels.
      Spot checks of Q/⟨Q⟩ against v/v̄:

      | channel | Q/⟨Q⟩ = v/v̄ |
      |---|---|
      | 53-54 (ch 1321) | 0.3189 |
      | 61-34 (ch 1512) | 0.9487 |
      | 67-31 (ch 1648, yellow) | 0.5421 |
      | 40-40 (r 0.7 pitch, green) | 0.9885 |
      | 32-32 (orange) | 1.1161 |
      | 37-36 (pink) | 1.2436 |

      The `n` bracket gives 53-54 = 1.0041.
  - **How Tier B takes it** (spec item 8):
    - `test/b4_coupled.jl` l. 52 reads the deck's `SPEED CHAN` into `speed[ich]`. The newton and thmtrs paths use
      `speed[ich]·ρ(pout, tin)` as the channel inlet mass flux.
    - The loop path (`test/loop_setup.jl` `build_halves`) scales each half to its four DREG pump flows at 01:23:04 and
      keeps the deck's `SPEED CHAN` as the shape within the half. It then closes each channel's valve throat so that the
      steady flow is that channel's share.
    - So fig7 needs no Tier B change.
  - **t = 0 TH state** (`tools/tierb_kinref.py <stem> --dual --t0only`, 07:26–07:30; dump
    `tierb/xs/<fig7 stem>_tbd0/fmap0.asc`), against the prop deck's dump. Read with `~/rbmk_logs/card45/thcmp.py`.
    "Exit" is the top bundle.

    | | prop (`…pc9f6a01…rt9f0a8f`) | fig7 |
    |---|---|---|
    | exit D-COOL min / mean / max (g/cm³) | 0.7333 / 0.7358 / 0.7377 | **0.5620** / 0.7260 / 0.7513 |
    | channels with exit D-COOL < 0.70 / < 0.72 | 0 / 0 | 352 / 565 |
    | corr(exit density, channel power) | +0.546 | **−0.796** |
    | channel Kr, bundle Kv | 1.648, 2.543 | 1.660, 2.584 |
    | TFmax | 604.2 K | 606.2 K |
    | Fig. II-7 as printed: r, rms | 0.674, 28.4 % | 0.668, 28.9 % |

    - The power field barely moves: channel powers r 0.9998, rms 0.9 %, max 2.2 %.
    - The coolant moves a lot. Under prop the exit density is flat by construction (0.733–0.738). Under fig7 the hot
      interior channels boil: the lowest exit densities after 53-54 are 0.646–0.651 at 27-45, 20-36, 20-40, 25-45 and
      21-40, all at 1.60–1.63 ⟨P⟩. The lowest of all is **53-54 at 0.562** (10 m³/h, 0.88 ⟨P⟩, exit void ≈ 0.27).
    - So fig7 starts the transient with the void where the power is, which prop rules out by construction.
  - **Newton B4 run (`B4_TH=newton B4_CLAMP=1`, 700 × 0.01 s, PID 377951, `~/rbmk_logs/card45_fig7_newton.log`): FAILED at
    t = 0.02 s (step 2).**
    - The fixed-pressure newton channel step of **channel 1321 = 53-54** failed. Then the #30 fallback failed too (no
      chord cache, then `Loop.LOOSE` = 1e-3): `ColFailure("newton: line search failed at |r| = 2.86e-3 (row 78: cell 28 eq
      energy …)")`.
    - The driver wrote `b4_newton_colfail_t0.02_ch1321.jls` into the dump directory. `test/newton_replay.jl` on it
      (inputs: G_in 1003.5 kg/m²s, 0.106 MW over 28 cells, void 0–0.266, T-fuel 580 K) repeats the failure. It halves
      the step down to dt = 7.8e-5 s, and the residual stalls at 1.7e-3 – 2.9e-2, always in the energy equation of cells
      26–30 at the channel top.
    - With the acceptance relaxed to 1e-2 (diagnostic only) it converges at |r| 5.3e-3.
    - Step 1 had passed: P/P0 0.99938, DCAmin 0.5581. Tier B's t = 0 rebuild agreed with DONJON: bundle powers rms
      0.018 %, D-COOL max |d| 6.0e-3 g/cc.
    - **So the measured nominal (53-54 at its printed 10 m³/h) is beyond the newton column solver's convergence at
      ~1000 kg/m²s with 27 % exit void.** The cause is the Tier B solver, not the deck. I did not change Tier B, and I did
      not swap in the `n` bracket to get a run through. The flow-vs-power comparison with prop (the `b4_*_newton_cl`
      files of the prop deck) is therefore **not made**.
    - Ways forward, for the controller: (i) a solver change in `Column.Lines` (card #30's area); (ii) running the `U4_F7X=nbr`
      bracket as an explicitly labelled bracket; (iii) the loop path, which sets each channel's flow through its own valve
      (#48 runs it on the fig7 nominal).
  - `prop` is not retracted here. The record does not follow power (stage 1), but the B4 comparison the criterion calls
    for has not run. #48 builds the new nominal on fig7 regardless, per its 2026-12-25 note.
  - Files: `decks/Donjon/data/gen_rbmk_unit4.py` (modified). Scratch (not in the repo) on spark2: `~/rbmk_logs/card45/` holds
    `regen.sh`, `env.sh` and `tree/` (the byte-identity setup), plus `chk7.py` and `thcmp.py`. The fig7 deck and its dump
    are gitignored products. (by @assistant)
- 2026-12-26 (later): On the loop path the fig7 flows run. #48's nominal (fig7, `pl1p7_0p8`, Fig. 11 types) reached
  t = 7.00 s with 0 loose steps; 53-54 converges there behind its own valve throat. The fixed-pressure newton failure above is
  specific to that path, where the channel's inlet flow is held fixed. The prop-against-fig7 B4 comparison still needs either a newton fix or a
  loop run of a prop deck with the same rod types and tilt (`a8_fit_pchan_f11pl1p7_0p8.txt` now exists for one). (by @assistant)
- 2026-12-28: `U4_FLOW=fig7` is in the nominal (#48, owner decision). Its effect against power-proportional flow in loop mode: peak unchanged (50.61 against 50.56 P0), energy −6 %, DCAmin at t = 0.01 s 0.44 against 0.64. The `U4_F7X=nbr` and `U4_F7TOT=fig7` brackets and the Fig. 7 rod-site conflicts go to #41. The fixed-flow newton comparison is not made and will not be (#30). Closed. (by @assistant)
