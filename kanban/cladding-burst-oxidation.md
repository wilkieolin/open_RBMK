---
id: 39
status: backlog
priority: Normal
blocked_by: [35]
tags: [tier-b, fuel, chf]
---

# Cladding failure diagnostics: ballooning/burst and oxidation

With post-CHF the cladding reaches 946 °C (22 t of fuel above 700 °C) at fixed pressure. Whether it balloons
or bursts depends on the rod internal pressure (He fill + fission gas at ~10 MWd/kgU, unsourced) against the
coolant pressure the loop now gives, and on E110 burst criteria; above ~1000 °C the Zr–steam reaction adds
heat and embrittles the cladding.

**Sources:** PROGRESS (47), (49); `sources/derived/chf_postchf_correlations.md` Sec. 4.6.

## Acceptance Criteria
- Burst/ballooning and oxidation (ECR, heat) as per-step diagnostics in `fuel_diag.jl`, with sourced laws; oxidation heat coupled only if cladding reaches ~1000 °C.

## Narrative
- 2026-11-08: Opened; blocked on the E110 laws in card 35. (by @assistant)
- 2026-12-25: From #35, closed today under the no-further-documents premise: **E110 burst (ballooning) and oxidation laws are not on disk** (negative search in `sources/derived/chf_postchf_correlations.md` §6.1, item 11). Sources this card can now use:
  - Failure thresholds: the Zr-1%Nb set in `sources/derived/fuel_failure_criteria.md`, including ~160 cal/g ballooning failure ([HOZ]).
  - The E110 embrittlement time limit τ = 2·10⁻⁴ exp(17 500/(t+273)) s ([HOZ] eq 6, p. 8).
  - The RBMK design limits 1200 °C / 18 % local oxidation and the 700 °C operational limit ([TD722] Table 1).
  - Oxidation: Cathcart–Pawel (best estimate, ≥ 1000 °C) and Baker–Just (conservative) from Zircaloy, applied to E110 as a labelled ASSUMPTION ([HOZ] p. 7: E110 embrittles at lower oxidation than Zircaloy-4).
  - Rod internal gas pressure, new: He fill 0.5 MPa ([LEI05] p. 9; [ADE98] p. 12) and 1.83 MPa at end of cycle (26 GWd/t) for the standard RBMK-1000 rod ([BIB] p. 14, Table 11). Unit 4's ~10 MWd/kgU lies between; no source gives that value, so it is a bracket for the ballooning check against the coolant pressure.
  - No E110 burst-strain or burst-temperature correlation exists on disk ([NEA10] p. 77 cites Kurchatov tests at 900–1400 K, Ref. [149], not obtained). Ballooning is therefore a threshold diagnostic, not a strain model.
  - `blocked_by: [35]` was left unchanged in this card's frontmatter. (by @assistant)
