---
id: 36
status: backlog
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
