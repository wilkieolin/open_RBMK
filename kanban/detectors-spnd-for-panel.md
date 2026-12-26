---
id: 49
status: backlog
priority: Normal
blocked_by: []
tags: [tier-b, tier-c, neutronics]
---

# In-core and lateral detector signals for the panel (the old task A9)

The project's end product shows detector readings, and no detector model exists. The retired Tier A plan had
it as A9 (`DETINI:`/`DETECT:` plus an SPND response lag); it was never built and had no card. Tier B already
has what it needs: the flux at every node, and the plant positions of the 12 axial strings (ДКЭв) and the
radial detectors (ДКЭр) used for the t = 0 comparisons (#33, #28).

**Sources:** `docs/history/EVALUATION.md` and `TIER_A_WORKPLAN.md` (A9); `sources/derived/accidont_fig9_10_dkev_axial.csv`,
`accidont_fig8_dker_radial.csv`; `decks/Donjon/data/unit4_channel_map*.csv`; `tools/a8_dkev_compare.py`.

## Acceptance Criteria
- Detector types, positions, sensitive lengths and response (prompt and delayed fractions, time constants) sourced and registered, or labelled ASSUMPTION with a bracket; the lateral ionisation chambers that drove the 01:23:43 power and period alarms included.
- A `Detectors` module in `tierb/RBMKCore.jl`: signal = response-weighted flux at the detector position, with the delayed component as a first-order filter; off = byte-identical traces.
- Checks: the t = 0 signals reproduce `a8_dkev_compare.py` and `a8_fig8_orient.py`; a local rod move changes nearby detectors more than distant ones; the modelled chamber signal crosses 530 MW and the 20 s period when the core power does, with the stated lag.
- The signals exposed in the state that #42 hands to Tier C.

## Narrative
- 2026-12-25: Opened from the December review: the panel's third instrument had no card. (by @assistant)
