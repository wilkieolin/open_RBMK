#!/usr/bin/env python3
"""Solve the planar burnup tilt U4_BURNMAP=pl<ax>_<ay> so the coupled t = 0 channel powers match
INSAG-7 Fig. II-7 AS PRINTED (card #48; the method of PROGRESS (49), which solved pl2p8_0p4 on the
old rod types from DONJON t = 0 dumps).

This is a FIT of two numbers to a figure, not a validation: the tilt is an effective stand-in for the
unsourced burnup placement, constrained by Ref. [28]'s reconstructed 01:22:30 field.

Objective: rms over the 1658 fuel channels inside the figure's outline (3 of the 1661 are not) of P/<P> - F/<F>, with P the model's t = 0 channel power
(BUND-PW of fmap0.asc summed over bundles) and F Fig. II-7's value at the channel
(sources/derived/insag7_fig_II7_lattice.csv, % of the core mean, band midpoints).  The Pearson r is
printed beside it, as (49) reports both.

Method: Gauss-Newton on (ax, ay) in percent, forward-difference Jacobian (h = 0.5 %), each evaluation
a generated deck + `tools/tierb_kinref.py <stem> --dual --t0only` (DONJON, one at a time, ~3-5 min).
The generator's stem takes the tilt to 0.1 %, so every evaluated point is rounded to 0.1 % first;
the step is capped at 1.5 % per coordinate (the response is strongly non-linear: (49) found Kr 3.2-3.6
at a 10 % tilt).  Stops when a step improves the rms by < 0.0005 or after max_iter steps.

    a8_tiltfit.py --eval <dumpdir>                     # objective of an existing t = 0 dump
    a8_tiltfit.py <workdir> <ax0> <ay0> [max_iter]     # fit; the deck environment is the caller's
                                                       # U4_* (U4_BURNMAP is set here)
"""
import csv
import os
import subprocess
import sys
import time

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from a8_dkev_compare import lcm_record, NPAD, NY, NB      # noqa: E402

H, CAP = 0.5, 1.5


def fig_ii7():
    """Fig. II-7 value per fuel channel in FMAP channel order (iy outer, ix inner)."""
    cells = list(csv.DictReader(open(os.path.join(ROOT, "sources/derived/unit4_channel_map.csv"))))
    fuel = sorted((NY - (int(c["j"]) + NPAD), int(c["i"]) + NPAD + 1) for c in cells if c["type"] == "FUEL")
    v = {(int(r["ix"]), int(r["iy"])): float(r["value"]) for r in csv.DictReader(
        l for l in open(os.path.join(ROOT, "sources/derived/insag7_fig_II7_lattice.csv")) if not l.startswith("#"))}
    F = np.array([v[(ix, iy)] for iy, ix in fuel])
    assert len(F) == 1661
    ok = np.isfinite(F)                 # 3 cells fall outside the figure's outline (nan): left out
    return F / F[ok].mean(), ok


FN, OK = fig_ii7()


def objective(dumpdir):
    P = lcm_record(os.path.join(dumpdir, "fmap0.asc"), "BUND-PW").reshape(NB, len(FN)).sum(0)
    kr = float(P.max() / P.mean())
    p = P[OK] / P[OK].mean()
    f = FN[OK]
    return p - f, float(np.sqrt(np.mean((p - f) ** 2))), float(np.corrcoef(p, f)[0, 1]), kr


def tag(x):
    s = f"{round(x, 1):g}"
    return s.replace("-", "m").replace(".", "p")


def evaluate(ax, ay, log):
    t0 = time.time()
    bm = f"pl{tag(ax)}_{tag(ay)}"
    env = dict(os.environ, U4_BURNMAP=bm)
    out = subprocess.run(["python3", "gen_rbmk_unit4.py"], env=env, text=True, capture_output=True, check=True,
                         cwd=os.path.join(ROOT, "decks/Donjon/data")).stdout
    stem = out.splitlines()[0].split("wrote decks/Donjon/data/")[1].strip()[:-4]
    d = os.path.join(ROOT, "tierb/xs", stem + "_tbd0")
    fm = os.path.join(d, "fmap0.asc")
    deck = os.path.join(ROOT, "decks/Donjon/data", stem + ".don")
    if not (os.path.exists(fm) and os.path.getmtime(fm) > os.path.getmtime(deck)):   # rule 5
        if os.path.exists(fm):
            os.remove(fm)
        subprocess.run(["python3", os.path.join(ROOT, "tools/tierb_kinref.py"), stem, "--dual", "--t0only"],
                       cwd=ROOT, check=True, capture_output=True)
    if not os.path.exists(fm):
        raise SystemExit(f"{bm}: no t = 0 dump ({d})")
    r, rms, cor, kr = objective(d)
    line = f"{bm:14s} ax {round(ax, 1):+5.1f} ay {round(ay, 1):+5.1f}  rms {rms:.4f}  r {cor:.4f}  Kr {kr:.3f}  {time.time() - t0:.0f}s  {stem}"
    print(line, flush=True)
    log.write(line + "\n"); log.flush()
    return r, rms


def main():
    if sys.argv[1] == "--eval":
        for d in sys.argv[2:]:
            _, rms, cor, kr = objective(d)
            print(f"rms {rms:.4f}  r {cor:.4f}  Kr {kr:.3f}  {os.path.basename(d.rstrip('/'))}")
        return
    wd = sys.argv[1]
    x = np.array([round(float(sys.argv[2]), 1), round(float(sys.argv[3]), 1)])
    nmax = int(sys.argv[4]) if len(sys.argv) > 4 else 4
    os.makedirs(wd, exist_ok=True)
    log = open(os.path.join(wd, "log.txt"), "a")
    r, rms = evaluate(*x, log)
    for it in range(nmax):
        J = np.empty((len(r), 2))
        for n in range(2):
            dx = np.zeros(2); dx[n] = H
            J[:, n] = (evaluate(*(x + dx), log)[0] - r) / H
        step = -np.linalg.lstsq(J, r, rcond=None)[0]
        step = np.clip(step, -CAP, CAP)
        x2 = np.round(x + step, 1)
        if np.all(x2 == x):
            break
        r2, rms2 = evaluate(*x2, log)
        if rms2 >= rms:                               # one halving, then stop
            x2 = np.round(x + step / 2, 1)
            if np.all(x2 == x):
                break
            r2, rms2 = evaluate(*x2, log)
            if rms2 >= rms:
                break
        gain = rms - rms2
        x, r, rms = x2, r2, rms2
        if gain < 5e-4:
            break
    line = f"best: pl{tag(x[0])}_{tag(x[1])}  rms {rms:.4f}"
    print(line); log.write(line + "\n")


if __name__ == "__main__":
    main()
