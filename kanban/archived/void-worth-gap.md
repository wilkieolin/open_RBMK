---
id: 37
status: done
priority: Normal
blocked_by: []
tags: [tier-a, neutronics, sourcing]
---

# Void worth: the core's void worth is about half the sourced value

Gap 3 of PROGRESS (34): the 01:23 state's core void worth is +2.35 β (bracket A) / 3.22 β (bracket B)
against ~5 β sourced (INSAG-7 p. 83, p. 36; Malko). PROGRESS (36) left it "a source question". It is one of
the B5 inputs (brackets A/B).

**Sources:** PROGRESS (30), (31), (34), (36).

## Acceptance Criteria
- The sourced ~5 β traced to its definition and state (burnup, xenon, rod state, what is voided), and compared like with like; or a bracket for B5 stated with its basis.

## Narrative
- 2026-11-08: Opened from PROGRESS (34)/(36). (by @assistant)
- 2026-12-25: No further documents are expected (owner). Finish this as a like-with-like statement from the sources in hand (INSAG-7 pp. 36, 83; [TD722] p. 64: a core value near equilibrium burnup with additional absorbers), then fix the B5 bracket: A (2.35 beta), B (3.22 beta), and an upper member scaled toward the sourced ~5 beta, labelled as such. #47 run 1 shows the void worth changes the size of the excursion by a factor ~2 but not, alone, whether it happens. (by @assistant)
- 2026-12-25: **Closed: the "~5 β" traced to its definition and state; like with like, the model is short; bracket fixed with an upper member imposed from the sources.** Write-up: `sources/derived/void_worth_definitions.md`.
  - Definition: the reactivity of complete evaporation of the water in the fuel channels ([GRS121] pp. 41, 56; INSAG-7 p. 3 printed "a total loss of coolant"; [DYAT] Fig. 16.2 ρ(γ) to γ → 0). That is the model's quantity (0.74 → 0.02 g/cm³ in every fuel channel, CPS water kept).
  - State: two sources address the accident state itself. [GRS121] p. 100 printed: "Unit 4 in a state of low power and with an operational reactivity margin (ORM) of about 7 control rods was at least 5 ß". [DYAT] p. 151: "существовавший паровой эффект реактивности 2,5...3,0%"; its Fig. 16.2 curve 2 reaches ≈ 2.4 % at γ → 0. The model's state is the same (200 MW, the 01:22:30 rod pattern, ORM ≈ 7–8, one additional absorber). Short by ×2.1 (A) / ×1.55 (B) in β; ×2.0–2.4 / ×1.5–1.8 in Δρ, which avoids the unknown source β_eff (none is on disk).
  - Unit 4's own figures: 5.2 β_eff at 3100 MW, ORM ≈ 30, evaluation printed "24.04.84" ([KARVK] p. 42); 1.29 β, the station's pre-accident figure ([DYAT] p. 32), which Dyatlov calls wrong. INSAG-7 p. 36 printed: 4.9–5.3 β measured on 1.8 % cores, "approached +5β_eff" for 2 % fuel at ORM 26–30, all above 50 % power.
  - Direction of the differences: fewer rods means a larger void effect (Laletin via [DYAT] p. 150: 0.5 % per 25 rods; [GRS121] Fig. 7-1: 4.95 → 4.25 β from 30 to 45 ORM). The model already has the low-ORM state, so this does not explain its deficit. The one sourced difference in the gap's direction is radial burnup placement: [GRS121] p. 60 puts ~75 % of assemblies at 12–15 MWd/kgU "mainly located in the central part", while the model is flat radially. From the OpenMC lattice curve I estimate ×1.2–1.5 (inferred). This belongs to #36, which has not used this statement yet.
  - B5 bracket: A +2.35 β (`U4_VOIDB=0`); B +3.22 β (`U4_VOIDB=1`, nominal); **C +5.0 β ≈ 2650 pcm**, B's correction scaled, labelled "imposed from the sources, not computed". C is **not built**: it needs a multiplier in `tools/compo_voidB.py`, keyed into the stem, and the pinned-pair gate. An optional extension to ≈ 6 β comes from Unit 4's 5.2 β moved to ORM ≈ 7 (inferred). (by @assistant)
