#!/usr/bin/env python3
"""
Measured coolant flow in every channel of Chernobyl-4 at 01:22:30, from accidont Fig. 7 [ACC]
("Распределение расхода теплоносителя по каналам активной зоны Q_кан (м³/час)"; card #45).

    python tools/digitise_accidont_fig7.py sources/accidont/picture67.JPG
        -> sources/derived/accidont_fig7_channel_flow.csv
           sources/derived/accidont_fig7_check.png   (the reading redrawn under the image, for eye checks)

The figure is a 48 x 48 cartogram in plant coordinates (column X = 10 ... 67 octal, left to right; row Y =
67 ... 10 octal, top to bottom).  A fuel cell prints Q_кан in m³/h (two digits) on a colour that bands it
against the core mean: green ±5 %, orange +5…25 %, cyan −5…25 %, pink > +25 %, yellow < −25 %.  A white
cell is a CPS rod channel, a ДКВ detector (red label) or a ДП (additional absorber in place of fuel) and
prints its type.

Method (nothing assumed from Fig. 11's registration; each step is found on this image):
  * grid: the drawn cell borders are the columns/rows of the image whose fraction of pixels with R+G+B < 600
    over the whole drawing exceeds 1/2; a least-squares line through them (border index k -> pixel) gives the
    pitch and origin (found: x = 34.0 + 29.0 k, y = 22.0 + 19.0 k, 49 borders each way).
  * colour band: modal colour (quantised to 24 levels) of the light pixels inside the cell.
  * text: the font is a fixed bitmap, so each glyph (a run of columns holding black pixels) is matched
    by normalised correlation against templates cut from ANCHOR cells read by eye (below).  A glyph is
    accepted only if its best correlation >= MIN_SCORE and beats the runner-up by >= MIN_MARGIN; a label
    likewise against the label anchors.  Anything else is left UNREAD (status 'unread').  The template
    scores are written to the CSV so the acceptance can be audited.
  * every reading is also checked against its colour band and the core mean (column band_ok).
"""
import collections, csv, os, sys
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MIN_SCORE, MIN_MARGIN = 0.97, 0.03
# (image row index i from the top, column index j from the left) -> text, read by eye from 4x zooms
ANCHORS = {(16, 1): '17', (16, 2): '26', (16, 3): '29', (16, 6): '39', (16, 8): '43', (16, 10): '40',
           (16, 11): '35', (18, 4): '38', (16, 9): '36',
           (17, 5): 'РР', (17, 1): 'ПК', (19, 3): 'УСП', (23, 3): 'АЗ', (23, 11): 'АР', (7, 15): 'ДКВ',
           (6, 20): 'ДП',
           # two wider-spaced variants of the same words (rows 64/62 and 20-33), also read by eye
           (3, 19): 'УСП', (5, 21): 'ПК'}
BANDS = {(168, 240, 168): 'green', (240, 192, 168): 'orange', (240, 192, 144): 'orange',
         (192, 240, 240): 'cyan', (240, 192, 240): 'pink', (240, 216, 240): 'pink',
         (240, 240, 168): 'yellow', (240, 240, 144): 'yellow', (240, 240, 240): 'white'}
BAND_RANGE = {'green': (-5, 5), 'orange': (5, 25), 'cyan': (-25, -5), 'pink': (25, 1e9), 'yellow': (-1e9, -25)}
TYPE = {'РР': 'RR', 'ПК': 'PK', 'УСП': 'USP', 'АЗ': 'AZ', 'АР': 'AR', 'ДКВ': 'DKEV', 'ДП': 'DP'}


def oct2(n):
    return f'{n // 8}{n % 8}'


def grid(S):
    dark = S < 600   # the borders are grey (S ~ 580) on white, darker on colour
    out = []
    for prof, n in ((dark.mean(0), S.shape[1]), (dark.mean(1), S.shape[0])):
        pk = [p for p in range(1, n - 1) if prof[p] > 0.5 and prof[p] >= prof[p - 1] and prof[p] >= prof[p + 1]]
        step = np.median(np.diff(pk))
        k = np.round((np.array(pk) - pk[0]) / step)
        b, a = np.polyfit(k, pk, 1)
        res = np.abs(a + b * k - pk).max()
        out.append((a, b, int(k.max()), res))
    return out


def glyph_runs(mask):
    cp = mask.any(0)
    runs, k = [], 0
    while k < len(cp):
        if cp[k]:
            a = k
            while k < len(cp) and cp[k]:
                k += 1
            runs.append((a, k))
        else:
            k += 1
    return runs


def patch(dark, mask, a, b, H=13, W=10):
    rows = np.nonzero(mask[:, a:b].any(1))[0]
    p = np.zeros((H, W))
    s = dark[rows.min():rows.max() + 1, a:b][:H, :W]
    p[:s.shape[0], :s.shape[1]] = s
    return p.ravel() / (np.linalg.norm(p) + 1e-12)


def label_patch(dark, mask, H=14, W=26):
    ys, xs = np.nonzero(mask)
    p = np.zeros((H, W))
    s = dark[ys.min():ys.max() + 1, xs.min():xs.max() + 1][:H, :W]
    p[:s.shape[0], :s.shape[1]] = s
    return p.ravel() / (np.linalg.norm(p) + 1e-12)


def best(v, T):
    sc = sorted(((float(v @ t), k) for k, t in T.items()), reverse=True)
    return sc[0][1], sc[0][0], sc[0][0] - sc[1][0]


def best_label(v, LT):
    """Best word over all template variants; margin = lead over the best variant of a DIFFERENT word."""
    sc = sorted(((float(v @ t), k[0]) for k, t in LT.items()), reverse=True)
    other = max(x for x, w in sc if w != sc[0][1])
    return sc[0][1], sc[0][0], sc[0][0] - other


def main(img):
    im = np.asarray(Image.open(img).convert('RGB')).astype(float)
    S = im.sum(2)
    (ax, bx, nx, rx), (ay, by, ny, ry) = grid(S[:960, :1450])
    print(f'grid: x = {ax:.2f} + {bx:.3f} k (k = 0..{nx}, max residual {rx:.2f} px); '
          f'y = {ay:.2f} + {by:.3f} k (k = 0..{ny}, max residual {ry:.2f} px)')
    assert nx == 48 and ny == 48, 'expected a 48 x 48 grid'
    cells = {}
    for i in range(48):
        for j in range(48):
            x0, y0 = int(round(ax + bx * j)), int(round(ay + by * i))
            x1, y1 = int(round(ax + bx * (j + 1))), int(round(ay + by * (i + 1)))
            sub = im[y0 + 2:y1 - 1, x0 + 2:x1 - 1]
            s = sub.sum(2)
            light = sub.reshape(-1, 3)[s.ravel() > 450]
            q = collections.Counter(tuple(int(v) for v in (c // 24) * 24) for c in light).most_common(1)[0][0]
            r, g, b = sub[..., 0], sub[..., 1], sub[..., 2]
            red = (r > 150) & (g < 110) & (b < 110)
            black = s < 330
            dark = np.clip((600 - s) / 400, 0, 1)
            dark[red] = 1
            cells[(i, j)] = dict(colour=q, band=BANDS.get(q, '?'), black=black, red=red, ink=black | red, dark=dark)
    # templates from the anchors
    GT, LT = {}, {}
    for key, txt in ANCHORS.items():
        c = cells[key]
        if c['band'] == 'white':
            LT[(txt, key)] = label_patch(c['dark'], c['ink'])
        else:
            runs = glyph_runs(c['black'])
            assert len(runs) == len(txt), (key, txt, runs)
            for (a, b), ch in zip(runs, txt):
                GT.setdefault(ch, patch(c['dark'], c['black'], a, b))
    assert sorted(GT) == list('0123456789'), sorted(GT)
    rows = []
    for (i, j), c in cells.items():
        if c['ink'].sum() <= 5:
            continue  # empty grid cell outside the core
        d = dict(row=oct2(55 - i), col=oct2(8 + j), i=i, j=j, band=c['band'], Q_m3h='', label='',
                 status='read', score='', margin='', note='')
        runs = glyph_runs(c['black'])
        digits = None
        if c['band'] != 'white' or (len(runs) == 2 and not c['red'].any()):
            # a number: try the digit templates
            res = [best(patch(c['dark'], c['black'], a, b), GT) for a, b in runs]
            if len(res) == 2 and all(s >= MIN_SCORE and m >= MIN_MARGIN for _, s, m in res):
                digits = ''.join(ch for ch, _, _ in res)
            sc, mg = (min(r[1] for r in res), min(r[2] for r in res)) if res else (0, 0)
        if digits is not None:
            d.update(Q_m3h=int(digits), kind='fuel', score=f'{sc:.4f}', margin=f'{mg:.4f}')
        else:
            lab, sc, mg = best_label(label_patch(c['dark'], c['ink']), LT)
            if sc >= MIN_SCORE and mg >= MIN_MARGIN:
                d.update(label=lab, kind='rod' if TYPE[lab] not in ('DKEV', 'DP') else TYPE[lab].lower(),
                         score=f'{sc:.4f}', margin=f'{mg:.4f}')
            else:
                d.update(status='unread', kind='?', score=f'{sc:.4f}', margin=f'{mg:.4f}')
        if d['band'] == 'white' and d['Q_m3h'] != '':
            d['note'] = 'number printed in a white (uncoloured) cell'
        rows.append(d)
    # Band check.  (a) against the arithmetic mean of the fuel values read, with the integer printing
    # allowed for (a value within 0.5 m3/h of a band edge is accepted on either side); (b) the interval of
    # reference values m for which every printed integer falls in its own band exactly -- what the figure's
    # "среднее" must have been, found from the record, not assumed.
    fuel = [d for d in rows if d['kind'] == 'fuel' and d['band'] != 'white']
    Q = [d['Q_m3h'] for d in fuel]
    mean = float(np.mean(Q))

    def in_band(q, band, m, tol):
        lo, hi = BAND_RANGE[band]
        return 100 * ((q + tol) / m - 1) >= lo and 100 * ((q - tol) / m - 1) <= hi

    grid_m = np.arange(25.0, 35.0, 0.0025)
    nbad = np.array([sum(not in_band(d['Q_m3h'], d['band'], m, 0) for d in fuel) for m in grid_m])
    okm = grid_m[nbad == 0]
    ref = (float(okm.min()), float(okm.max())) if len(okm) else None
    for d in rows:
        d['dev_pct'] = d['band_ok'] = d['band_ok_ref'] = ''
        if d['Q_m3h'] == '' or d['band'] == 'white':
            continue
        q = d['Q_m3h']
        d['dev_pct'] = f'{100 * (q / mean - 1):.1f}'
        d['band_ok'] = 'yes' if in_band(q, d['band'], mean, 0.5) else 'NO'
        if ref:
            d['band_ok_ref'] = 'yes' if in_band(q, d['band'], sum(ref) / 2, 0) else 'NO'
        if d['band_ok'] == 'NO':
            d['note'] = (d['note'] + '; ' if d['note'] else '') + 'band disagrees with the arithmetic mean only'
    for d in rows:
        if d['band'] == 'white' and d['Q_m3h'] != '':
            d['status'] = 'uncertain'
            d['note'] = ('number printed in a white (uncoloured) cell: a fuel site in the map, but the cell carries '
                         'no band; read as printed, excluded from the mean')
    # Fig. 11 / map types
    fmap = {(r['row'], r['col']): r for r in csv.DictReader(open(os.path.join(ROOT, 'sources/derived/unit4_channel_map_fig11.csv')))}
    for d in rows:
        m = fmap.get((d['row'], d['col']))
        d['type_map_fig11'] = m['type'] if m else 'NOT-IN-MAP'
        t7 = 'FUEL' if d['kind'] == 'fuel' else TYPE.get(d['label'], '?')
        ok = (t7 == m['type']) if m else False
        if m and t7 == 'RR' and m['type'] == 'LAR':
            ok = 'LAR-as-RR'
        d['type_agree'] = 'yes' if ok is True else ('no' if ok is False else ok)
        d['label_tr'] = TYPE.get(d['label'], '')
    rows.sort(key=lambda d: (-int(d['row'], 8), int(d['col'], 8)))
    out = os.path.join(ROOT, 'sources/derived/accidont_fig7_channel_flow.csv')
    cols = ['row', 'col', 'i', 'j', 'kind', 'Q_m3h', 'band', 'dev_pct', 'band_ok', 'band_ok_ref', 'label', 'label_tr',
            'type_map_fig11', 'type_agree', 'status', 'score', 'margin', 'note']
    with open(out, 'w', newline='') as fh:
        fh.write('# accidont Fig. 7 [ACC] measured channel flow Q_kan (m3/h) at 01:22:30 (tools/digitise_accidont_fig7.py)\n')
        fh.write('# row/col = plant coordinate (octal); i/j = image cell (top-left origin); band = printed colour '
                 '(green +-5%, orange +5..25%, cyan -5..25%, pink >+25%, yellow <-25% of the core mean)\n')
        fh.write(f'# dev_pct and band_ok against the arithmetic mean of the {len(Q)} banded fuel values = {mean:.3f} m3/h '
                 '(+-0.5 printing tolerance); band_ok_ref against the reference the bands themselves imply, '
                 f'{ref[0]:.3f}..{ref[1]:.3f} m3/h (midpoint used)\n')
        fh.write('# status: read | uncertain | unread; score/margin = template correlation and its lead over the runner-up\n')
        w = csv.DictWriter(fh, fieldnames=cols, extrasaction='ignore')
        w.writeheader()
        w.writerows(rows)
    print(out)
    kinds = collections.Counter(d['kind'] for d in rows)
    print('sites', len(rows), dict(kinds), 'labels', dict(collections.Counter(d['label'] for d in rows if d['label'])))
    print(f'fuel values: n={len(Q)} sum={sum(Q)} mean={mean:.3f} min={min(Q)} max={max(Q)}')
    bad = [d for d in rows if d['band_ok'] == 'NO']
    print(f'band vs arithmetic mean: {len(bad)} disagree, by value', dict(collections.Counter((d['Q_m3h'], d['band']) for d in bad)))
    print('reference mean implied by the bands (exact integers):', ref,
          '; disagreements at its midpoint:', sum(d['band_ok_ref'] == 'NO' for d in rows))
    vb = collections.defaultdict(set)
    for d in fuel:
        vb[d['Q_m3h']].add(d['band'])
    print('bands by value:', {q: '/'.join(sorted(b)) for q, b in sorted(vb.items())})
    print('type disagreements:', [(d['row'] + '-' + d['col'], d['label'] or d['Q_m3h'], d['type_map_fig11'], d['type_agree'])
                                  for d in rows if d['type_agree'] != 'yes'])
    missing = [k for k, m in fmap.items() if m['type'] != 'KD' and not any((d['row'], d['col']) == k for d in rows)]
    print('map sites with no cell in Fig. 7:', missing)
    print('unread:', [(d['row'] + '-' + d['col'], d['score'], d['margin']) for d in rows if d['status'] == 'unread'])
    print('uncertain:', [(d['row'] + '-' + d['col'], d['Q_m3h'], d['note']) for d in rows if d['status'] == 'uncertain'])
    check_image(im, rows, (ax, bx, ay, by), os.path.join(ROOT, 'sources/derived/accidont_fig7_check.png'))
    checks(rows, fuel, fmap)
    return rows, (ax, bx, ay, by), mean


def checks(rows, fuel, fmap):
    """Totals against DREG and INSAG-7; the record against channel power (model and measured)."""
    Q = np.array([d['Q_m3h'] for d in fuel], float)
    extra = sum(d['Q_m3h'] for d in rows if d['status'] == 'uncertain' and d['Q_m3h'] != '')
    print(f'\nTOTALS: {len(Q)} banded fuel values sum {Q.sum():.0f} m3/h (+ {extra} uncertain = {Q.sum() + extra:.0f}); '
          f'mean {Q.mean():.3f}; x 1661 channels = {Q.mean() * 1661:.0f}')
    dreg = collections.defaultdict(dict)
    for r in csv.DictReader(l for l in open(os.path.join(ROOT, 'sources/derived/dreg_mfcc_full.csv')) if not l.startswith('#')):
        try:
            v = float(r['value'])     # blank, 'X' (unreadable) and '*'-marked cells are left out
        except ValueError:
            continue
        if r['param'].startswith('Gmcp'):
            dreg[r['time']][(r['side'], r['param'])] = v * 1000
    for t in sorted(dreg):
        if '01:22:00' <= t <= '01:23:00' and len(dreg[t]) == 8:
            tot = sum(dreg[t].values())
            print(f'  DREG {t}: 8 MCPs {tot:.0f} m3/h (L {sum(v for k, v in dreg[t].items() if k[0] == "L"):.0f}, '
                  f'R {sum(v for k, v in dreg[t].items() if k[0] == "R"):.0f}); Fig. 7 sum / DREG = {Q.sum() / tot:.3f}')
    print(f'  INSAG-7 p. 64: 56000 m3/h; Fig. 7 sum / 56000 = {Q.sum() / 56000:.3f}')
    # flow vs power: a8_fit_pchan_f11.txt is the prop valving input (channel order = the generator's:
    # map j descending, i ascending, type FUEL)
    import re
    g = {(int(r['i']), int(r['j'])): r for r in fmap.values()}
    order = [(g[(i, j)]['row'], g[(i, j)]['col']) for j in range(max(j for _, j in g), -1, -1)
             for i in range(max(i for i, _ in g) + 1) if (i, j) in g and g[(i, j)]['type'] == 'FUEL']
    txt = open(os.path.join(ROOT, 'sources/derived/a8_fit_pchan_f11.txt')).read().splitlines()
    k = [n for n, l in enumerate(txt) if 'POWER-CHAN' in l][0]
    P = [float(x) for l in txt[k + 1:] for x in l.split() if re.match(r'^[-+]?\d*\.?\d+E[-+]\d+$', x)]
    assert len(P) == len(order) == 1661
    by = {(d['row'], d['col']): d for d in rows}
    print('  model fuel channels with no banded Fig. 7 value:',
          [(c[0] + '-' + c[1], by[c]['label'] or by[c]['Q_m3h']) for c in order if by[c]['Q_m3h'] == '' or by[c]['band'] == 'white'])
    xy = np.array([(by[c]['Q_m3h'], p, np.hypot(int(c[1], 8) - 31.5, int(c[0], 8) - 31.5)) for c, p in zip(order, P)
                   if by[c]['Q_m3h'] != '' and by[c]['band'] != 'white'])
    q, p, r = xy.T
    rk = lambda a: np.argsort(np.argsort(a))
    b1, b0 = np.polyfit(p / p.mean(), q / q.mean(), 1)
    qp = p / p.mean() * q.mean()
    print(f'\nFLOW vs MODEL POWER (a8_fit_pchan_f11.txt, n = {len(q)}): Pearson {np.corrcoef(q, p)[0, 1]:.3f}, '
          f'Spearman {np.corrcoef(rk(q), rk(p))[0, 1]:.3f}; Q/<Q> = {b0:.3f} + {b1:.3f} P/<P> (prop would be 0 + 1)')
    print(f'  rms(Q - prop) {np.sqrt(((q - qp) ** 2).mean()):.2f} m3/h, rms(Q - uniform) {q.std():.2f} m3/h; '
          f'spread std/mean: Q {q.std() / q.mean():.3f}, P {p.std() / p.mean():.3f}')
    for lo in range(0, 27, 3):
        m = (r >= lo) & (r < lo + 3)
        if m.sum() > 3:
            print(f'  r {lo:2d}-{lo + 3:2d} pitches  n={m.sum():4d}  Q/<Q> {q[m].mean() / q.mean():.3f}  '
                  f'P/<P> {p[m].mean() / p.mean():.3f}  corr {np.corrcoef(q[m], p[m])[0, 1]:+.3f}')
    m = r < 20
    print(f'  inside r < 20 pitches (n = {m.sum()}): Pearson {np.corrcoef(q[m], p[m])[0, 1]:+.3f}; '
          f'Q/<Q> {q[m].min() / q.mean():.2f}..{q[m].max() / q.mean():.2f}, std/mean {q[m].std() / q[m].mean():.3f}')
    # against the MEASURED radial detectors, Fig. 8 (no model in it)
    dk = [l.strip().split(',') for l in open(os.path.join(ROOT, 'sources/derived/accidont_fig8_dker_radial.csv')) if l[0].isdigit()]
    z = [(by[(Y, X)]['Q_m3h'], float(N), np.hypot(int(X, 8) - 31.5, int(Y, 8) - 31.5)) for Y, X, N in dk
         if (Y, X) in by and by[(Y, X)]['Q_m3h'] != '' and by[(Y, X)]['band'] != 'white']
    print(f'  Fig. 8 DKEr sites not a banded fuel cell of Fig. 7: {[Y + "-" + X for Y, X, N in dk if (Y, X) not in by or by[(Y, X)]["band"] == "white"]}')
    qz, nz, rz = np.array(z).T
    mz = rz < 20
    print(f'FLOW vs MEASURED DKEr (Fig. 8, n = {len(qz)}): Pearson {np.corrcoef(qz, nz)[0, 1]:.3f}; '
          f'inside r < 20 (n = {mz.sum()}): {np.corrcoef(qz[mz], nz[mz])[0, 1]:+.3f}')


def check_image(im, rows, g, path):
    """Each image row of cells followed by the same row redrawn from the CSV (value or transliterated
    label, on the band colour; red frame = band disagrees, '?' = unread), for checking by eye."""
    from PIL import ImageDraw, ImageFont
    ax, bx, ay, by = g
    pitch = int(round(by))
    font = ImageFont.load_default(size=13)
    col = {'green': (168, 240, 168), 'orange': (250, 200, 170), 'cyan': (192, 240, 240), 'pink': (245, 200, 245),
           'yellow': (245, 245, 160), 'white': (255, 255, 255), '?': (128, 128, 128)}
    top = int(round(ay))
    out = Image.new('RGB', (im.shape[1], top + 2 * 48 * pitch), 'white')
    src = Image.fromarray(im.astype(np.uint8))
    out.paste(src.crop((0, 0, im.shape[1], top)), (0, 0))
    by_ij = {(d['i'], d['j']): d for d in rows}
    dr = ImageDraw.Draw(out)
    for i in range(48):
        y0 = int(round(ay + by * i))
        out.paste(src.crop((0, y0, im.shape[1], y0 + pitch)), (0, top + 2 * i * pitch))
        ys = top + (2 * i + 1) * pitch
        for j in range(48):
            d = by_ij.get((i, j))
            if d is None:
                continue
            x0 = int(round(ax + bx * j))
            txt = '?' if d['status'] == 'unread' else (str(d['Q_m3h']) if d['Q_m3h'] != '' else d['label_tr'])
            dr.rectangle((x0, ys, x0 + int(bx) - 1, ys + pitch - 2), fill=col.get(d['band'], (128, 128, 128)),
                         outline=(220, 0, 0) if d['band_ok'] == 'NO' else (90, 90, 90))
            dr.text((x0 + 3, ys + 2), txt, fill=(0, 0, 160), font=font)
    out.save(path)
    print(path)


if __name__ == '__main__':
    main(sys.argv[1])
