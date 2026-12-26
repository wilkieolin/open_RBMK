---
id: 48
status: todo
priority: High
blocked_by: [27]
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
