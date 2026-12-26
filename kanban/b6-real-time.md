---
id: 42
status: backlog
priority: Normal
blocked_by: []
tags: [tier-b, infra, gpu]
---

# B6: real-time engine

Profile and batch the TH on the GPU; fixed Δt (~10 ms) with sub-cycling in the excursion. Gate: ≥ 1× real
time for the full core through a 7 s AZ-5, with the state exposed for Tier C. Today a loop run takes hours.

**Sources:** `docs/history/TIER_B_WORKPLAN.md` (B6).

## Acceptance Criteria
- Profile of the coupled step; a GPU TH path verified against the CPU Newton path; the real-time gate measured.

## Narrative
- 2026-11-08: Carried over from the retired Tier B workplan. (by @assistant)
- 2026-12-25: Review: a 7 s transient takes ~2 h on the newton path, so the gate is a speed-up of about 1000x. The kinetics is already on the GPU; the cost is the per-channel Newton solve on 5 CPU threads (dense 86x86 LU per channel). First step is the profile this card asks for; the candidate design is all 1661 channels batched on the device (batched banded or dense LU), verified against the CPU Newton path. Given the owner's aim (2026-12-25: a realistic real-time simulation), this card is on the main line to the goal, not an afterthought to B5; #41's Sobol stage also depends on it. (by @assistant)
