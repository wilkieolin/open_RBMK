---
id: 45
status: todo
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
