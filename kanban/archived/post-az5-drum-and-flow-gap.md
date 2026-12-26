---
id: 29
status: done
priority: High
blocked_by: []
tags: [tier-b, loop, fuel, th]
---

# Close (or explain) the post-AZ-5 drum-pressure and core-flow gap

After AZ-5 the record has the drums rising far faster than any model case and the core flow falling ~40 %
(INSAG-7); the loop model gives a drum rise 2.5–3× too slow from +5 to +6 s, the right drum ~7 kgf/cm² low at
+7 s, and a flow drop of 10–20 %. The energy bound (PROGRESS (46)) says the record needs ~30–40 % of the
released energy in the water within a second — dispersed fuel (~8–19 t UO₂) — while no model case reaches
fragmentation (hottest bundle 105–158 cal/g against 240–270). Every sourced starting-state corner, the drum
model, the steam volume and post-CHF have been tried (PROGRESS (44)–(49)); the remaining levers are the radial
start (cards 27, 28), local energy concentration and the dispersal heat transfer itself.

**Sources:** PROGRESS (43)–(49); `sources/derived/dreg_mfcc_full.csv`; `test/drum_energy_bound.jl`.

## Acceptance Criteria
- A model case, or a sourced bracket of cases, whose +5…+8 s drum pressures and core flow are compared with DREG/INSAG-7 per half, with the energy reaching the water accounted for; or
- a documented conclusion that the model class cannot reproduce them without a fuel-dispersal model (card 40), with the evidence.

## Narrative
- 2026-11-08: Opened as the umbrella for the post-AZ-5 mismatch carried since PROGRESS (43). (by @assistant)
- 2026-12-25: **Closed by owner decision, on the card's second criterion.** The model class cannot reproduce the post-AZ-5 drum rise and the ~40 % flow drop without a fuel-dispersal / fuel-coolant heat-transfer path. Evidence: the energy bound (PROGRESS (46): the record needs 30-40 % of the release in the water within a second, about 8-19 t of dispersed UO2, against 11-13 % in any loop case); every sourced starting-state corner, the two-region drum, the steam volume and post-CHF tried in (44)-(49); post-CHF leaves the fuel enthalpy nearly unchanged (card 25). Dispersal is past the project's scope boundary (fuel failure), and the owner's statement of the aim is "a realistic, real-time simulation, not a forensic model for novel failure analysis of the reactor". The post-AZ-5 drum and flow record therefore stays an unexplained check: it is not a B5 conditioning datum and not a gate. Card 40 (FCI model) is closed unbuilt with this one; cards 27 and 32 keep their own questions. (by @assistant)
