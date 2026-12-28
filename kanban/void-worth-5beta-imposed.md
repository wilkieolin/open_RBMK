---
id: 51
status: doing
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
