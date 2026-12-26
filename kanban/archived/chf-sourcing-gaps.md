---
id: 35
status: done
priority: Normal
blocked_by: []
tags: [sourcing, chf, fuel]
---

# Close the CHF / post-CHF / cladding-failure sourcing gaps

The post-CHF model (PROGRESS (49)) rests on sources with known gaps
(`sources/derived/chf_postchf_correlations.md` Sec. 6): [D] p. 70 gives no validity range and prints a
subcooling coefficient (4.07) that contradicts the energy balance (41.2); the 2006 CHF LUT is a third-party
transcription not checked against the primary; there are no transient-CHF data near 7 MPa for ~1 s ramps,
and the ×2 bound moves the hottest cladding from 893 to 458 °C; E110 (Zr-1%Nb) burst and oxidation laws are
missing; the film-boiling void factor M_a is interpolated between printed anchors.

**Sources:** PROGRESS (48), (49); `sources/derived/chf_postchf_correlations.md`.

## Acceptance Criteria
- Each gap either sourced (registered in `sources/README.md`) or listed as a carried bracket.
- The 2006 LUT checked against the primary (NUREG/KM-0011 data base or the NED paper) where obtainable.

## Narrative
- 2026-11-08: Opened from the gap list of the CHF write-up. (by @assistant)
- 2026-12-25: No further documents are expected (owner). Each gap that the sources on disk do not close becomes a carried bracket (transient-CHF multiplier 1-2, M_a interpolation, the 2006 LUT as transcribed). After #29 / #40 the cladding path matters only up to the failure criteria, so #39 needs just the E110 burst and oxidation laws; if they are not on disk, #39 uses the Zr-1%Nb thresholds already in `fuel_failure_criteria.md` and closes. (by @assistant)
- 2026-12-25: **Closed (no-further-documents form).** Gap-by-gap status appended as §6.1 of `sources/derived/chf_postchf_correlations.md`, with a B5 table.
  - **2006 LUT checked against the author's own publication:** NUREG/KM-0011 (`ML19029B306.pdf`, by D.C. Groeneveld) Appendix C prints the complete 2006 table. [GRO06T] agrees entry by entry (read by eye from the page images) at P = 6 MPa, all 21 mass fluxes, and P = 7 MPa, G 0–4500, all 23 qualities; other pressures not compared. The "as transcribed" bracket is dropped. The 7 MPa dryout cells (G 2000–3000, X 0.35–0.60) are dark-shaded there (limiting-quality region, rapid change of CHF with quality).
  - Carried brackets: transient CHF multiplier 1–2 (`B4_CHFMUL`); M_a interpolation log-linear (code) vs linear (no option, hard-coded); T_min 411 °C vs ≥ 482 °C; [D]'s scatter (rms 8.7 %) noted as a possible widening of the multiplier's lower end to ~0.91.
  - Recorded, not a B5 dimension: the code uses 41.2 for [D]'s subcooling coefficient while §1.1 had recommended 4.07 as printed; ≤ 2 % at Unit 4's inlet.
  - Closed as negative searches: [D]'s validity range and source report, Osmachkin primary, EPRI/Bowring/Condie–Bengston/Groeneveld 5.7/Groeneveld–Delorme, ATHLET/RELAP5-3D choices, RBMK spacer K3 and ring split K6 (ASSUMPTION = 1), and **E110 burst and oxidation laws** ([HOZ] has thresholds and an embrittlement time only; [NEA10] p. 77 cites Kurchatov E110 burst tests at 900–1400 K, Ref. [149], not on disk).
  - For #39 found on disk: rod He fill 0.5 MPa ([LEI05] p. 9; [ADE98] p. 12) and 1.83 MPa end-of-cycle gas pressure for the standard RBMK-1000 rod at 26 GWd/t ([BIB] p. 14, Table 11). (by @assistant)
