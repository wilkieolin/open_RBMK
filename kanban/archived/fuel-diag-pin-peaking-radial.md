---
id: 34
status: done
priority: Normal
blocked_by: []
tags: [tier-b, fuel]
---

# Fuel diagnostics on the quantity the failure criteria are defined on

`test/fuel_diag.jl` reports a bundle-average, pellet-averaged enthalpy; the criteria (120–325 cal/g,
PROGRESS (47)) are peak radial-average enthalpy of the hottest rod. The OpenMC rod-to-rod peaking
(1.02–1.05, PROGRESS (37)) and the pellet radial profile in a fast pulse are not applied.

**Sources:** PROGRESS (37), (47); `test/fuel_diag.jl`, `openmc/pin_peaking.json`.

## Acceptance Criteria
- Hottest-rod enthalpy (pin peaking applied, by burnup and density) reported alongside the bundle average.
- Statement of how the radial profile is treated (the rod mesh already resolves it; the reported quantity is the radial average).

## Narrative
- 2026-11-08: Opened from PROGRESS (47)/(48). (by @assistant)
- 2026-12-26: **Hottest-rod basis added** (branch `card-30-34`, commit 2da268e).
  - `test/fuel_diag.jl` gains `fuel_hot`. `test/b4_coupled.jl` writes it every step to a **new file `b4_fuelhot_*`** in newton and loop modes. `b4_fuel_*` and every other output are unchanged (cmp-identical, see #30).
  - Columns: Hmax bundle, Hmax rod, f_out at that node, Hup, and the masses above each criterion on the rod basis.
  - Pin peaking. f_out is read from `openmc/pin_peaking.json` (bu 0/10 MWd/kg × D-COOL 0.15/0.72: 1.0493, 1.0388, 1.0363, 1.0243). It is interpolated bilinearly in the node's BURN-INST (MWd/t / 1000) and its current coolant density, and held at the table ends (ASSUMPTION: no points outside the table). The 6 inner rods take f_in = (18 − 12 f_out)/6.
  - Radial treatment. The rod mesh already resolves the pellet's radial temperature profile (THMROD rings, transient conduction and storage). The reported quantity is that profile's equal-area radial average, which is how the criteria are defined. The rod-to-rod factor scales the enthalpy rise above the coolant: H_rod = H_c + f (H − H_c), with H_c = H(T_coolant). This is exact for linear steady conduction and for adiabatic heating from a common start; between those it is an ASSUMPTION. Hup = f_out H is the upper estimate.
  - Masses are ring-resolved: a node's 12/18 outer-rod mass counts where the outer rod passes a criterion, its 6/18 inner-rod mass where the inner rod does.
  - **Nominal `…_rt9f0a8f`** (newton, `B4_CLAMP=1`, to 7 s, rerun in `~/code/RBMK-c30/tierb/xs/<stem>_tbd0/b4_fuelhot_dt0.01_newton_cl.txt`; its b4_fuel is byte-identical to the archived run). Bundle-average enthalpy is Hmax, rod basis is the outer rod:

    | t | Hmax bundle | Hmax rod (f_out) | Hup | m > 120 bundle / rod | m > 160 bundle / rod |
    |---|---|---|---|---|---|
    | 5.15 s (peak) | 109.56 | 112.25 (1.0289) | 112.72 | 0 / 0 | 0 / 0 |
    | 6.00 s | 154.02 | 157.86 | 158.31 | 27.74 / 27.84 t | 0 / 0 |
    | 7.00 s | 162.47 | 166.59 (1.0282) | 167.05 | 34.21 / 34.33 t | 0.18 / 0.95 t |

    Units: enthalpies in cal/g. Total fuel is 226.55 t; no mass passes 193 cal/g or above on either basis.
  - First crossings: 120 cal/g at 5.23 s on the rod basis (5.26 s bundle); 160 cal/g at 6.14 s (6.51 s bundle).
  - At the hot nodes the rod basis adds ~4 cal/g (2.5 %). It moves no mass across a criterion above 160.
  - The tilted and VA reruns (#30) give, at their last steps: tilted 5.57 s, rod 164.55 / bundle 160.54 cal/g, m > 160 0.24 t rod / 0.01 t bundle; VA 6.94 s, rod 119.88 / bundle 116.90 cal/g, nothing above 120.
  - Acceptance met. (by @assistant)
- 2026-12-26 (review): Merged to `main` (f031f68). The code diff was read; the numbers are the worker's and were not rerun. A point of reading for other cards: the "264 cal/g" and "68.9 / 35.2 / 3.0 t" quoted for the nominal in #44, #47, #31 and #41 are the **adiabatic** local energy of `b4_shape_*` (an upper bound, no heat leaving the pellet). The stored enthalpy, which the criteria are defined on, is 162.5 cal/g bundle / 166.6 cal/g hottest rod at 7 s, with 34.3 t above 120 and 0.95 t above 160. Quote the `b4_fuelhot_*` basis for failure from now on and name Eadia as the bound. The coolant-baseline scaling and the hold at the table ends stay ASSUMPTION for #41. Closed. (by @assistant)
