---
id: 41
status: backlog
priority: Normal
blocked_by: []
tags: [tier-b, uq]
---

# B5: grounding and uncertainty quantification

The scientific goal of Tier B: fuel failure as a prediction with uncertainty. Morris screening then Sobol
on the survivors, a Turing.jl posterior conditioned on recorded data only (t = 0 shapes, the 01:22:30 rod
pattern, the 01:23:43 alarms; the post-AZ-5 record as a check), fuel failure reported as a probability against
the sourced criteria with its sensitivities. Uncertain inputs include burnup placement, starting shape, void
worth (brackets A/B), CPS worth, flow, subcooling, B₄C density, pin peaking, steam volume/τ, Qg, hsh.

**Sources:** `docs/history/TIER_B_WORKPLAN.md` (B5); PROGRESS (47) for the criteria.

## Acceptance Criteria
- An ensemble driver with an asserted memory budget (≤ 64 members on device), the input ranges sourced, Morris results, then Sobol and the posterior.

## Narrative
- 2026-11-08: Carried over from the retired Tier B workplan; the failure criterion there (920 kJ/kg) is superseded by PROGRESS (47)'s 120–325 cal/g set. (by @assistant)
- 2026-11-09: New rod-model brackets from #44 (all generator options; off = byte-identical):
  - `U4_LARDSP=0` (ЛАР without displacer): static AZ-5 ramp peak +407 against +521 pcm nominal (−22 %), the largest rod bracket;
  - `U4_RODDEPTH=sources/derived/karpan_vk_fig3_roddepth.txt` (Karpan depths; 49.1 m of rods against 43.5 m): the (27) refit is equally good (rms 0.0193);
  - `U4_ABSLEN=6` (6 m absorber, 3 m УСП; start-up act).

  Each bracket needs its own (27) refit (`insag7_fig_II9_t0_axburn_fit_f11{nl,kv}.txt`), since the effective burnup is conditioned on the rod state. (by @assistant)
- 2026-11-09 (later), from #44:
  - Karpan depths: static AZ-5 ramp peak +485 against +521 pcm (−7 %), with `tools/a8_ramp.py A8_DEPTH=…`.
  - `U4_ABSLEN=6` is **nil** to 7 s (newton B4 identical to the 6th figure; first static effect at 600 cm of travel, about 14 s). Drop it as a B5 dimension.
  - The АР-channel bottom displacer has no sourced geometry, so it is not a dimension until one is found.
  - Ranking of the rod brackets so far by ramp peak: ЛАР displacer (−114 pcm) > Karpan depths (−36) > rod re-typing (+10) > absorber length (0). (by @assistant)
- 2026-11-10: **The ЛАР displacer decides whether there is an excursion.**
  - Run: `U4_LARDSP=0` newton B4 to 7 s with `B4_CLAMP=1`. Stem `rbmk_unit4_a7_acco668_pc53421d_dev_ax4a638a_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_rt9f0a8fnl`. Its own refit is `…_fit_f11nl.txt` (k 1.025156), with POWER-CHAN in `sources/derived/a8_fit_pchan_f11nl.txt`.
  - Result: power rises slowly to a **peak of 10.05 P0 at 6.39 s** and is falling by 7 s (9.35 P0). E(7 s) is 6.57 GJ, TFmax 809 K and max Eadia 29 cal/g. Every failure criterion in `b4_fuel_…_newton_cl.txt` is zero.
  - Nominal (ЛАР with displacers, same build) gives 244.5 P0 at 5.15 s, 66.76 GJ and 264 cal/g.
  - The static ramp peaks bracket a threshold: +521 pcm gives a prompt excursion, +407 pcm a sub-prompt rise that the rods turn over. The nominal therefore sits **≤ ~110 pcm (≈ 0.2 β) above the no-excursion branch**, and any input of that size can switch the outcome.
  - Such inputs:
    - Karpan depths (−36 pcm static);
    - the CPS worth corrections (`U4_CPSB`, gap 2);
    - void-worth gap 3;
    - rod speed;
    - the TH feedback items of #33.
  - Consequence for B5: the output is bimodal, not a spread around one value. Sampling must resolve the threshold, and the ЛАР case must be weighted by its sources, not 50/50. Those sources are NUREG-1250 p. 2-30 and the exact Karpan water-column count for "with displacer"; for "without", only GRS-121's ambiguous "24 without a displacement part".
  - This is a check, not a selection: the post-AZ-5 record (an excursion) is not used to pick the branch. (by @assistant)
- 2026-11-11: **ЛАР displacer settled (user decision).** NUREG-1250 p. 2-30 and Karpan's exact water-column count outweigh GRS-121's ambiguous "24 without a displacement part". ЛАР carries a displacer, and `U4_LARDSP=0` is **not** a B5 dimension. It stays as a documented sensitivity: it shows the nominal is ≤ ~110 pcm static (≈ 0.2 β) above the no-excursion branch. That margin, not the ЛАР question, is what B5 must resolve, using the remaining sourced brackets (Karpan depths, CPS worth gap 2, void gap 3, rod speed, the #33 TH items). Registered in `sources/README.md` "Displacers by type". (by @assistant)
- 2026-12-25: Card 29 closed (owner decision): the post-AZ-5 drum pressure and flow record is out of scope as a target. It is dropped from B5's conditioning and check lists except as a noted, unexplained mismatch; the +9 s channel-rupture signal likewise. `blocked_by` no longer lists 29. (by @assistant)
- 2026-12-25: **Review: cost and order.** At today's cost (newton ~2 h, loop 4-6 h, about 4 concurrent runs) Morris screening is affordable and Sobol is not.
  - Morris with k = 10 inputs and r = 10 trajectories is 110 runs: about 55 h of wall time on the newton path, about a week on the loop. Each member is a full re-conditioning (refit, POWER-CHAN, deck, t = 0 dump), as in #47.
  - Sobol and the posterior need thousands of runs. They wait for either #42's GPU thermal-hydraulics or an emulator (e.g. a Gaussian process) fitted to runs over the Morris survivors and checked on held-out runs. Decide which when Morris reports; the board did not show this dependency before.
  - The output is threshold-like (#47), so the design must place points on both sides of the excursion line rather than spread them evenly.
  - With no further documents expected (owner, 2026-12-25), the input list is closed: burnup placement family (#36), starting shape (as-printed nominal, untilted bracket: #28, #48), void worth A/B and the sourced ~5 beta (#37), Karpan depths, CPS worth uncertainty on f_ABS / f_DSP, flow (#45), subcooling, B4C density, pin peaking (#34), drum (tau, V) ridge, Qg, hsh, rod speed (ASSUMPTION bracket around 0.4 m/s), transient-CHF multiplier (#35).
  - The owner's aim (2026-12-25) is "a realistic, real-time simulation, not a forensic model". B5 is therefore sized to give the panel a defensible nominal and its spread, not a forensic verdict; if it competes with #42 / #43 / #49 for the machine, ask the owner which goes first. (by @assistant)
- 2026-12-25: **Brackets from closing #32, #35 and #37** (write-ups in `sources/derived/flow_drop_search.md`, `void_worth_definitions.md` and `chf_postchf_correlations.md` §6.1):
  - **Void worth (#37):** A +2.35 β (`U4_VOIDB=0`); B +3.22 β (`U4_VOIDB=1`, nominal); C +5.0 β ≈ 2650 pcm, imposed from the sources ([GRS121] "at least 5 ß" for Unit 4 at low power and ORM ≈ 7; [DYAT] 2.5–3.0 %). C is not built: it needs a multiplier in `tools/compo_voidB.py`. Optional ≈ 6 β (inferred). The radial burnup placement with a high-burnup centre ([GRS121] p. 60) goes to #36, not to the multiplier.
  - **Run-down pump speed (#32):** sourced from [ACC] Fig. 15. Linear from 1.0 at 01:23:04 to 0.75 at 01:23:46.0; 0.77–0.84 at AZ-5, against the model's inferred 0.978. A prescribed-speed option is not implemented. `LOOP_WREC=1` stays the alternative boundary condition.
  - **Other pump inputs (#32):** hsh 1.2 in 1.1–1.5 (ASSUMPTION; `B4_HSH`). Disconnection at 01:23:46.0 / 46.5, with Karpan's 01:23:41.3–41.9 as the alternative. ДРК closure on AZ-5: off nominal, on with a 10–60 s stroke (ASSUMPTION). Cavitation: none, not a dimension.
  - **CHF and post-CHF (#35):** transient multiplier 1–2 (`B4_CHFMUL`; lower end possibly 0.91 for [D]'s 8.7 % scatter); T_min 411 °C vs ≥ 482 °C; M_a interpolation log-linear vs linear (hard-coded, no option). The 2006 LUT now matches NUREG/KM-0011 App. C at 6–7 MPa, so it carries no bracket.
  - **For #39 (not B5 inputs yet):** E110 oxidation as Zircaloy kinetics, Cathcart–Pawel vs Baker–Just (ASSUMPTION); rod cold gas pressure 0.5–1.83 MPa.
  - #37 is now done, but this card's `blocked_by` still lists 37. Left unchanged for the owner. (by @assistant)
- 2026-12-26: Correction of basis for the entry above that gives the nominal as "264 cal/g": that is max adiabatic energy (`b4_shape_*`), an upper bound. On the criteria's own basis (#34, `b4_fuelhot_*`) the nominal has a hottest-rod radial-average enthalpy of 166.6 cal/g at 7 s (bundle 162.5), 34.3 t above 120 cal/g and 0.95 t above 160. Use the hottest-rod basis as the Morris output and carry Eadia beside it. New bracket inputs from #34: the coolant-baseline scaling of the rod factor, and f_out held at the table ends. (by @assistant)
- 2026-12-27: From #48: the axial burnup profile is a first-rank input. Two fits to Fig. II-9 of equal quality (rms 0.019), differing by at most 0.56 % in burnup at the top bundle, give 83.4 against 50.6 P0 and 32.8 against 21.9 GJ in loop mode (static ramp +521.6 against +501.6 pcm). Morris must perturb the axial profile within its fit uncertainty (the 6-term fit's parameter covariance, or the spread of fits at rms within the reading error of Fig. II-9), not hold it fixed. Also from #48 and #50: measured (`fig7`) against power-proportional flow (peak unchanged, −6 % energy); prescribed pump speed (`LOOP_PSPEED=nom`, +14 % peak on the #27 deck). All Morris runs are loop-mode (#30 closed). (by @assistant)
- 2026-12-28: The nominal for the Morris screening is fixed (owner): the #48 deck `…_fig7_…_ax54124b_…_bpl1p7_0p8_rt9f0a8f` in loop mode (50.61 P0, 20.49 GJ, hottest rod 88.9 cal/g). Every perturbed member that changes the burnup map refits the axial file under it; the axial fit uncertainty is sampled separately. (by @assistant)
- 2026-12-28: #31 closed (clamp adopted as the reading; flag members that reach 2000 K) and #50 closed (pump speed bracket `LOOP_PSPEED` nom / 0.77–0.84). Remaining blocker: #36, the clustered-fresh-fuel deck, being built. (by @assistant)
- 2027-01-01: Owner decision: prompt criticality is dropped as a requirement (never measured; may depend on phase changes, channel damage and material relocation outside this model). The study's outputs are the excursion size and the fuel past the failure levels (hottest-rod basis), not whether the core goes prompt critical. Recorded in CLAUDE.md. (by @assistant)
- 2027-01-01: Unblocked (#36 closed with no placement bracket). **Nominal changed (owner): void worth 5 β imposed** (`_vC04f758`, card #51: 141 P0 at 6.93 s, hottest rod 118.6 cal/g at 7 s and 148.9 at 7.93 s, 15.5 t past 120 cal/g). Void worth is a first-rank input with range 3.33 β (computed, `_vB65c86e`: 51 P0, 88.9 cal/g) to 5 β (sourced); the axial burnup profile is the other. Runs on the 5 β nominal should go past 7 s (the peak is at 6.93 s); one did stop at 7.94 s on a channel solve. No placement input. (by @assistant)
