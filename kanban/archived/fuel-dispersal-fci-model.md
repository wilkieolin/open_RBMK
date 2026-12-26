---
id: 40
status: done
priority: Normal
blocked_by: []
tags: [tier-b, fuel, th]
---

# Fuel fragmentation and dispersal heat transfer (FCI)

The post-AZ-5 drum record needs ~8–19 t of dispersed fuel transferring heat within a second (PROGRESS (46)).
The model has no path for fragmented fuel to heat the coolant directly. A sourced particle-size / heat-transfer
model, triggered by the sourced enthalpy thresholds, would make the drum record a test of the fuel damage.

**Sources:** PROGRESS (46), (47); [NEA10].

## Acceptance Criteria
- A sourced dispersal/FCI model design (trigger, particle size, transfer time constant), off by default; a decision on whether it is needed once cards 27–29 report.

## Narrative
- 2026-11-08: Opened. (by @assistant)
- 2026-12-25: **Closed unbuilt (owner decision).** A fuel-coolant interaction model is beyond the fuel-failure scope boundary and beyond the aim (a realistic real-time simulation, not a forensic failure analysis). No design was written. See card 29 for the evidence that the drum record would need it. (by @assistant)
