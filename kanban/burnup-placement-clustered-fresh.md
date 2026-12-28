---
id: 36
status: doing
priority: Normal
blocked_by: []
tags: [tier-a, neutronics, burnup, uq]
---

# Burnup placement: clustered fresh fuel and Ref. [28]'s radial power peaking 2.0

INSAG-7 quotes Ref. [28]'s radial power peaking 2.0 at the initial state, while Fig. II-7's flux peaks at
1.54 and the model at 1.60. Channel-scale heterogeneity within [PAV]'s 1.2–13.7 MWd/kgU reaches only 1.69
(chk25); [PAV]'s histogram alternated (chess) gives 3.47. Power peaking 2.0 with Fig. II-7's flux needs fresh
assemblies clustered in the high-flux region — the placement problem PROGRESS (13)/(21) found undecidable from
the sources (placement worth up to +10 860 pcm). Enters B5 as an uncertain input.

**Sources:** PROGRESS (13), (21), (49); generator `U4_BURNMAP`.

## Acceptance Criteria
- A parametrised placement family consistent with [PAV]'s histogram, Fig. II-7 and the 01:22:30 rod pattern, usable as a B5 input with its range.

## Narrative
- 2026-11-08: Opened from PROGRESS (49). (by @assistant)
- 2026-12-25: With Fig. II-7 taken as printed (#28, owner decision), the placement family must reproduce the as-printed tilt (planar fit `pl2p8_0p4` as the first member) and is to be scored against accidont Fig. 8 in plant orientation, where the current model's field does worst (r 0.764). (by @assistant)
- 2026-12-25: From #37's search (`sources/derived/void_worth_definitions.md`): GRS-121 p. 60 states "approx. 75 % of the fuel elements mainly located in the central part of the core was 12 to 15 MWd/kg". That is a sourced radial constraint on the placement family (high burnup central), and the one sourced difference in the direction of the void-worth gap (worker's estimate x1.2-1.5 from the OpenMC lattice curve, not a run). It must be reconciled with the as-printed Fig. II-7 tilt and [PAV]'s histogram. (by @assistant)
- 2026-12-28: **The clustered-fresh bracket was not built. Following the brief's step 6, I stopped before the axial refit, the ramp and the loop run.** I put [PAV]'s 172 fresh assemblies (1.2 MWd/kgU) as a cluster in INSAG-7 Fig. II-7's high-flux region, on the nominal's inputs. The t = 0 state that gives has channel Kr 7.5–11.8 (Ref. [28]: 2.0), and the fresh 10 % of channels carry 51–79 % of the core power. Against Fig. II-7 as printed it gives r 0.52–0.63 (nominal 0.914), and against Fig. 8 r 0.42–0.50 (nominal 0.824). The planar tilt has no leverage on it: a8_tiltfit moves the rms from 2.292 to 2.280 at most. The sources do not support a clustered placement that passes the pre-AZ-5 checks. Nothing committed.
  - **(1) What the sources fix and what they do not** (all on disk; I found no per-channel burnup map. [KI2916] cites a 2007 per-channel database, but it is an image scan and I did not read it in full).
    - [PAV] Table 1: 1659 FA in eight groups, mean 10.9 (computed 10.869). Group 8 is **172 FA at 1.2 MWd/kgU** ("there were also fresh fuels in the reactor core", p. 45); group 7 is 41 at 3.5. Groups 1+2 are 1113 FA (67 %) at 12.3–13.7; adding group 3 makes 76 %. Groups 1–7 average 12.0. [IBRAE10] Table 2.1 agrees and has no map.
    - [GRS121] p. 60: "approx. 75 % of the fuel elements mainly located in the central part of the core was 12 to 15 MWd/kg" (average 10.3). This is a qualitative radial order: high burnup central, so the low-burnup fuel is mainly not central.
    - INSAG-7 p. 66: Ref. [28]'s reconstruction shows a "power peaking factor of 2.0" for the radial power density. It is one number and its definition is not given. I read it as channel max/mean (ASSUMPTION).
    - INSAG-7 Fig. II-7 (Ref. [28]'s initial flux, `insag7_fig_II7_lattice.csv`): peak 1.54. 95 channels are in the ≥ 150 bands and 245 in the ≥ 145 bands. The high-flux plateau lies right of and below the centre, at a mean radius of about 11 cells (core radius about 24), so it is inside the "central part".
    - **Fixed:** the fresh count and burnup, the core mean, the rest's mean (12.0 if the fresh are exact), Kr 2.0 as one number, and the flux shape (Fig. II-7, with Fig. 8 and Fig. II-9 as checks).
    - **Not fixed:** which channels hold the fresh fuel, whether they are adjacent, the cluster shape, and the radial order of groups 2–7.
    - The card's premise was "fresh clustered in the high-flux region". [GRS121] points the other way, since the high-flux region is in the central part.
  - **(2) Option `U4_FRESH=<blk|alt><n>`** (generator only, uncommitted). It sets n channels to 1200 MWd/t on top of a per-channel `U4_BURNMAP` and scales every other channel by one factor, so the core mean is kept exactly. It needs a non-flat `U4_BURNMAP`.
    - The placement rule is an ASSUMPTION. Channels are ranked by Fig. II-7 as printed, with ties broken by distance to the centroid of all channels at or above the n-th value. `blk` takes the n top-ranked channels (one compact cluster). `alt` takes the n top-ranked channels of one lattice parity (no two fresh side by side).
    - Stem suffix `_fr<mode><n><md5(insag7_fig_II7_lattice.csv)[:6]>`, here `_frblk1724934c6` / `_fralt1724934c6`. Fresh channels keep their measured fig7 flows and get the same axial multipliers.
    - **Byte identity with the option off** (`~/rbmk_logs/card36/regen.sh`, `regen.log`; scratch copy `~/rbmk_logs/card36/scratch/` with `sources`, `5.1` and `tools` linked). Each deck regenerated `cmp`-identical, `.don` and `.don.access`:
      - the nominal `…_fig7_…_ax54124b_…_bpl1p7_0p8_rt9f0a8f` (md5 6432c595c812);
      - the untilted Fig. 11 deck `…pc9f6a01_dev_ax980df8_…_rt9f0a8f` (6f791e357114);
      - the nominal's static device deck `rbmk_unit4_core_dev_ax54124b_vB65c86e_cB4af83e_bpl1p7_0p8_rt9f0a8f` (db0d21de9f7f).
    - Another worker (#51, `U4_VOIDBM`) edited the same generator in the tree at 16:43, after my edit. I re-ran the three proofs on the combined file (md5 02e4a3a3…, `regen2.log`), and they are identical again.
    - A check against `a8_tiltfit`'s channel ordering confirms the mapping: all 172 `blk` channels have Fig. II-7 ≥ 1.39 of the mean, which is the figure's 90th percentile (`frcheck.py`).
  - **(3) t = 0 probes** (DONJON one at a time, `~/rbmk_logs/card36/probe.sh`, `t0_probe_*.log`, 16:38–16:43). Both use the nominal's inputs (band B, Fig. 11 types, fig7, `pl1p7_0p8`, axial `ax54124b` not refitted) plus `U4_FRESH`. Scored with the #48 tools (`t0score.sh`, `frpow.py`):

    | t = 0 | **nominal** | blk172 | blk172, tilt refit `pl4p7_3p8` | alt172 | alt172, tilt refit `pl4p7_3p8` |
    |---|---|---|---|---|---|
    | Fig. II-7 as printed: r, rms | **0.914, 15.5 %** | 0.519, 229 % | 0.520, 228 % | 0.630, 161 % | 0.630, 160 % |
    | Fig. 8 ДКЭр identity: r (inner r) | **0.824 (0.457)** | 0.418 (0.416) | 0.419 (0.416) | 0.498 (0.445) | 0.495 (0.439) |
    | ДКЭв 12-string rms; string levels r | **0.056; 0.134** | 0.472; 0.261 | 0.472; 0.260 | 0.359; 0.223 | 0.362; 0.211 |
    | Fig. II-9 rms (core axial); upper/lower | **0.0219; 1.41** | 0.469; 0.83 | 0.468; 0.83 | 0.339; 0.93 | 0.342; 0.93 |
    | channel Kr (Ref. [28]: 2.0); bundle Kv | **1.683; 2.43** | 11.76; 19.6 | 11.68; 19.5 | 7.47; 11.1 | 7.53; 11.2 |
    | power share of the 172 fresh channels | (none) | 79.0 % | 78.7 % | 50.7 % | |
    | channels with P/⟨P⟩ > 2 | 0 | 215 | 215 | 292 | |
    | burnup: share in 12–15 MWd/kgU; inner 75 % / outer 25 % mean (GRS-121) | 0; 10.90 / 10.90 | 0.53; 10.53 / 12.01 | | 0.52; 10.53 / 12.01 | |

    In both probes the hottest channel is a fresh one at Fig. II-7 = 1.49. The axial peak moves from D 162 cm to 362–388 cm.
  - **(4) Re-establishing the tilt** (`tools/a8_tiltfit.py` from 1.7/0.8, 2 iterations, the step capped at 1.5 %; `~/rbmk_logs/card36/tiltprobe.sh`, `tiltprobe.log`, `tilt_*/log.txt`, 16:53–17:30).
    - blk172: rms 2.2922 → 2.2797 at `pl4p7_3p8`.
    - alt172: rms 1.6091 → 1.6044 at `pl4p7_3p8`.
    - The Jacobian is about −0.004 rms per % of tilt. A planar tilt of a few percent of the burnup cannot cancel a −89 % local burnup cut, and a large tilt makes its own peaking (PROGRESS (49): Kr 3.2–3.6 at 10 %).
    - Not done, since the radial state is already lost: the (27) axial refit, POWER-CHAN, the deck, the ramp, and the loop run. The axial refit would act only on the axial shape.
  - **Reading.**
    - In this model, sized by [PAV]'s count, the clustered fresh fuel piles the flux onto itself. The 01:22:30 rod pattern is fixed by the pre-AZ-5 record, so nothing flattens it. That is PROGRESS (13)'s finding for ordered placements, now with rods, xenon, THM and the fitted axial file in place.
    - Spreading the fresh fuel over one parity (alt) halves Kr but leaves it 3.7× Ref. [28]'s value. The region's mean burnup falls to about 6.6 MWd/kgU, and the flux follows it.
    - A placement that keeps the high-flux region's mean burnup would need fresh fuel at a density of at most (13.7 − 10.9)/(13.7 − 1.2) = 22 %, with every partner at [PAV]'s maximum of 13.7. That is a locally balanced placement, not a cluster.
    - The sources point to two candidate brackets, if #41 wants a placement member:
      - (a) locally balanced fresh fuel: sparse fresh channels with 13.7 partners in the central part. This fits [GRS121]'s 12–15 central and could put fresh fuel in the high-flux region.
      - (b) peripheral fresh fuel ([GRS121]'s order).
    - Each needs one t = 0 dump scored against Kr 2.0 and Fig. II-7 before any refit. Neither is built here, and the choice is the owner's.
  - **Files.**
    - Modified, uncommitted: `decks/Donjon/data/gen_rbmk_unit4.py` (`U4_FRESH`; the tree file also holds #51's `U4_VOIDBM` edit, which is not mine) and this card.
    - `tools/compo_voidB.py` and `tools/tierb_export_xs.py` show as modified in the tree. Another worker changed them at 16:42–16:47; I did not.
    - Gitignored products: 14 probe and tilt-fit decks `decks/Donjon/data/…_bpl{1p7_0p8,2p2_0p8,1p7_1p3,3p2_2p3,3p7_2p3,3p2_2p8,4p7_3p8}_fr{blk,alt}1724934c6_rt9f0a8f.don*`, their `tierb/xs/…_tbd0/` dumps (~675 MB each, deletable), and the `_tbd0` decks written by tierb_kinref.
    - Scratch: `~/rbmk_logs/card36/` (`gen_new.py`, `gen_tree_1735.py`, `regen{,2}.{sh,log}`, `probe.{sh,log}`, `t0_probe_*.log`, `tiltprobe.{sh,log}`, `tilt_blk172/`, `tilt_alt172/`, `t0score.sh`, `frcheck.py`, `frpow.py`, `scratch/`).
    - No Tier B source, `sources/` file or derived file was created or changed, so nothing new is registered. (by @assistant)
- 2026-12-28 (review): Not rerun; the worker's numbers stand as reported. The clustered placement the card proposed is refuted by the pre-AZ-5 record (Kr 7.5–11.8 against 2.0; Fig. II-7 r 0.52–0.63 against 0.914) and contradicts GRS-121's order (high burnup central), so no clustered bracket deck goes to #41. The `U4_FRESH` option is kept (off = byte-identical). Noted for the owner: the nominal's burnup map is radially uniform at 10.9 MWd/kg plus the planar tilt, with no fresh assemblies at all, while [PAV] has 172 at 1.2 and the rest averaging 12.0. A dispersed placement (isolated fresh assemblies spread over the core, mean preserved) is not built; it would need one t = 0 dump scored against Kr 2.0 and a void-worth calculation, since the void worth of a 12.0 / 1.2 mixture need not equal that of uniform 10.9. (by @assistant)
