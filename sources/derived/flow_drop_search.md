# The recorded pre-AZ-5 flow drop and the pump inputs: search of the sources on disk (card #32)

Search of 2026-12-25, done under the owner's premise that no further documents will be found. Tags are those
in `sources/README.md`. "p." is the **PDF page**; INSAG-7's printed page is given as "printed" where it
differs (printed = PDF − 10).

How to read this file:
- **READ**: the words or numbers are in the document named, quoted from its text layer or read off its page
  image (said which).
- **INFERRED**: my calculation or judgement; not in any document.

## 1. The question

DREG has each half's pump flow falling −12.3 % (L) / −13.5 % (R) from 01:23:04 to 01:23:40; the loop model
gives −1.1 % for any head curve (PROGRESS (43), (44)). Imposing the record (`LOOP_WREC=1`) needs the leg loss
×1.82 / ×1.94 (PROGRESS (49)). The model's run-down pumps (MCPs 13, 14, 23, 24) follow
a(t) = 1 − 6.0·10⁻⁴ t (a = 0.978 at AZ-5), **inferred from the DREG per-pump flows through the assumed head
curve** (`test/loop_setup.jl` `infer_rundown`, hsh = 1.2), not from a speed record.

## 2. What was searched

| file | pages read | terms |
|---|---|---|
| `INSAG7_IAEA_1992_Chernobyl_update.pdf` [INSAG7] | 17, 18, 61–65, 70–72, 75, 79–80, 86–87, 114–115, 121–124 | cavitation, suction, rundown, flow meters, throttle |
| `ML071690245.pdf` [N1250] | 63–66, 81, 94–110, 116–119, 124–148 (OCR poor; p. 141 Table 4.1 read) | cavitation, NPSH, coastdown, throttle, subcool |
| `ChNPP.pdf` [DYAT] | 20, 21, 30, 32, 35, 40 | кавитац, расход, напор, выбег, недогрев |
| `Н.В. Карпан…VK.pdf` [KARVK] | 11, 12, 16, 17, 19, 21, 32 | ГЦН, выбег, ДРК, кавитац |
| `accidont/chronos.html` [ACC] and its figures `picture12.JPG` (Fig. 12), `picture215.JPG` (Fig. 15, oscillograms) | whole page; figures read from the images | ГЦН, расход, кавитац, обороты |
| `accidont/ENG_datas.html`, `datable.html` | whole | flow, MCP |
| `1-s2.0-S0029549306004626-main.pdf` [MOC07] | 7 | cavitation, NPSH, ns |
| `Dollezhal-…-1980_1.pdf` [D] | 72, 73 (image), 80 | ЦВН, напор, дроссельно-регулирующ, кавитац |
| `TD722_…Smolensk3_1995.pdf` [TD722] | 102, 104, 119, 133, 135, 161, 179 | выбег, кавитац, напорная характеристика |
| `ignalina-rbmk-1500-source-book_compress.pdf` [ALM98] | 41, 81, 95–107, 147 | head, cavitation margin, shut-off, coast-down |
| `FR0200406_osti20241670.pdf` [ZJ02] | 6–9 | pump curve, coast down |
| `GRS_121_eng.pdf` [GRS121], `USP_…pdf` [USP], `INSAG7_RU_Pub913r.pdf`, `KI2916_…pdf` | grep only | cavitation, coastdown, ГЦН |

Not on disk (cited by the sources): INSAG-7 Ref. [31] (MCP designers / Kurchatov, *Analysis of Main Circulating
Pump Performance…*, Rep. 333/1-360-89), Ref. [34] (INEL 1986 simulation), Fletcher et al. 1988, Chan et al. 1988,
NIKIET 1992 *Исходные данные для анализа, ч. 2*, Karpan's report [16]. No ЦВН-7 head–flow curve, no
cavitation curve and no flowmeter accuracy statement was found in any file.

## 3. Findings

### 3.1 The run-down pumps' speed is recorded, and it is about ten times lower than the model infers — READ ([ACC] Fig. 15)

[ACC] Fig. 15 (`picture215.JPG`), "Осцилограммы выбега турбогенератора (относительные единицы)": two light-beam
oscillograms redrawn by the site's author (the originals are not on disk). Events: "A – включение осцилографа,
B – посадка стопорных клапанов, C – отключение секции 8РНА, D – отключение ГЦН, E – погасание лампы
осцилографа, * – момент нажатия кнопки АЗ-5". Intervals printed: B→C 6.6 s; C→D 35.4 s (oscillogram 1),
35.6 s (oscillogram 2); D→E 5.85 s / 5.7 s; a grey arrow "36 сек (по ДРЕГ)" ending at *. Values printed on
the traces (read from the image, zoomed):

| trace | printed values |
|---|---|
| n_тг, turbogenerator TG-8 speed | 1.0 at B, 0.95 at C, 0.8 at E |
| n_гцн, speed of the motor of MCP-13 (a run-down pump) | 0.75 at D, 0.6 at E |
| n_пн, feed pump 3 motor | 0.79 at E |
| U_ст (stator voltage) | 0.78 at E; U_ра, U_рб (sections 8РА/8РБ) 0.82 at E |

The start value of n_гцн is not printed (the trace starts level with the others before B; the scale ticks are
unlabelled on oscillogram 2).

**Timing (INFERRED from the figure, checked against three sources).** By the figure's own pixel scale
(B→C 6.6 s = 98 px), B→* is 36 s, so the "36 s by DREG" arrow is valve closure → AZ-5. Taking B = 01:23:04
(DREG's valve closure) gives C = 01:23:10.6, D = 01:23:46.0, E = 01:23:51.85. These agree with:
- [INSAG7] p. 65 (printed 55), Table I-1: "01:23:10 Design basis accident button was pressed"; "01:23:46
  Disconnection of the first pair of MCPs being 'run down'"; "01:23:46.5 Disconnection of the second pair of
  MCPs being 'run down'" (the DBA button is the МПА key that drops section 8РНА);
- [ACC] chronos: "По осцилограме выбега момент полного исчезновения питания определяется между 01:23:51 и
  01:23:52";
- [DYAT] p. 40: "Опыт должен был закончиться при оборотах около 2 000 в минуту. Не знаю по какой причине, мне
  запомнилось число 2 370 - то ли при взрыве, то ли когда я снова повернулся к приборам" — 2370/3000 = 0.79,
  the n_тг end value (a recollection, not a record).

Conflict: [KARVK] p. 32 puts the МПА key at "01 ч 23 м 6,5с" (01:23:06.5), not 01:23:10; [ACC] chronos says
the МПА key was pressed 6.6 s after the valves (1.3 s after oscillograph start), consistent with Fig. 15.

**Run-down pump speed at AZ-5 (INFERRED).** Linear in time from 1.0 at B to 0.75 at D gives 0.786 at
01:23:40. The TG-8 speed, linear from 0.95 at C to 0.80 at E, is 0.843 at 01:23:40 and 0.821 at D, so the
motor ran ~0.07 below the TG speed at D. Bracket for the run-down speed at AZ-5: **0.77–0.84, nominal 0.79**.
The model's inferred a(36 s) is 0.978; its slope 6.0·10⁻⁴ s⁻¹ against ~6·10⁻³ s⁻¹ here.

**What that speed does to the flow (INFERRED, crude).** A half-loop with two grid pumps (a = 1) and two run-down
pumps at speed a on one common pressure rise, the model's head curve h = hsh a² − (hsh−1) v², and the rest of the
circuit as a single quadratic resistance fixed by the initial state (7400 m³/h per pump at a = 1; static heads
ignored):

| hsh | a = 0.978 (model) | a = 0.84 | a = 0.79 | a = 0.77 |
|---|---|---|---|---|
| 1.1 | −1.2 % | −10.0 % (run-down pumps at zero flow) | −10.0 % (zero) | −10.0 % (zero) |
| 1.2 | −1.1 % | −10.2 % | −14.7 % | −16.3 % |
| 1.35 | −1.1 % | −9.3 % | −12.8 % | −14.4 % |
| 1.5 | −1.1 % | −8.9 % | −12.1 % | −13.5 % |
| 2.0 | −1.1 % | −8.5 % | −11.4 % | −12.5 % |

(total half-loop flow change; the a = 0.978 column reproduces the loop model's −1.1 %, which is the check on this
sketch.) With the recorded speed the total falls **−9 to −16 %** for every head curve, against DREG's −12.3 /
−13.5 % and the two narrative statements below. So the missing flow drop is most likely an artefact of
inferring the run-down speed from the flows, not a missing resistance or head loss: no circuit parameter needs
to change.

What this sketch does **not** reproduce is the per-pump split. With a common header the grid pumps should rise
to 8.2–13.3 ·10³ m³/h and the run-down pumps fall to 0–5.4; DREG has the grid pumps roughly flat (01:23:04–45: L1 6.0–7.9,
L2 6.4–7.4, R1 7.3–8.1, R2 5.9–6.7 ·10³ m³/h, scattered, no trend) and the run-down pumps at 5.2–6.1 at 01:23:39–45 (`dreg_mfcc_full.csv`). For
identical centrifugal pumps on one discharge pressure that combination is not possible at a ≈ 0.8 with any
monotone head curve (a pump at 0.79 speed delivering 0.8 of a full-speed pump's flow would need
H(1, 7.2) ≈ 1.6 H(1, 7.0) by the affinity laws). Either the per-pump flowmeters of the run-down pumps read high, or
their speed was higher than Fig. 15's MCP-13 trace, or the hydraulics differ (per-pump discharge losses do not
fix it: with the recorded ratio, run-down/grid flow 0.81 > a, they make the shared pressure rise negative). The sources give no flowmeter accuracy. The steeper curves
(hsh ≥ 1.35) come closest to the recorded split, and hsh = 1.1 stalls the run-down pumps, which the record
contradicts. INSAG-7 p. 17 (printed 7) "Each pump has a capacity of 5500 to 12000 m3/h" is exceeded by the
grid pumps in the sketch only for hsh ≤ 1.2 at a ≤ 0.79. These are checks, not a basis for choosing hsh.

### 3.2 The flow drop itself — READ

- [INSAG7] p. 75 (printed 65): "The rotational speed and delivery of the MCPs powered from turbogenerator No. 8,
  which was being run down (MCPs Nos 13, 14, 23 and 24), were reduced. Delivery of the other MCPs (MCPs Nos 11,
  12, 21 and 22) was slightly increased. The total coolant flow rate began to fall. Thirty-five seconds after the
  start of the transient it had fallen by 10-15% of the initial value." and: "This stage of the process has been
  mathematically modelled by experts in the USSR [32] and in the USA [34], The theoretical predictions of the
  integral parameters agree well with the values actually recorded."
- [DYAT] p. 30: "Со снижением оборотов генератора … снижается частота электрического тока, обороты и расход
  циркуляционных насосов, запитанных от выбегающего генератора. Расход другой четверки насосов немного
  возрастает, но общий расход теплоносителя за 40 секунд снижается на 10...15%."
- [KARVK] p. 12: "Уменьшение расхода по КМПЦ за счет уменьшения оборотов выбегающих ГЦН…"
- [N1250] p. 141, Table 4.1, 01:23:21: "As four pumps coasted down, the flow dropped, void and power increased"
  (qualitative; OCR poor elsewhere on the page).

Two sources say the grid pumps' delivery rose slightly, which the model does and the DREG per-pump table does
not show (3.1). Both attribute the drop to the run-down pumps' falling speed; neither gives a speed.

### 3.3 Cavitation — READ; negative for the run-down window

- [INSAG7] p. 70 (printed 60), on Ref. [31]: "It was established that the lowest MCP cavitation margin occurred
  at 01:23:00, i.e. approximately 40 s prior to the runaway of the reactor, but that it was higher than that at
  which a disruption in circulation of the MCPs could take place."
- [INSAG7] p. 87 (printed 77): the flow rates of certain MCPs exceeded the 6500–7000 m³/h limit "but did not cause
  cavitation of the pumps, as is evident from the DREG program printout and is confirmed by the studies carried
  out by the Mechanical Engineering Experimental Design Office and other organizations. Reference [31] points
  out that 'both the pumps being run down and those not being run down maintained a steady water supply, even
  during the runaway and destruction of the reactor.'"
- [INSAG7] p. 18 (printed 8): "There remain questions of whether pumping capability deteriorated further during
  this period … The report by the Commission … refers to studies which concluded that the pumps did not
  cavitate." Also: "at the higher flow rate, the margin to pump cavitation was also reduced."
- [DYAT] p. 35: "объективно системой контроля зарегистрирована исправная работа всех насосов без признаков
  срыва и кавитации до самого взрыва реактора."
- [ACC] chronos, state at 01:23:00: "Температура воды на входе в ГЦН 280.8/283.2 С. Состояние опасное с точки
  зрения возможности кавитации ГЦН и вскипания теплоносителя на входе в активную зону." and, for the run-down:
  "Расчеты, выполненные впоследствие во ВНИИАЭС, показывают, что недогрев на входе в ГЦН и в ТК возрастает.
  Минимальным он был за 2 мин. до этого."
- [MOC07] p. 7 (secondary model): pump inlet 6.542 MPa and 277.9 °C (his calculation; DREG has 281 °C), "Hsv is
  calculated as 57.285"; "The NPSH requirement of the pump is 23 m"; "Since the net positive suction head is
  increasing during the pump coast-down … there are enough margins to cavitation"; "There is no symptom that the
  cavitation may occur in the pump."
- [D] p. 73 (read from the page image): "Расход воды через реактор можно регулировать двумя способами: изменением
  степени открытия дроссельно-регулирующих клапанов, установленных на напоре каждого ГЦН, а также изменением
  степени открытия канальных запорно-регулирующих клапанов. На номинальном уровне мощности
  дроссельно-регулирующие клапаны открываются полностью, на мощности менее 150 МВт (эл.) для обеспечения
  необходимого запаса до кавитации расход воды через ГЦН поддерживается в пределах 6000—7000 м³/ч."
- [ALM98] Table 5.6 (RBMK-1500 CVN-8): NPSH margin 23 m (already in `b3b_loop_data.md`).

INFERRED: with the recorded 281 °C at the pump inlet and ~64–65 kgf/cm² in the drums, the NPSH margin is within
the ±1 kgf/cm² (gauge/absolute) and ±1–2 K uncertainties of the record, so it cannot be computed from DREG.
The sources that examined it (the pump designers via [31], VNIIAES via [ACC], [MOC07]) all say the margin was
lowest before 01:23:04 and rising during the run-down. Cavitation is therefore **not** taken as the cause of
the flow drop and is not a B5 dimension.

### 3.4 The pumps after AZ-5 — READ

- Run-down pumps disconnected from TG-8 at 01:23:46 and 01:23:46.5 ([INSAG7] p. 65, printed 55); Fig. 15's D at
  35.4 s after C (3.1). MCP-13's motor speed falls 0.75 → 0.6 in the 5.7–5.85 s after D ([ACC] Fig. 15).
- [ACC] chronos: "Включение в работу дизель-генератора и ступенчатый набор нагрузки закончилось к 01:23:44 и в
  течение этого времени электороснабжение указанных ГЦН осуществлялось за счет выбега турбогенератора."
  DREG notes ([ACC] chronos): 01:23:43 "расходы через каждый из ГЦН нормальны"; 01:23:45 "расходы через каждый
  ГЦН нормальны"; 01:23:47 "уменьшение расходов через ГЦН, до нуля в выбегающих ГЦН и на 30%-40% в остальных";
  01:23:48 "восстановление расходов через ГЦН до нормальных".
- **Conflict on the disconnection time.** [KARVK] p. 19: NIKIET (1992) found "не обнаружено причин, вызывающих
  отключение ГЦН собственными защитами", and in 1995 "отключение ГЦН осуществили защиты первой ступени по
  минимальному напряжению"; Karpan argues against undervoltage ("напряжение на секциях 8РА и 8РБ было не менее
  84% от номинальной величины") and proposes a disconnection "в промежутке 1.23.41,3 - 41,9с" when the flow fell
  to a 5000 m³/h setpoint. That is his reconstruction ("наиболее вероятной причиной … могла быть"); DREG still
  has 5.2–6.0 ·10³ m³/h on all four run-down pumps at 01:23:43 and 01:23:45 (`dreg_mfcc_full.csv`), which favours
  INSAG-7's 01:23:46.
- **ДРК closure after AZ-5.** [KARVK] p. 19: "На блоке № 4 было реализовано проектное решение об автоматическом
  прикрытии ДРК работающих ГЦН после срабатывания АЗ-5 … Автоматическое прикрытие ДРК производилось по сигналу
  АЗ-5 при наличии подтверждающего сигнала о снижении мощности реактора до 20% и ниже"; "После нажатия кнопки
  АЗ-5 в 01.23.39, при мощности реактора около 6% ДРК пошли на закрытие." No stroke time is given anywhere on
  disk. [INSAG7] p. 17 (printed 7) confirms a flow control valve and a check valve on each pump's discharge.
- Grid pumps (11, 12, 21, 22): on the external supply; all power lost 01:23:51–52 ([ACC]), after the model's
  7 s window.
- [TD722] p. 133 (Smolensk-3, different event): "время выбега ГЦН при постоянном давлении составляет 25 с (с
  учетом инерции крыльчатки и роторов насосов и двигателя)" — a check on the free coastdown with the sourced
  J = 3741 kg·m².

### 3.5 The head curve — negative search

No ЦВН-7 (or CVN-8) head–flow, torque or cavitation curve is on disk. What exists: the rated point (8000 m³/h,
203 m, [D] p. 80; 200 ± 20 m, [ALM98] Table 5.6; "2.22 m3/s at a head of 1.962 MPa", [ALM98] p. 81), the specific
speed (ns 0.0843, [MOC07] p. 7), [INSAG7] p. 17's "capacity of 5500 to 12000 m3/h", and [ZJ02] p. 6's statement
that APROS fits "a parabola … to the given maximum head, nominal head and nominal volumetric flow" (no values).
hsh stays an ASSUMPTION.

## 4. Conclusion for card #32

- **Mechanism (sourced, magnitude inferred):** the run-down pumps were at ~0.79 (0.77–0.84) of rated speed at
  AZ-5 by [ACC] Fig. 15, not 0.978. With that speed the model's own pump equations give a −9 to −16 % total flow
  drop for any head curve (crude sketch, 3.1), matching DREG's −12/−14 % and the "10–15 %" of [INSAG7] p. 75 and
  [DYAT] p. 30. No fitted resistance is needed. To be confirmed in the loop model (not run here): drive pumps
  3, 4 by a prescribed speed table from Fig. 15 (`loop_step!` already accepts a speed in rad/s per pump)
  instead of `infer_rundown`, and rerun the 36 s TH-only pre-run.
- **Residual (unexplained):** the DREG per-pump split (grid pumps flat, run-down pumps ~0.76 of initial) is not
  compatible with a common header at that speed; the per-pump flowmeters are the likeliest suspect, but no
  source on disk says so.
- **Cavitation:** negative (3.3).
- `LOOP_WREC=1` stays as the alternative boundary condition (owner, 2026-12-25).

## 5. B5 inputs

| name | nominal | bracket | basis | where it enters |
|---|---|---|---|---|
| run-down pump speed history, pre-AZ-5 | linear 1.0 (01:23:04) → 0.75 (01:23:46.0) | speed at AZ-5 0.77–0.84 | **sourced**: [ACC] Fig. 15 (MCP-13 n_гцн 0.75 at D; TG-8 n_тг 0.95 at C, 0.8 at E); linear interpolation INFERRED | today `b4_coupled.jl` `rundown(tabs)` uses `infer_rundown`'s kfit; a prescribed-speed option is **not implemented** |
| run-down pump speed, inferred from flows (old method) | kfit(hsh) | — | superseded by the row above; keep only as a comparison | `infer_rundown` (`test/loop_setup.jl`) |
| boundary condition alternative | pumps by speed | `LOOP_WREC=1` (recorded flow imposed) | owner decision 2026-12-25 | `LOOP_WREC` |
| hsh, shut-off head / rated head | 1.2 | 1.1–1.5 | **ASSUMPTION** (no curve on disk); checks in 3.1 favour ≥ 1.35 for the per-pump split and exclude stalling at 1.1 — not used to choose | `B4_HSH` → `PumpParams.hsh` |
| torque law | constant efficiency | — | **ASSUMPTION** (no torque curve on disk); check: Fig. 15's 0.75 → 0.6 in ~5.8 s after D | `pump_torque` (`src/Loop.jl`) |
| run-down pumps' disconnection | 01:23:46.0 / 46.5 (+6.0 / +6.5 s after AZ-5), then free coastdown on J | 01:23:41.3–41.9 ([KARVK], his reconstruction) | **sourced** ([INSAG7] p. 65; [ACC] Fig. 15); alternative ASSUMPTION-grade | not implemented (pumps stay on a(t) to 7 s); `pumpmode = :coast` exists |
| grid pumps after AZ-5 | constant speed to 7 s | — | **sourced** (power lost 01:23:51–52, [ACC]) | `pumpmode = :grid` |
| ДРК (pump discharge throttle) closure on AZ-5 | no effect within 7 s | closure starting 01:23:39 with a stroke of 10–60 s | logic **sourced** ([KARVK] p. 19); stroke time **ASSUMPTION** (not on disk) | not implemented (would be a leg-loss ramp after AZ-5) |
| pump cavitation | none | — | **sourced** negative (3.3) | — |
| coastdown time check | 25 s at constant pressure ([TD722] p. 133, Smolensk-3) | — | sourced check, not an input | — |
