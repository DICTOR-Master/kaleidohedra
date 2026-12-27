# Part III figures: the heptahedra families with parameters as small multiples, four members each, as Part II Figures 3-4.
# The 5 Dec study's exact constructions (heptahedra.py ENTRIES: two representatives each; the members between them on the
# segment of parameters, t = 0, 1/3, 2/3, 1); for the pieces built in this Part (prisms on types 6-9, 7-II-s, 7-IX-s, 7-XVIII,
# 7-XVIII-0, and 7-X, 7-X-0 as drawn) the constructions of gallery_supplement.py at four parameter values. Checks per member: seven faces, Goldberg's
# number of edges, and for the exact pieces his Federico number (heptahedra.py federico). Members failing a check are not drawn
# and the family is reported. Cards of at most 12 families. With Claude (Anthropic).
# Usage: figs_part3_families.py OUTPREFIX   (writes OUTPREFIX-A.png, -B.png, ...)
import sys, os, json, numpy as np
from fractions import Fraction as Fr
OUTP = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
import heptahedra as H7
import sympy as sp
from scipy.spatial import ConvexHull
TAB = {r['sym']: r for r in json.load(open(os.environ['TABLE']))['rows']}
ORDER = [r for r in TAB]
def planes(P):
    ns = []
    for eq in ConvexHull(P).equations:
        if not any(np.allclose(eq, m, atol=1e-7) for m in ns): ns.append(eq)
    return ns
def true_corners(P):
    ns = planes(P); return np.array([p for p in P if sum(abs(n[:3] @ p + n[3]) < 1e-7 for n in ns) >= 3])
def counts(P):
    P = true_corners(P); F_ = len(planes(P)); return len(P), F_, len(P) + F_ - 2
fam = {}; bad = []
EXACT = {'7-XXV': (13, 30), '7-XXVI': (14, 22)}      # the two misprints of Section 5 (Table 2): our exact edges and Federico number
def tofr(x):
    try: return Fr(x)
    except Exception: return Fr(str(sp.nsimplify(x)))
for e in H7.ENTRIES:
    k = e['key']
    if not e['syms'] or len(e['reps']) < 2 or e['reps'][0] == e['reps'][1]: continue
    r0, r1 = [tuple(tofr(x) for x in r) for r in e['reps'][:2]]
    mems = []
    ne, nf = EXACT.get(k, (e['edges'], e['fed']))
    for t in (Fr(0), Fr(1, 3), Fr(2, 3), Fr(1), Fr(1, 4), Fr(3, 4), Fr(1, 2)):
        if len(mems) == 4: break
        m = tuple(a + (b - a) * t for a, b in zip(r0, r1))
        try:
            P, _, _ = H7.numeric(e['build'], m); V = npts(P, e['G']); c = counts(V)
            fed = H7.federico(P)
        except Exception as ex: print(k, m, 'ERROR', ex); continue
        good = c[1] == 7 and c[2] == ne and fed[0] == nf
        print(k, [str(x) for x in m], c, 'F', fed[0], 'ok' if good else 'SKIP')
        if good: mems.append((m, ', '.join(fr(x) for x in m), V))
    mems = [(l, V) for _, l, V in sorted(mems, key=lambda z: [float(x) for x in z[0]])]
    fam[k] = (', '.join(str(s) for s in e['syms']).replace('lam', 'λ'), mems)
# this Part's pieces
gsrc = open('gallery_supplement.py').read(); exec(gsrc[:gsrc.index('out = {}; ok = True')])
exec(gsrc[gsrc.index('def t3half'):gsrc.index("out['7-X'] =")])
def addfam(k, pn, items, want):
    mems = []
    for lab, V in items:
        c = counts(V); good = c == want; print(k, lab, c, 'ok' if good else 'SKIP')
        if good: mems.append((lab, V))
    fam[k] = (pn, mems)
P2 = prism([(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)], 8.0); n2 = lambda k: np.array([-k, 0, 1.0])     # as gallery_supplement.py
P9 = prism([(-0.5, 0), (0.5, 0), (1, 0.5), (0, 1.5), (-1, 0.5)], 1.0)
TS = {6: np.linspace(0.55, 1.5, 40), 7: np.linspace(1.7, 3.0, 40), 8: np.linspace(1.6, 3.0, 40), 9: np.linspace(0.3, 2.8, 40)}   # t69_explore.py ranges
for typ, k in ((6, '7-VI'), (7, '7-VII'), (8, '7-VIII'), (9, '7-IX')):
    found = []
    for t in TS[typ]:
        try: r = member(typ, t)
        except Exception: r = None
        if r is not None and len(r[0]) == 5 and ConvexHull(np.array(r[0])).vertices.size == 5: found.append((t, np.array(r[0])))
    pick = [found[int(round(i * (len(found) - 1) / 3))] for i in range(4)] if len(found) >= 4 else found
    its = [('t = %.2f' % t, prism(Pn, 0.8 * np.ptp(Pn, 0).max())) for t, Pn in pick]
    addfam(k, 't', its, (10, 7, 15))
addfam('7-II-s', 'k', [('k = %s' % kk, clip(P2, n2(kk), 4.0)) for kk in (0.15, 0.3, 0.45, 0.6)], (10, 7, 15))
addfam('7-IX-s', 'm', [('m = %s' % m, clip(P9, np.array([-m, 0, 1.0]), 0.5)) for m in (0.1, 0.2, 0.3, 0.4)], (10, 7, 15))
def cell(H, a=1.0, u=0.3, v=0.7, p=1.0, q=1.0):                              # as gallery_supplement.py (t18_pilot.py)
    h2 = H / 2; P = [(0, 0, h2 + a), (0, 0, -h2 - a)]
    for c in [(p, 0), (-p, 0), (0, q), (0, -q)]: P += [(c[0], c[1], h2), (c[0], c[1], -h2)]
    for x, y in [(p / 2, q / 2), (-p / 2, -q / 2)]: P += [(x, y, h2 + u), (x, y, -h2 - v)]
    for x, y in [(p / 2, -q / 2), (-p / 2, q / 2)]: P += [(x, y, h2 + v), (x, y, -h2 - u)]
    return np.array(P, float)
def q4(C): C = C[ConvexHull(C).vertices]; return clip(clip(C, np.array([-1.0, 0, 0]), 0), np.array([0, -1.0, 0]), 0)
addfam('7-XVIII', 'a, u, v', [('%g, %g, %g' % p, q4(cell(1.0, *p))) for p in ((1.0, 0.3, 0.7), (1.0, 0.2, 0.5), (1.2, 0.3, 0.8), (1.4, 0.4, 0.9))], (8, 7, 13))
addfam('7-XVIII-0', 'a, u, v', [('%g, %g, %g' % p, q4(cell(0.0, *p))) for p in ((1.0, 0.3, 0.7), (1.0, 0.2, 0.5), (1.2, 0.3, 0.8), (1.4, 0.4, 0.9))], (6, 7, 11))
fam.pop('7-X', None); fam.pop('7-X-0', None)                                # as drawn: type-3 halves (gallery_supplement.py t3half)
addfam('7-X', 'h, m', [('%g, %g' % p, t3half(*p)) for p in ((0.6, 0.9), (0.6, 1.2), (0.6, 2.0), (1.0, 1.5))], (10, 7, 15))
addfam('7-X-0', 'h', [('%g' % h, t3half(h, h)) for h in (0.4, 0.6, 0.9, 1.3)], (9, 7, 14))
# 27 Dec 2026 (DICTO: reconstructions and doubtful constructions in different colours, clearly labelled): marked pieces
MARK = {'7-XV': 'recon', '7-XV-0': 'recon', '7-XVIII': 'reading', '7-XVIII-0': 'reading'}
KIND = {'recon': ((150, 176, 212), (40, 70, 130), 'our reconstruction'), 'reading': ((190, 168, 212), (90, 55, 130), 'our reading of his text')}
ok = True; blocks = []
for k in ORDER:
    if k not in fam: continue
    pn, mems = fam[k]
    if len(mems) < 4: print('FAMILY SHORT', k, len(mems)); ok &= len(mems) >= 2
    if not mems: continue
    Vs = [V for _, V in mems]; R = best_view(Vs[0])
    lim = max(np.abs(((V - V.mean(0)) @ R.T)[:, :2]).max() for V in Vs) * 1.12
    tone = np.array(KIND[MARK[k]][0]) / 255 if k in MARK else PAL[0]
    ims = [render([(V, tone)], R, lim, V.mean(0), size=360) for V in Vs]
    ne = '%d edges (printed %d)' % (EXACT[k][0], TAB[k]['edges']) if k in EXACT else '%s edges' % TAB[k]['edges']
    blocks.append((k, TAB[k]['name'], pn, [l for l, _ in mems], ims, ne))
def card(blks, title, out):
    T, LB, HD = 300, 34, 44; bw = 4 * T + 30
    rows = (len(blks) + 1) // 2; W = 2 * bw + 30; Hh = 80 + rows * (HD + T + LB + 18) + 60
    cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((20, 16), title, fill=(30, 30, 30), font=font(36, True))
    for i, (key, name, pn, labs, ims, ne) in enumerate(blks):
        r, c = divmod(i, 2); x0 = 20 + c * (bw + 10); y0 = 80 + r * (HD + T + LB + 18)
        dr.text((x0 + 4, y0 + 4), key, fill=(30, 30, 30), font=font(30, True)); kw = dr.textlength(key, font=font(30, True))
        hdr = '%s · %s · %s' % (name[0].lower() + name[1:] if name[0].isupper() and not name.startswith('(') else name, ne, pn)
        dr.text((x0 + 16 + kw, y0 + 10), hdr, fill=(80, 80, 80), font=font(22))
        if key in MARK: dr.text((x0 + 30 + kw + dr.textlength(hdr, font=font(22)), y0 + 10), KIND[MARK[key]][2].upper(), fill=KIND[MARK[key]][1], font=font(22, True))
        for j, (im, lt) in enumerate(zip(ims, labs)):
            xx = x0 + j * T; cv.paste(im.resize((T, T), Image.LANCZOS), (xx, y0 + HD))
            parts = [lt] if len(lt) < 26 else [', '.join(lt.split(', ')[:len(lt.split(', ')) // 2]) + ',', ', '.join(lt.split(', ')[len(lt.split(', ')) // 2:])]
            f = font(22 if len(parts) == 1 else 17)
            for li, pt in enumerate(parts): dr.text((xx + T / 2 - dr.textlength(pt, font=f) / 2, y0 + HD + T - 2 - 9 * (len(parts) - 1) + 19 * li), pt, fill=(50, 50, 50), font=f)
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (W - lg.width - 16, Hh - lg.height - 10), lg)
    dr.text((W - lg.width - 270, Hh - 42), 'DICTO · dictospheres.com', fill=(120, 110, 95), font=font(20)); cv.save(out)
names = 'ABCDEF'; n = (len(blocks) + 11) // 12
for i in range(n):
    card(blocks[12 * i: 12 * i + 12], "Goldberg's heptahedra, families with parameters (%s of %d): four members each" % (names[i], n), '%s-%s.png' % (OUTP, names[i]))
print('families', len(blocks), 'cards', n); print('FINAL ok' if ok else 'FINAL FAIL')
