---
id: 31
status: done
priority: Normal
blocked_by: []
tags: [tier-b, neutronics, numerics]
---

# T-FUEL above 2000 K: extend the COMPO axis or adopt CLAMP as the reading

The fuel COMPO's T-FUEL axis ends at 2000 K. The fixed-pressure post-CHF case (6.0 s) and the tilted case
(5.30 s) stopped there; `B4_CLAMP=1` holds the parameter at the axis end, which freezes Doppler above 2000 K
and makes the power after that an upper estimate. Cases that concentrate more energy will all reach it.

**Sources:** PROGRESS (36) (patch 0014 CLAMP), (49); `tierb/RBMKCore.jl/src/XS.jl`, `test/b4_coupled.jl`.

## Acceptance Criteria
- Either: a COMPO rebuild with T-FUEL branch points above 2000 K (memory/time estimated first), exported and gated as B0 was; or a measured bound on what CLAMP changes (e.g. Doppler extrapolation sensitivity) so CLAMP results can be quoted with an error.
- Decision recorded here.

## Narrative
- 2026-11-08: Opened from PROGRESS (49) "Next (2)". (by @assistant)
- 2026-11-09: The #44 Fig. 11 deck (newton, no CHF) hits the axis at **6.00 s** (2000.3 K): its excursion is 6 % larger than the old deck's. Every band-B run on the re-typed deck now needs this card or `B4_CLAMP=1` to reach 7 s. (by @assistant)
- 2026-11-09 (later): The Fig. 11 deck with `B4_CLAMP=1` reaches 7 s with TFmax 2025 K, E(7 s) 66.76 GJ and max Eadia 264 cal/g. It is byte-identical to the unclamped run through 5.59 s, so the clamp acts only on the tail. (by @assistant)
- 2026-12-28 (note): On the nominal (#48) T-FUEL peaks at 1377 K and the clamp never acts; the highest in any loop run so far is 1803 K (#50, `LOOP_PSPEED=nom`, old deck). The question now matters only for Morris members that exceed 2000 K. Proposed to the owner: adopt `B4_CLAMP=1` as the reading (an upper estimate after 2000 K, flagged per member) and close, which unblocks #41. (by @assistant)
- 2026-12-28 (owner decision): `B4_CLAMP=1` is adopted as the reading: T-FUEL is held at 2000 K in the cross-section lookup, and a run that reaches it is an upper estimate from that time on, flagged per member in #41 with the time it first acts. The COMPO axis is not extended. Closed as a bracket. (by @assistant)
