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
- 2026-12-27: `B4_KIN=cpu` merged (30-step loop outputs byte-identical with it unset, checked on spark2; with it on, every printed number equals the GPU run's and only one FGMRES iteration count differs). Measured on strongarm (96 Neoverse-N1 cores, no GPU): thermal-hydraulics scales to about 48 threads (12 threads there equal 5 on spark2) and then flattens; CPU kinetics costs about 21 s a step and is serial (FGMRES with AMG-CG face solves 17.5 s of it), so a full loop run is about 7.6–8 h against 9.3 h on spark2. For this card: the thermal-hydraulics is not the only serial cost off the GPU, and channel-level threading alone tops out at about 6x. A threaded CPU version of the GPU's Jacobi-PCG would be needed to use strongarm for the #41 batch. (by @assistant)
