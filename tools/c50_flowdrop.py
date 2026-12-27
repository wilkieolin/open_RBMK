"""Card #50: flow drop per half and per pump group, drum pressures, from b3b_loop_core CSVs, against DREG.
usage: python c50_flowdrop.py <dreg_mfcc_full.csv> <label=csv> ...
Model initial flows per pump (t = 0) = the DREG sums at 01:23:04 by construction (build_halves)."""
import sys

def load_dreg(path):
    d = {}
    for l in open(path):
        if l.startswith("#") or l.startswith("side"):
            continue
        side, tm, p, v = l.strip().split(",")
        try:
            v = float(v)
        except ValueError:
            continue
        h, m, s = (int(x) for x in tm.split(":"))
        d.setdefault((side, p), []).append(((h - 1) * 3600 + (m - 23) * 60 + s - 4.0, v))
    for k in d:
        d[k].sort()
    return d

def di(d, side, p, t):
    pts = d[(side, p)]
    if t <= pts[0][0]: return pts[0][1]
    if t >= pts[-1][0]: return pts[-1][1]
    k = max(i for i, x in enumerate(pts) if x[0] <= t)
    (t0, v0), (t1, v1) = pts[k], pts[k + 1]
    return v0 + (v1 - v0) * (t - t0) / (t1 - t0)

dreg = load_dreg(sys.argv[1])
T = 36.0
print("DREG (interpolated as the model does):")
for s in "LR":
    q0 = [di(dreg, s, f"Gmcp{k}", 0.0) for k in range(1, 5)]
    q1 = [di(dreg, s, f"Gmcp{k}", T) for k in range(1, 5)]
    print(f"  {s}: Psd {di(dreg, s, 'Psd', 0.0):.2f} -> {di(dreg, s, 'Psd', T):.2f}; sum4 {sum(q0):.2f} -> {sum(q1):.2f} "
          f"({100 * (sum(q1) / sum(q0) - 1):+.1f} %); grid(1,2) {q0[0] + q0[1]:.2f} -> {q1[0] + q1[1]:.2f} "
          f"({100 * ((q1[0] + q1[1]) / (q0[0] + q0[1]) - 1):+.1f} %); run-down(3,4) {q0[2] + q0[3]:.2f} -> {q1[2] + q1[3]:.2f} "
          f"({100 * ((q1[2] + q1[3]) / (q0[2] + q0[3]) - 1):+.1f} %); per pump at 36 s {' '.join(f'{x:.2f}' for x in q1)}")
for arg in sys.argv[2:]:
    lab, path = arg.split("=", 1)
    rows = {}
    for l in open(path):
        if l.startswith("#"): continue
        f = l.split()
        rows[(float(f[0]), f[1])] = f
    print(f"{lab}: {path.split('/')[-1]}")
    ts = sorted({t for t, _ in rows})
    for s in "LR":
        q0 = [di(dreg, s, f"Gmcp{k}", 0.0) for k in range(1, 5)]
        # per-pump model flow at t = 0: the half's DREG sum shared equally (build_halves: fill(pp.wr, 4))
        tend = max(t for t in ts if t <= T + 1e-9)
        f = rows[(tend, s)]
        pd, W, Q = float(f[2]), float(f[4]), [float(x) for x in f[5:9]]
        first = rows[(ts[0], s)]
        print(f"  {s} t={tend:g}: pd {pd:.2f} (DREG {di(dreg, s, 'Psd', tend):.2f}); W {W:.0f} kg/s; "
              f"sum4 {sum(Q):.2f} ({100 * (sum(Q) / sum(q0) - 1):+.1f} % from DREG's {sum(q0):.2f} at 0); "
              f"grid {Q[0] + Q[1]:.2f} ({100 * ((Q[0] + Q[1]) / (sum(q0) / 2) - 1):+.1f} %), run-down {Q[2] + Q[3]:.2f} "
              f"({100 * ((Q[2] + Q[3]) / (sum(q0) / 2) - 1):+.1f} %); per pump {' '.join(f'{x:.2f}' for x in Q)}; "
              f"tin {float(f[9]):.2f}; dlevel {1e3 * float(f[10]):+.0f} mm")
        for tt in (12.0, 24.0):
            if (tt, s) in rows:
                g = rows[(tt, s)]
                print(f"      t={tt:g}: pd {float(g[2]):.2f} (DREG {di(dreg, s, 'Psd', tt):.2f}), sum4 {sum(float(x) for x in g[5:9]):.2f} "
                      f"(DREG {sum(di(dreg, s, f'Gmcp{k}', tt) for k in range(1, 5)):.2f})")
