# The "~5 β" void worth: what the sources define and measure, against the model's +2.35 / +3.22 β (card #37)

Search of 2026-12-25, under the owner's premise that no further documents will be found. Tags are those in
`sources/README.md`. "p." is the **PDF page**; INSAG-7's printed page (PDF − 10), which PROGRESS (30)/(35) quote
as "p. 36" and "p. 83", is given as "printed".

- **READ**: quoted from the text layer or read off the page image (said which).
- **INFERRED**: my calculation or judgement; not in any document.

## 1. What the model's numbers are (from PROGRESS (30), (31), (35))

| | bracket A | bracket B |
|---|---|---|
| core void worth, 01:23 state | +1242 pcm = **+2.35 β** | +1702 pcm = **+3.22 β** |
| how measured | DONJON k-eigenvalue with every fuel channel's coolant density pinned at 0.74, then 0.02 g/cm³ (`U4_VOIDFB=0`, Doppler live, power and fuel temperature unchanged); CPS-channel water unchanged | same, with the fuel COMPO's void dependence corrected to OpenMC's lattice value (`U4_VOIDB=1`, `_vB65c86e`, `tools/compo_voidB.py`) |
| state | 200 MW; rods at the 01:22:30 pattern (INSAG-7 Fig. II-6, 43.5 m inserted, ORM ≈ 7–8 rods); one additional absorber; xenon as lumped into the fitted axial burnup; burnup flat radially, mean 10.9 MWd/kgU, axial shape fitted to Fig. II-9 | same |
| β used | 0.00529 (OpenMC β_eff, PROGRESS (35)) | same |
| pcm | Δρ = Δk/(k₀k₁) (k 1.027292 → 1.040571 for A) | |

## 2. What the sources say — READ

| # | source, page | value | definition / state as stated |
|---|---|---|---|
| S1 | [GRS121] p. 113 (printed 100), §7.1.1 | "**at least 5 ß**" | "A short time before the accident the positive void effect of reactivity in the Chernobyl Nuclear Power Plant, Unit 4 in a state of low power and with an operational reactivity margin (ORM) of about 7 control rods was at least 5 ß." |
| S1a | [GRS121] p. 56, §2.3.1 | "at least 5 ß" | "Immediately prior to the start of the test the void effect, i.e. the reactivity increase with a complete evaporation of the coolant in the pressure tubes, in Unit 4 was at least 5 ß. At this point of time the core was practically completely filled with water, almost all control rods had been withdrawn and the power level was very low." |
| S1b | [GRS121] p. 41 | −0.2 β → "about +5 ß" | "the reactivity change upon complete evaporation of the water determined on the basis of the measurements was -0.2 ß in the first core with about 200 stationary absorber rods. For an average burnup of about 10 MWd/kg and without the stationary absorber rods the void effect increased to about +5 ß." |
| S1c | [GRS121] p. 113, Fig. 7-1 (read off the image) | void reactivity coefficient ×10² in β per vol-% void at ~0–1 additional absorbers: **≈ 4.95 (30 ORM), ≈ 4.25 (45 ORM)**, ±0.1 reading | "Void reactivity depending on the number of additional absorbers", RBMK-1000; per vol-%, so ×100 % void = 4.95 β / 4.25 β (INFERRED arithmetic) |
| S1d | [GRS121] p. 60 | — | Unit 4 "was in a transitional state from the first load to the equilibrium core (with an average burnup of 10.3 MWd/kg). Here it is significant that the burnup of approx. 75 % of the fuel elements mainly located in the central part of the core was 12 to 15 MWd/kg. The void coefficient in the central area of the core thus clearly ranged above the value of an equilibrium core and was thus higher than usual." |
| S2 | [DYAT] p. 151 | "существовавший паровой эффект реактивности **2,5...3,0%**" | the accident state (text). Fig. 16.2 (read off the image): ρ against coolant density γ; curve 2, "действительная зависимость в момент аварии 26 апреля 1986 г.", rises nearly linearly from 0 at γ = 0.75 to **≈ 2.4 %** at γ → 0; curve 1 ("проектные расчеты") peaks ≈ 0.9 % near 0.4 g/cm³ and is negative at γ = 0; the text: "выбег реактивности при изменении плотности до 0,4 г/см³ составляет 2 β_эфф" (curve 1). Curve 2 attributed to V. Ivanov (IAE), "подтверждена измерениями после" |
| S2a | [DYAT] p. 150, citing Laletin, *Атомная энергия* 74(3), 1993 | — | "изменение ОЗР на 25 стержней изменяет паровой эффект на 0,5%. Следовательно, семь стержней добавили 0,14%" (lower ORM, larger void effect) |
| S3 | [KARVK] p. 42 (Unit 4 log, entries for 24 April under 3100 MW, ORM 29–30.1) | **5.2 β_eff** | "Отделом ядерной безопасности … проводились измерения парового эффекта реактивности af по штатной программе. Результаты измерений были оценены сразу, но протокол измерений оформить до аварии не успели. Оценка величины парового эффекта реактивности, выполненная 24.04.84 г., дала значение af = 5,2 βэфф." (The date is printed "24.04.84"; the surrounding entries are 24.04.86. I do not correct it.) |
| S4 | [DYAT] p. 32 (and p. 43, p. 124) | **+1.29 β** (pre-accident, station figure); +5 β (after) | "Вот последние данные, полученные оперативным персоналом для руководства в работе: αφ=+1,29 β и αN=-1,7×10-4 β/МВт. После аварии на других блоках станции измерили паровой эффект и получили … αφ=+5 β." p. 32: "паровой эффект реактивности в 1,29 при действительном в 5 Отдел намерял по их методике." p. 124: "5-6 βэфф, намеренную после аварии"; p. 136: "положительный паровой эффект при обезвоживании активной зоны составляет 5-6 β" |
| S5 | [INSAG7] p. 46 (printed 36) | +5.1 / +4.9 / +5.3 β_eff; "approached +5β_eff" | measured, 1.8 % fuel, "as a function of fuel burnup and removal of additional absorbers (AA)": Leningrad-1 −0.22 (211 AA) → +5.1 (32 AA); Chernobyl-1 −0.16 (215 AA) → +4.9 (39 AA); Chernobyl-2 −0.38 (179 AA) → +5.3 (40 AA). 2 % fuel: "as fuel burnup increased to 1100-1200 MW·d/t per fuel assembly and with an authorized operating reactivity margin (ORM) corresponding to 26-30 manual control rods, the void coefficient of reactivity approached +5β_eff. There were similar fuel burnups at Chernobyl Unit 4 before the accident." And: "all the aforementioned data relate to reactor power levels which are higher than 50% of the nominal level. There were no calculations or experimental data on the value of α_φ for power levels of less than 50%". ("MW·d/t per fuel assembly" as printed; INFERRED: 1100–1200 MW·d per assembly of 0.1147 t U is 9.6–10.5 MWd/kgU, PROGRESS (35)'s "≈ 10".) |
| S6 | [INSAG7] p. 13 (printed 3) | +(4–5) β | calculated after the accident: "the effect on reactivity of a total loss of coolant was -2β for a fresh fuel load and +(4-5)β for the steady state refuelling regime"; void coefficient +(2.0–2.5)·10⁻⁴ %⁻¹ (δk/k) for the steady-state regime |
| S7 | [INSAG7] p. 47 (printed 37) | +5 β_eff | "according to calculations made in 1980, 1985 and 1987, when the water in the core is replaced by steam, there is an increase in positive reactivity to +5β_eff [17]" (the design-basis calculation had a maximum of +2 β_eff and then negative) |
| S8 | [INSAG7] p. 93 (printed 83), quoting Ref. [46] (Volkov 1987) | "(5βeff)" | "the large void reactivity effect (5βeff)"; no state given |
| S9 | [INSAG7] p. 115 (printed 105), Table II-I, Unit 4 design characteristics | +2.0·10⁻⁴ (δk/k) per % void | "Void coefficient of reactivity α_φ at the working point"; a differential coefficient at the rated working point, not a full-voiding effect |
| S10 | [TD722] p. 64, Table 6 (Leningrad) | (4–5) β | "Равновесные" core conditions, period of the first azimuthal harmonic 2–6 min; "Пуск (начало кампании)": 0. The register adds: 1.8 % fuel, with additional absorbers |

Not found on disk: Malko's "up to 5 β_eff" (PROGRESS (30) quotes it; no Malko text is among the files —
KURRI-KR-79 on disk is Pavlovych's paper); INSAG-7 Ref. [17] and [46]; Laletin 1993; any β_eff value for an
RBMK-1000 core (grep of [D], [TD722], [INSAG7], [GRS121], [DYAT], [N1250], [AECL88] found none).

## 3. Like with like

**Definition.** S1a and S1b define the void effect as "the reactivity change upon complete evaporation of the water
… in the pressure tubes"; S6 "a total loss of coolant"; S7 "water in the core is replaced by steam"; S2 is ρ(γ)
down to γ → 0. The model's 0.74 → 0.02 g/cm³ in every fuel channel, CPS water kept, is the same quantity
(INFERRED: the residual 0.02 g/cm³ and the CPS circuit being separate do not change that; the Unit 4 start-up act,
[DYAT] pp. 80–84 as registered, gives CPS-circuit voiding separately, +0.1 β).

**State.** Only S1 and S2 describe the accident state (low power, ORM ≈ 7, Unit 4, the night of 25–26 April);
S3 is Unit 4 a day or two earlier at full power and ORM ≈ 30; S5, S6, S7, S10 are other or generic cores at
> 50 % power or in calculation. S9 is a different quantity.

| | ours, A / B | S1 GRS-121 | S2 Dyatlov | S3 Karpan (Unit 4) | S5 INSAG-7 (2 % fuel) |
|---|---|---|---|---|---|
| unit, date | Unit 4, 01:23 | Unit 4, just before the test | Unit 4, the accident | Unit 4, 24 Apr (printed "84") | second-generation units |
| power | 200 MW | "very low" | low | 3100 MW | > 50 % |
| ORM (rods) | ≈ 7–8 (01:22:30 pattern) | ≈ 7 | ≈ 8 (p. 150) | 29–30 | 26–30 |
| additional absorbers | 1 | ("without") | 1 | 1 | not stated |
| burnup | flat radial, 10.9 mean | 10.3 mean, 75 % at 12–15 "mainly … central" | — | same core | 1100–1200 MW·d/assembly |
| xenon | 01:23 field (lumped in fit) | after the power reduction | same | equilibrium at power | at power |
| what is voided | fuel channels | "coolant in the pressure tubes" | coolant (ρ vs γ) | — (station program) | — |
| method | DONJON (A) / OpenMC-corrected (B) | "on the basis of the measurements" | IAE calculation, "confirmed by measurements after" | station measurement, protocol not completed | measurements |
| value, β | **2.35 / 3.22** | **≥ 5** | 2.5–3.0 % (≈ 4.7–5.7 β at our β, INFERRED) | **5.2** | → 5 |
| value, pcm | 1242 / 1702 | ≥ 2645 at our β (INFERRED) | 2500–3000 | 2750 at our β (INFERRED) | |

**What remains different, and its direction.**
1. *ORM.* Two sources give the same sign and a similar size: fewer rods inserted → larger void effect. S2a:
   0.5 % per 25 rods (≈ 0.95 β at our β); S1c: 4.95 → 4.25 β from 30 to 45 ORM (≈ 0.05 β per rod). INFERRED: S3's
   5.2 β at ORM 30, moved to ORM ≈ 7 at either slope, is ≈ 6 β. The model's state already has the low-ORM rod
   pattern, so this is not a reason for its deficit.
2. *Burnup placement.* S1d puts ~75 % of the assemblies at 12–15 MWd/kgU "mainly located in the central part";
   the model's radial burnup is flat at the mean. The lattice void worth rises steeply with burnup (OpenMC: 837 /
   1499 / 2321 / 3671 pcm at 5 / 10 / 15 / 20 MWd/kgU, PROGRESS (35)). INFERRED: weighting the high-importance
   centre at 12–15 instead of 10.9 would raise the core value by roughly ×1.2–1.5. This is the one sourced
   structural difference that moves the model toward the sources without any fitting; it belongs to the
   burnup-placement family (#36), which did not yet use S1d.
3. *Method.* For Unit 4 itself the sources give 1.29 β (S4, the station's pre-accident method, later disowned
   by Dyatlov as wrong) and 5.2 β (S3, the same department's last evaluation). The in-plant figures are
   method-dependent by a factor up to 4, and all are at > 50 % power (S5's caveat).
4. *β.* The sources state β-multiples without the β_eff they used; none is on disk. S2's percentages avoid that:
   2.5–3.0 % against the model's 1.24 % (A) / 1.70 % (B) is ×2.0–2.4 / ×1.5–1.8.
5. *Lattice method.* A → B (DRAGON → OpenMC lattice) is already the bracket (PROGRESS (31)).
6. *Xenon.* [DYAT] p. 150: xenon and rods, "равносильно влияя на коэффициент размножения, действие на паровой
   коэффициент оказывают не одно и то же" — no number; the direction of the xenon effect is not stated in any
   source on disk.

**Conclusion.** The "~5 β" is, in the two sources that address the accident state (S1, S2), the full-voiding
reactivity of the fuel channels at low power and ORM ≈ 7 — the same quantity and the same state as the model's.
The model is short by ×2.1 (A) / ×1.55 (B) in β, ×2.0–2.4 / ×1.5–1.8 in Δρ. Of the differences above, only the
radial burnup placement (S1d) is both sourced and in the direction of the gap; it is not built. Per the owner's
premise the gap is closed as a bracket, not as a fit.

## 4. B5 inputs

| name | nominal | bracket | basis | where it enters |
|---|---|---|---|---|
| core void worth, member A | — | +2.35 β (1242 pcm) | computed, DRAGON lattice (PROGRESS (30)) | `U4_VOIDB=0` (default COMPO) |
| core void worth, member B | **+3.22 β (1702 pcm)**, the band-B decks | — | computed, OpenMC-corrected lattice (PROGRESS (31)) | `U4_VOIDB=1` → `_ACompoVB`, stem `_vB65c86e` |
| core void worth, member C (upper) | — | **+5.0 β ≈ 2650 pcm** at β = 0.00529, i.e. B's void correction scaled so that the pinned 0.74 → 0.02 pair gives 2650 pcm (≈ ×1.55 on B's total, ≈ ×2.1 on A's) | **sourced value imposed, labelled as such** (ASSUMPTION that the shape of ρ(γ) is B's): S1 "at least 5 ß" for the accident state; S2 2.5–3.0 %; S3 5.2 β; S5–S8 | **built 2026-12-28 (card #51)**: `tools/compo_voidB.py --mult 1.535` (`_ACompoVBm1p535`, generator `U4_VOIDBM=1.535`, stem key `_vC04f758`, export `tierb_xs_08a6a656`); the multiplier was found by calculation (m = 1 gives 3.332 β on the nominal family, 1.5 gives 4.892 β, 1.535 gives 5.001 β) and is on B's void correction, not on the total |
| (optional extension of C) | — | ≈ 6 β | INFERRED: S3 corrected from ORM 30 to ≈ 7 by S1c / S2a | as C |
| radial burnup placement with a high-burnup centre | flat radial (nominal) | 75 % at 12–15 MWd/kgU in the centre | **sourced statement** S1d (no map); a placement, so it goes to #36, not into the void-worth multiplier | `U4_BURNMAP` family (#36) |

Notes for B5 (#41): #47 run 1 found void bracket A still gives an excursion (109 P0 against 244.5 nominal), so the
void worth sets the size by ~×2 but not, alone, whether it happens; member C will enlarge it. Member C must carry
its label in every output ("void worth imposed from the sources, not computed"). S4's 1.29 β is not a bracket
member: it is a superseded station figure for full power, below the computed A.

**2027-01-01 (owner decision, card #51):** member C (5 β imposed) is the default of the nominal deck; member B (3.33 β computed on the nominal family) is the lower bracket. Card #36 found no sourced burnup placement that raises the computed worth (dispersed fresh fuel: 3.391 β, and refuted by the t = 0 record).
